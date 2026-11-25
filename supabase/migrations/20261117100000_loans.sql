-- NEXO, préstamos (2 de 2): dinero que el hogar presta y recupera.
--
-- Aplicar después de 20261117000000_loan_types.sql. El dinero prestado es
-- un activo por cobrar: sale de la cuenta como `loan_disbursement` y vuelve
-- como `loan_repayment` a la cuenta que elijan (no tiene que ser la de
-- origen). Ninguno cuenta como gasto o ingreso del mes. Cada cambio queda
-- en loan_events; nada se borra: un abono se anula (con su movimiento) y un
-- préstamo sin abonos se cancela (devolviendo su desembolso). ADR-019.

alter table public.transactions drop constraint transactions_check;
alter table public.transactions add constraint transactions_check check (
  (type = 'income' and direction = 'in')
  or (type = 'expense' and direction = 'out')
  or (type = 'refund' and direction = 'in')
  or (type = 'loan_disbursement' and direction = 'out')
  or (type = 'loan_repayment' and direction = 'in')
  or type in ('transfer', 'adjustment')
);

create type public.loan_status as enum ('active', 'repaid', 'cancelled');
create type public.loan_event_kind as enum (
  'created', 'disbursed', 'repayment', 'repayment_reversed', 'updated', 'cancelled'
);

create table public.loans (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households on delete cascade,
  borrower_name text not null check (char_length(trim(borrower_name)) between 1 and 60),
  principal_cents bigint not null check (principal_cents > 0),
  source_account_id uuid not null references public.financial_accounts on delete cascade,
  lent_on date not null,
  due_on date check (due_on is null or due_on >= lent_on),
  description text not null default '' check (char_length(description) <= 200),
  notes text not null default '' check (char_length(notes) <= 500),
  status public.loan_status not null default 'active',
  disbursement_transaction_id uuid not null references public.transactions on delete cascade,
  idempotency_key text not null,
  created_by uuid references auth.users on delete set null,
  created_at timestamptz not null default clock_timestamp(),
  closed_at timestamptz,
  unique (household_id, idempotency_key)
);

create table public.loan_events (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households on delete cascade,
  loan_id uuid not null references public.loans on delete cascade,
  kind public.loan_event_kind not null,
  amount_cents bigint check (amount_cents is null or amount_cents > 0),
  account_id uuid references public.financial_accounts on delete set null,
  transaction_id uuid references public.transactions on delete set null,
  occurred_on date not null,
  description text not null default '' check (char_length(description) <= 200),
  details jsonb not null default '{}'::jsonb,
  reversed_at timestamptz,
  seq bigint generated always as identity,
  actor_id uuid references auth.users on delete set null,
  created_at timestamptz not null default clock_timestamp()
);

create index loans_household on public.loans (household_id, status);
create index loan_events_loan on public.loan_events (loan_id, seq);
create index loan_events_transaction on public.loan_events (transaction_id);

alter table public.loans enable row level security;
alter table public.loan_events enable row level security;

create policy "loans: miembros"
  on public.loans for select to authenticated
  using (public.is_household_member(household_id));
create policy "loan_events: miembros"
  on public.loan_events for select to authenticated
  using (public.is_household_member(household_id));

revoke insert, update, delete on public.loans, public.loan_events
  from anon, authenticated;
revoke all on public.loans, public.loan_events from anon;

-- Lo que falta por recuperar: el valor prestado menos los abonos vigentes.
create function public.loan_pending_cents(p_loan_id uuid)
returns bigint
language sql
stable
security definer
set search_path = ''
as $$
  select l.principal_cents - coalesce((
    select sum(e.amount_cents) from public.loan_events e
    where e.loan_id = l.id and e.kind = 'repayment' and e.reversed_at is null
  ), 0)
  from public.loans l
  where l.id = p_loan_id;
$$;

-- Un movimiento existente (por ejemplo, el que llegó por correo) pasa a ser
-- parte del préstamo: se anula y se devuelve para copiar su fecha y
-- descripción. Tiene que ser de la cuenta y el valor indicados.
create function public.take_loan_source_transaction(
  p_transaction_id uuid,
  p_type public.transaction_type,
  p_account_id uuid,
  p_amount_cents bigint
)
returns public.transactions
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := (select auth.uid());
  hid uuid := public.current_household_id();
  tx public.transactions;
begin
  select * into tx from public.transactions t
  where t.id = p_transaction_id and t.household_id = hid
  for update;
  if tx.id is null then
    raise exception 'transaction_not_found';
  end if;
  if tx.status <> 'posted' or tx.type <> p_type
      or tx.account_id <> p_account_id or tx.amount_cents <> p_amount_cents then
    raise exception 'not_convertible';
  end if;
  update public.transactions t
  set status = 'reversed', reversed_at = clock_timestamp(), reversed_by = uid
  where t.id = tx.id;
  return tx;
end;
$$;

-- Prestar: crea el préstamo y su desembolso. Con la misma clave no se
-- duplica.
create function public.create_loan(
  p_borrower_name text,
  p_amount_cents bigint,
  p_source_account_id uuid,
  p_lent_on date,
  p_due_on date,
  p_description text,
  p_notes text,
  p_idempotency_key text,
  p_transaction_id uuid default null
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := (select auth.uid());
  account public.financial_accounts := public.household_account(p_source_account_id);
  source_tx public.transactions;
  lent date := p_lent_on;
  lent_at timestamptz;
  v_description text := trim(coalesce(p_description, ''));
  lid uuid;
  tid uuid;
begin
  if char_length(trim(coalesce(p_borrower_name, ''))) not between 1 and 60 then
    raise exception 'invalid_name';
  end if;
  if p_amount_cents is null or p_amount_cents <= 0 then
    raise exception 'invalid_amount';
  end if;
  if char_length(coalesce(p_idempotency_key, '')) not between 8 and 100 then
    raise exception 'invalid_idempotency_key';
  end if;
  if char_length(v_description) > 200
      or char_length(trim(coalesce(p_notes, ''))) > 500 then
    raise exception 'invalid_text';
  end if;

  select l.id into lid from public.loans l
  where l.household_id = account.household_id
    and l.idempotency_key = p_idempotency_key;
  if lid is not null then
    return lid;
  end if;

  if p_transaction_id is not null then
    source_tx := public.take_loan_source_transaction(
      p_transaction_id, 'expense', account.id, p_amount_cents);
    lent := source_tx.occurred_on;
    lent_at := source_tx.occurred_at;
    if v_description = '' then
      v_description := source_tx.description_original;
    end if;
  end if;
  if lent is null or lent > public.bogota_today() then
    raise exception 'invalid_date';
  end if;
  if p_due_on is not null and p_due_on < lent then
    raise exception 'invalid_due_date';
  end if;

  insert into public.transactions (
    household_id, account_id, source, idempotency_key, description_original,
    merchant_normalized, amount_cents, type, direction, occurred_on,
    occurred_at, classification, created_by
  ) values (
    account.household_id, account.id, 'manual', 'loan:' || p_idempotency_key,
    case when v_description = '' then 'Préstamo a ' || trim(p_borrower_name)
      else v_description end,
    '', p_amount_cents, 'loan_disbursement', 'out', lent, lent_at, 'user', uid
  )
  returning id into tid;

  insert into public.loans (
    household_id, borrower_name, principal_cents, source_account_id, lent_on,
    due_on, description, notes, disbursement_transaction_id, idempotency_key,
    created_by
  ) values (
    account.household_id, trim(p_borrower_name), p_amount_cents, account.id,
    lent, p_due_on, v_description, trim(coalesce(p_notes, '')), tid,
    p_idempotency_key, uid
  )
  returning id into lid;

  insert into public.loan_events
    (household_id, loan_id, kind, occurred_on, details, actor_id)
  values (account.household_id, lid, 'created', lent, jsonb_build_object(
    'borrower', trim(p_borrower_name), 'due_on', p_due_on,
    'from_transaction_id', p_transaction_id), uid);
  insert into public.loan_events (
    household_id, loan_id, kind, amount_cents, account_id, transaction_id,
    occurred_on, actor_id
  ) values (
    account.household_id, lid, 'disbursed', p_amount_cents, account.id, tid,
    lent, uid
  );

  insert into public.audit_logs (household_id, actor_id, action, details)
  values (account.household_id, uid, 'loan_created', jsonb_build_object(
    'loan_id', lid, 'amount_cents', p_amount_cents, 'transaction_id', tid));
  return lid;
end;
$$;

-- Recibir un abono (o el pago total) en la cuenta que elijan. No puede pasar
-- de lo que falta; al llegar a cero el préstamo queda recuperado.
create function public.record_loan_repayment(
  p_loan_id uuid,
  p_amount_cents bigint,
  p_account_id uuid,
  p_received_on date,
  p_description text,
  p_idempotency_key text,
  p_transaction_id uuid default null
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := (select auth.uid());
  hid uuid := public.current_household_id();
  account public.financial_accounts := public.household_account(p_account_id);
  loan public.loans;
  source_tx public.transactions;
  received date := p_received_on;
  received_at timestamptz;
  v_description text := trim(coalesce(p_description, ''));
  pending bigint;
  tid uuid;
  eid uuid;
begin
  select * into loan from public.loans l
  where l.id = p_loan_id and l.household_id = hid
  for update;
  if loan.id is null then
    raise exception 'loan_not_found';
  end if;
  if char_length(coalesce(p_idempotency_key, '')) not between 8 and 100 then
    raise exception 'invalid_idempotency_key';
  end if;

  select e.id into eid from public.loan_events e
  join public.transactions t on t.id = e.transaction_id
  where e.loan_id = loan.id and t.idempotency_key = 'loan-repay:' || p_idempotency_key;
  if eid is not null then
    return eid;
  end if;

  if loan.status <> 'active' then
    raise exception 'loan_not_active';
  end if;
  if p_amount_cents is null or p_amount_cents <= 0 then
    raise exception 'invalid_amount';
  end if;
  pending := public.loan_pending_cents(loan.id);
  if p_amount_cents > pending then
    raise exception 'over_pending';
  end if;
  if char_length(v_description) > 200 then
    raise exception 'invalid_text';
  end if;

  if p_transaction_id is not null then
    source_tx := public.take_loan_source_transaction(
      p_transaction_id, 'income', account.id, p_amount_cents);
    received := source_tx.occurred_on;
    received_at := source_tx.occurred_at;
    if v_description = '' then
      v_description := source_tx.description_original;
    end if;
  end if;
  if received is null or received > public.bogota_today() or received < loan.lent_on then
    raise exception 'invalid_date';
  end if;

  insert into public.transactions (
    household_id, account_id, source, idempotency_key, description_original,
    merchant_normalized, amount_cents, type, direction, occurred_on,
    occurred_at, classification, created_by
  ) values (
    hid, account.id, 'manual', 'loan-repay:' || p_idempotency_key,
    case when v_description = '' then 'Abono de ' || loan.borrower_name
      else v_description end,
    '', p_amount_cents, 'loan_repayment', 'in', received, received_at, 'user', uid
  )
  returning id into tid;

  insert into public.loan_events (
    household_id, loan_id, kind, amount_cents, account_id, transaction_id,
    occurred_on, description, details, actor_id
  ) values (
    hid, loan.id, 'repayment', p_amount_cents, account.id, tid, received,
    v_description, jsonb_build_object('from_transaction_id', p_transaction_id),
    uid
  )
  returning id into eid;

  if pending - p_amount_cents = 0 then
    update public.loans l set status = 'repaid', closed_at = clock_timestamp()
    where l.id = loan.id;
  end if;

  insert into public.audit_logs (household_id, actor_id, action, details)
  values (hid, uid, 'loan_repayment', jsonb_build_object(
    'loan_id', loan.id, 'amount_cents', p_amount_cents, 'transaction_id', tid,
    'account_id', account.id));
  return eid;
end;
$$;

-- Anular un abono registrado por error: se anula su movimiento, el abono
-- queda en el historial como anulado y el préstamo vuelve a estar activo.
create function public.reverse_loan_repayment(p_event_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := (select auth.uid());
  hid uuid := public.current_household_id();
  ev public.loan_events;
begin
  select * into ev from public.loan_events e
  where e.id = p_event_id and e.household_id = hid
  for update;
  if ev.id is null or ev.kind <> 'repayment' or ev.reversed_at is not null then
    raise exception 'not_reversible';
  end if;

  update public.loan_events e set reversed_at = clock_timestamp() where e.id = ev.id;
  update public.transactions t
  set status = 'reversed', reversed_at = clock_timestamp(), reversed_by = uid
  where t.id = ev.transaction_id and t.status = 'posted';
  update public.loans l set status = 'active', closed_at = null
  where l.id = ev.loan_id and l.status = 'repaid';

  insert into public.loan_events (
    household_id, loan_id, kind, amount_cents, account_id, transaction_id,
    occurred_on, details, actor_id
  ) values (
    hid, ev.loan_id, 'repayment_reversed', ev.amount_cents, ev.account_id,
    ev.transaction_id, public.bogota_today(),
    jsonb_build_object('repayment_event_id', ev.id), uid
  );
  insert into public.audit_logs (household_id, actor_id, action, details)
  values (hid, uid, 'loan_repayment_reversed', jsonb_build_object(
    'loan_id', ev.loan_id, 'event_id', ev.id, 'amount_cents', ev.amount_cents));
end;
$$;

-- Cambiar persona, fecha de devolución, descripción o notas. El valor y la
-- cuenta no se editan: para corregirlos se cancela y se registra de nuevo.
create function public.update_loan(
  p_loan_id uuid,
  p_borrower_name text,
  p_due_on date,
  p_description text,
  p_notes text
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := (select auth.uid());
  hid uuid := public.current_household_id();
  loan public.loans;
begin
  select * into loan from public.loans l
  where l.id = p_loan_id and l.household_id = hid
  for update;
  if loan.id is null then
    raise exception 'loan_not_found';
  end if;
  if loan.status = 'cancelled' then
    raise exception 'loan_not_active';
  end if;
  if char_length(trim(coalesce(p_borrower_name, ''))) not between 1 and 60 then
    raise exception 'invalid_name';
  end if;
  if p_due_on is not null and p_due_on < loan.lent_on then
    raise exception 'invalid_due_date';
  end if;
  if char_length(trim(coalesce(p_description, ''))) > 200
      or char_length(trim(coalesce(p_notes, ''))) > 500 then
    raise exception 'invalid_text';
  end if;

  update public.loans l set
    borrower_name = trim(p_borrower_name),
    due_on = p_due_on,
    description = trim(coalesce(p_description, '')),
    notes = trim(coalesce(p_notes, ''))
  where l.id = loan.id;

  insert into public.loan_events
    (household_id, loan_id, kind, occurred_on, details, actor_id)
  values (hid, loan.id, 'updated', public.bogota_today(), jsonb_build_object(
    'before', jsonb_build_object('borrower', loan.borrower_name,
      'due_on', loan.due_on, 'description', loan.description, 'notes', loan.notes),
    'after', jsonb_build_object('borrower', trim(p_borrower_name),
      'due_on', p_due_on, 'description', trim(coalesce(p_description, '')),
      'notes', trim(coalesce(p_notes, '')))
  ), uid);
end;
$$;

-- Cancelar un préstamo registrado por error (sin abonos vigentes): se anula
-- su desembolso, así el dinero vuelve al saldo de la cuenta.
create function public.cancel_loan(p_loan_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := (select auth.uid());
  hid uuid := public.current_household_id();
  loan public.loans;
begin
  select * into loan from public.loans l
  where l.id = p_loan_id and l.household_id = hid
  for update;
  if loan.id is null then
    raise exception 'loan_not_found';
  end if;
  if loan.status <> 'active' then
    raise exception 'loan_not_active';
  end if;
  if exists (select 1 from public.loan_events e
      where e.loan_id = loan.id and e.kind = 'repayment' and e.reversed_at is null) then
    raise exception 'has_repayments';
  end if;

  update public.transactions t
  set status = 'reversed', reversed_at = clock_timestamp(), reversed_by = uid
  where t.id = loan.disbursement_transaction_id and t.status = 'posted';
  update public.loans l set status = 'cancelled', closed_at = clock_timestamp()
  where l.id = loan.id;

  insert into public.loan_events
    (household_id, loan_id, kind, amount_cents, transaction_id, occurred_on, actor_id)
  values (hid, loan.id, 'cancelled', loan.principal_cents,
    loan.disbursement_transaction_id, public.bogota_today(), uid);
  insert into public.audit_logs (household_id, actor_id, action, details)
  values (hid, uid, 'loan_cancelled', jsonb_build_object('loan_id', loan.id));
end;
$$;

-- Los préstamos del hogar con sus cifras, su estado y su historial. El
-- estado que se muestra sale de las reglas: vencido si pasó la fecha de
-- devolución y falta plata; parcialmente recuperado si hay abonos.
create function public.household_loans()
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  with hid as (select public.current_household_id() as id),
  today as (select public.bogota_today() as d),
  rows as (
    select l.*, a.name as source_account_name,
      public.loan_pending_cents(l.id) as pending_cents
    from public.loans l
    join hid on l.household_id = hid.id
    left join public.financial_accounts a on a.id = l.source_account_id
  ),
  shown as (
    select r.*, r.principal_cents - r.pending_cents as recovered_cents,
      case
        when r.status = 'cancelled' then 'cancelled'
        when r.status = 'repaid' then 'repaid'
        when r.due_on is not null and r.due_on < (select d from today) then 'overdue'
        when r.pending_cents < r.principal_cents then 'partial'
        else 'active'
      end as shown_status
    from rows r
  )
  select jsonb_build_object(
    'today', (select d from today),
    'summary', jsonb_build_object(
      'lent_cents', coalesce((select sum(principal_cents) from shown
        where status <> 'cancelled'), 0),
      'recovered_cents', coalesce((select sum(recovered_cents) from shown
        where status <> 'cancelled'), 0),
      'pending_cents', coalesce((select sum(pending_cents) from shown
        where status = 'active'), 0),
      'overdue_cents', coalesce((select sum(pending_cents) from shown
        where shown_status = 'overdue'), 0),
      'active_count', (select count(*) from shown where status = 'active'),
      'overdue_count', (select count(*) from shown where shown_status = 'overdue')
    ),
    'loans', coalesce((
      select jsonb_agg(jsonb_build_object(
        'id', s.id, 'borrower', s.borrower_name,
        'principal_cents', s.principal_cents,
        'recovered_cents', s.recovered_cents,
        'pending_cents', case when s.status = 'cancelled' then 0
          else s.pending_cents end,
        'source_account_id', s.source_account_id,
        'source_account_name', s.source_account_name,
        'lent_on', s.lent_on, 'due_on', s.due_on,
        'description', s.description, 'notes', s.notes,
        'status', s.shown_status,
        'disbursement_transaction_id', s.disbursement_transaction_id,
        'events', coalesce((
          select jsonb_agg(jsonb_build_object(
            'id', e.id, 'kind', e.kind, 'amount_cents', e.amount_cents,
            'account_id', e.account_id, 'transaction_id', e.transaction_id,
            'occurred_on', e.occurred_on, 'description', e.description,
            'reversed', e.reversed_at is not null, 'created_at', e.created_at
          ) order by e.seq)
          from public.loan_events e where e.loan_id = s.id
        ), '[]'::jsonb)
      ) order by
        case s.shown_status when 'overdue' then 0 when 'partial' then 1
          when 'active' then 1 when 'repaid' then 2 else 3 end,
        s.due_on nulls last, s.lent_on desc)
      from shown s
    ), '[]'::jsonb)
  );
$$;

create or replace function public.reverse_transaction(p_transaction_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := (select auth.uid());
  hid uuid := public.current_household_id();
  tx public.transactions;
begin
  select * into tx from public.transactions t
  where t.id = p_transaction_id and t.household_id = hid
  for update;
  if tx.id is null then
    raise exception 'transaction_not_found';
  end if;
  if tx.source <> 'manual' or tx.status <> 'posted' then
    raise exception 'not_reversible';
  end if;
  -- Los movimientos de un préstamo se corrigen desde el préstamo (anular el
  -- abono o cancelar el préstamo), para no dejarlo descuadrado.
  if tx.type in ('loan_disbursement', 'loan_repayment') then
    raise exception 'loan_movement';
  end if;

  update public.transactions t
  set status = 'reversed', reversed_at = clock_timestamp(), reversed_by = uid
  where t.household_id = hid
    and (t.id = tx.id or (tx.transfer_id is not null and t.transfer_id = tx.transfer_id))
    and t.status = 'posted';

  insert into public.audit_logs (household_id, actor_id, action, details)
  values (hid, uid, 'transaction_reversed', jsonb_build_object(
    'transaction_id', tx.id, 'transfer_id', tx.transfer_id,
    'amount_cents', tx.amount_cents
  ));
end;
$$;

-- Los préstamos activos van en los datos para proyectar (ADR-019).
create or replace function public.projection_inputs()
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  hid uuid := public.current_household_id();
  today date := public.bogota_today();
  m jsonb := public.available_money();
  first_day date;
begin
  select min(t.occurred_on) into first_day
  from public.transactions t
  where t.household_id = hid and t.status = 'posted';

  return jsonb_build_object(
    'today', today,
    'balance_cents', (m ->> 'balance_cents')::bigint,
    'reserved_cents', (m ->> 'reserved_cents')::bigint,
    'obligations', coalesce((
      select jsonb_agg(jsonb_build_object(
        'id', o.id, 'name', o.name, 'amount_cents', o.amount_cents,
        'frequency', o.frequency, 'anchor_due', o.anchor_due,
        'periods_done', o.periods_done,
        'gmf_cents', public.gmf_cents(o.amount_cents, a)
      ) order by o.anchor_due)
      from public.obligations o
      left join public.financial_accounts a on a.id = o.account_id
      where o.household_id = hid and o.archived_at is null
    ), '[]'::jsonb),
    'incomes', coalesce((
      select jsonb_agg(jsonb_build_object(
        'id', i.id, 'name', i.name, 'amount_cents', i.amount_cents,
        'frequency', i.frequency, 'anchor_date', i.anchor_date,
        'periods_done', i.periods_done
      ) order by i.anchor_date)
      from public.expected_incomes i
      where i.household_id = hid and i.archived_at is null
    ), '[]'::jsonb),
    'variable', jsonb_build_object(
      'spent_cents', coalesce((
        select sum(case t.type when 'refund' then -t.amount_cents else t.amount_cents end)
        from public.transactions t
        where t.household_id = hid and t.status = 'posted'
          and t.type in ('expense', 'refund')
          and t.occurred_on > today - 90 and t.occurred_on <= today
          and not exists (
            select 1 from public.obligation_payments p where p.transaction_id = t.id
          )
      ), 0),
      'days', case when first_day is null then 0
        else least(90, today - first_day + 1) end
    ),
    'budgets_cents', coalesce((
      select sum((l ->> 'limit_cents')::bigint)
      from jsonb_array_elements(public.budget_overview() -> 'lines') l
    ), 0),
    -- Préstamos activos: lo que falta por recuperar y cuándo dijeron que lo
    -- devolvían. No se suma al saldo (puede no volver).
    'loans', coalesce((
      select jsonb_agg(jsonb_build_object(
        'id', l.id, 'borrower', l.borrower_name,
        'pending_cents', public.loan_pending_cents(l.id), 'due_on', l.due_on
      ) order by l.due_on nulls last, l.lent_on)
      from public.loans l
      where l.household_id = hid and l.status = 'active'
    ), '[]'::jsonb),
    'recent_spend', coalesce((
      select jsonb_agg(jsonb_build_object('category', s.category, 'cents', s.cents)
        order by s.cents desc)
      from public.category_spend(hid, today - 29, today + 1) s
      where s.cents > 0
    ), '[]'::jsonb)
  );
end;
$$;

revoke execute on function public.loan_pending_cents(uuid) from public, anon, authenticated;
revoke execute on function public.take_loan_source_transaction(
  uuid, public.transaction_type, uuid, bigint) from public, anon, authenticated;
revoke execute on function public.create_loan(
  text, bigint, uuid, date, date, text, text, text, uuid) from public, anon;
revoke execute on function public.record_loan_repayment(
  uuid, bigint, uuid, date, text, text, uuid) from public, anon;
revoke execute on function public.reverse_loan_repayment(uuid) from public, anon;
revoke execute on function public.update_loan(uuid, text, date, text, text)
  from public, anon;
revoke execute on function public.cancel_loan(uuid) from public, anon;
revoke execute on function public.household_loans() from public, anon;
grant execute on function public.create_loan(
  text, bigint, uuid, date, date, text, text, text, uuid) to authenticated;
grant execute on function public.record_loan_repayment(
  uuid, bigint, uuid, date, text, text, uuid) to authenticated;
grant execute on function public.reverse_loan_repayment(uuid) to authenticated;
grant execute on function public.update_loan(uuid, text, date, text, text)
  to authenticated;
grant execute on function public.cancel_loan(uuid) to authenticated;
grant execute on function public.household_loans() to authenticated;
