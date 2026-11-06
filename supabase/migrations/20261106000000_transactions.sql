-- NEXO, fase 2: cuentas, movimientos, anotaciones, saldos confirmados y
-- clasificación por reglas.
--
-- Movimientos inmutables (ADR-003): lo que llega o se registra no se edita;
-- la categoría y la nota del hogar van en transaction_annotations y un error
-- se anula (status = 'reversed'). Importes en centavos (ADR-004). Las cifras
-- (saldo, resumen del mes) las calcula financial_snapshot() aquí, una sola
-- vez para la app y para lo que venga después (ADR-011).
--
-- Categorías (claves; los nombres los pone la app): housing, food,
-- transport, utilities, health, education, entertainment, shopping,
-- restaurants, subscriptions, debt, savings, investments, salary,
-- other_income, other_expense.

-- Tipos -----------------------------------------------------------------------

create type public.account_kind as enum (
  'savings', 'checking', 'cash', 'credit_card', 'other'
);
create type public.transaction_type as enum (
  'income', 'expense', 'transfer', 'refund', 'adjustment'
);
create type public.transaction_status as enum (
  'pending', 'posted', 'reversed', 'cancelled'
);
create type public.transaction_direction as enum ('in', 'out');
create type public.transaction_source as enum (
  'manual', 'statement_import', 'email_alert', 'notification', 'open_finance'
);
create type public.classification_status as enum (
  'unclassified', 'rule', 'history', 'user', 'ai'
);

-- Tablas ----------------------------------------------------------------------

create table public.financial_accounts (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households on delete cascade,
  name text not null check (char_length(trim(name)) between 1 and 60),
  institution text not null default '' check (char_length(institution) <= 60),
  kind public.account_kind not null default 'savings',
  currency text not null default 'COP' check (currency = 'COP'),
  -- Titular de la cuenta: pertenecer al hogar no lo hace titular (§3).
  owner_user_id uuid references auth.users on delete set null,
  created_by uuid not null references auth.users on delete cascade,
  created_at timestamptz not null default clock_timestamp(),
  archived_at timestamptz
);

create index financial_accounts_household
  on public.financial_accounts (household_id);

create table public.transactions (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households on delete cascade,
  account_id uuid not null references public.financial_accounts on delete cascade,
  source public.transaction_source not null,
  -- Evita duplicados: el mismo movimiento recibido dos veces es uno.
  idempotency_key text not null,
  external_id text,
  description_original text not null default ''
    check (char_length(description_original) <= 500),
  merchant_normalized text not null default '',
  amount_cents bigint not null check (amount_cents > 0),
  currency text not null default 'COP' check (currency = 'COP'),
  type public.transaction_type not null,
  direction public.transaction_direction not null,
  occurred_on date not null,
  status public.transaction_status not null default 'posted',
  -- Categoría automática; la del hogar va en transaction_annotations.
  category text,
  classification public.classification_status not null default 'unclassified',
  created_by uuid references auth.users on delete set null,
  created_at timestamptz not null default clock_timestamp(),
  synced_at timestamptz not null default clock_timestamp(),
  reversed_at timestamptz,
  reversed_by uuid references auth.users on delete set null,
  unique (household_id, idempotency_key),
  check (
    (type = 'income' and direction = 'in')
    or (type = 'expense' and direction = 'out')
    or (type = 'refund' and direction = 'in')
    or type in ('transfer', 'adjustment')
  )
);

create index transactions_household_date
  on public.transactions (household_id, occurred_on desc, created_at desc);
create index transactions_account on public.transactions (account_id);
create index transactions_merchant
  on public.transactions (household_id, merchant_normalized);

create table public.transaction_annotations (
  transaction_id uuid primary key references public.transactions on delete cascade,
  household_id uuid not null references public.households on delete cascade,
  category text,
  note text not null default '' check (char_length(note) <= 500),
  updated_by uuid references auth.users on delete set null,
  updated_at timestamptz not null default clock_timestamp()
);

-- Saldo confirmado de una cuenta en un momento: lo escribe el hogar, o
-- vendrá de un extracto o un correo. El saldo conciliado parte del último.
create table public.balance_snapshots (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households on delete cascade,
  account_id uuid not null references public.financial_accounts on delete cascade,
  balance_cents bigint not null,
  recorded_at timestamptz not null default clock_timestamp(),
  source text not null default 'manual'
    check (source in ('manual', 'statement', 'email')),
  created_by uuid references auth.users on delete set null
);

create index balance_snapshots_account
  on public.balance_snapshots (account_id, recorded_at desc);

-- Lo que el hogar enseña: este comercio va en esta categoría.
create table public.classification_rules (
  household_id uuid not null references public.households on delete cascade,
  merchant_key text not null check (char_length(merchant_key) between 1 and 120),
  category text not null,
  updated_by uuid references auth.users on delete set null,
  updated_at timestamptz not null default clock_timestamp(),
  primary key (household_id, merchant_key)
);

-- Palabras de comercios comunes en Colombia y su categoría, para todos.
create table public.category_keywords (
  keyword text primary key,
  category text not null
);

insert into public.category_keywords (keyword, category) values
  -- Alimentación
  ('exito', 'food'), ('carulla', 'food'), ('jumbo', 'food'), ('d1', 'food'),
  ('tiendas ara', 'food'), ('olimpica', 'food'), ('makro', 'food'),
  ('supermercado', 'food'), ('mercado', 'food'), ('fruver', 'food'),
  ('panaderia', 'food'), ('isimo', 'food'),
  -- Restaurantes y domicilios
  ('rappi', 'restaurants'), ('ifood', 'restaurants'),
  ('restaurante', 'restaurants'), ('frisby', 'restaurants'),
  ('el corral', 'restaurants'), ('mcdonalds', 'restaurants'),
  ('kfc', 'restaurants'), ('starbucks', 'restaurants'),
  ('juan valdez', 'restaurants'), ('crepes', 'restaurants'),
  ('domicilio', 'restaurants'), ('didi food', 'restaurants'),
  -- Transporte
  ('uber', 'transport'), ('didi', 'transport'), ('cabify', 'transport'),
  ('indriver', 'transport'), ('terpel', 'transport'), ('primax', 'transport'),
  ('texaco', 'transport'), ('gasolina', 'transport'), ('peaje', 'transport'),
  ('transmilenio', 'transport'), ('parqueadero', 'transport'),
  ('taxi', 'transport'), ('tullave', 'transport'), ('soat', 'transport'),
  -- Servicios
  ('epm', 'utilities'), ('enel', 'utilities'), ('codensa', 'utilities'),
  ('vanti', 'utilities'), ('acueducto', 'utilities'), ('claro', 'utilities'),
  ('movistar', 'utilities'), ('tigo', 'utilities'), ('etb', 'utilities'),
  ('wom', 'utilities'), ('internet', 'utilities'), ('energia', 'utilities'),
  ('gas natural', 'utilities'),
  -- Suscripciones
  ('netflix', 'subscriptions'), ('spotify', 'subscriptions'),
  ('disney', 'subscriptions'), ('hbo', 'subscriptions'),
  ('prime video', 'subscriptions'), ('amazon prime', 'subscriptions'),
  ('youtube', 'subscriptions'), ('icloud', 'subscriptions'),
  ('google one', 'subscriptions'), ('deezer', 'subscriptions'),
  ('apple com', 'subscriptions'),
  -- Salud
  ('drogueria', 'health'), ('farmacia', 'health'), ('cruz verde', 'health'),
  ('farmatodo', 'health'), ('eps', 'health'), ('clinica', 'health'),
  ('hospital', 'health'), ('laboratorio', 'health'), ('odontolog', 'health'),
  -- Vivienda
  ('arriendo', 'housing'), ('administracion', 'housing'),
  ('inmobiliaria', 'housing'), ('predial', 'housing'),
  -- Educación
  ('universidad', 'education'), ('colegio', 'education'),
  ('platzi', 'education'), ('udemy', 'education'), ('coursera', 'education'),
  ('libreria', 'education'),
  -- Entretenimiento
  ('cine colombia', 'entertainment'), ('cinemark', 'entertainment'),
  ('procinal', 'entertainment'), ('teatro', 'entertainment'),
  ('tuboleta', 'entertainment'), ('steam', 'entertainment'),
  ('playstation', 'entertainment'), ('xbox', 'entertainment'),
  -- Compras
  ('falabella', 'shopping'), ('alkosto', 'shopping'), ('ktronix', 'shopping'),
  ('homecenter', 'shopping'), ('zara', 'shopping'), ('amazon', 'shopping'),
  ('mercado libre', 'shopping'), ('mercadolibre', 'shopping'),
  ('dafiti', 'shopping'), ('arturo calle', 'shopping'),
  -- Deudas
  ('cuota credito', 'debt'), ('tarjeta de credito', 'debt'),
  ('prestamo', 'debt'),
  -- Ingresos
  ('nomina', 'salary'), ('salario', 'salary'), ('sueldo', 'salary');

-- Reglas puras --------------------------------------------------------------------

-- Categorías que existen y si son de gasto o de ingreso.
create function public.category_kind(p_category text)
returns text
language sql
immutable
set search_path = ''
as $$
  select case
    when p_category in ('salary', 'other_income') then 'income'
    when p_category in (
      'housing', 'food', 'transport', 'utilities', 'health', 'education',
      'entertainment', 'shopping', 'restaurants', 'subscriptions', 'debt',
      'savings', 'investments', 'other_expense'
    ) then 'expense'
  end;
$$;

-- Comercio normalizado para comparar: minúsculas, sin tildes, sin números
-- ni signos y con un espacio entre palabras. «Compra ÉXITO Cl. 80 #12» →
-- «compra exito cl».
create function public.normalize_merchant(p_text text)
returns text
language sql
immutable
set search_path = ''
as $$
  select left(trim(regexp_replace(
    regexp_replace(
      translate(lower(coalesce(p_text, '')), 'áéíóúüñ', 'aeiouun'),
      '[^a-z ]', ' ', 'g'
    ),
    ' +', ' ', 'g'
  )), 120);
$$;

-- Fecha de hoy en Colombia.
create function public.bogota_today()
returns date
language sql
stable
set search_path = ''
as $$ select (now() at time zone 'America/Bogota')::date $$;

-- Categoría automática de un comercio y de dónde sale: lo que enseñó el
-- hogar ('history') o una palabra conocida ('rule', la más larga gana).
-- Solo categorías del mismo sentido que el movimiento.
create function public.classify_merchant(
  p_household_id uuid,
  p_merchant text,
  p_direction public.transaction_direction
)
returns table (category text, classification public.classification_status)
language sql
stable
security definer
set search_path = ''
as $$
  with wanted as (
    select case p_direction when 'in' then 'income' else 'expense' end as kind
  ),
  learned as (
    select r.category, 'history'::public.classification_status as how, 1 as rank
    from public.classification_rules r, wanted
    where r.household_id = p_household_id
      and r.merchant_key = p_merchant
      and public.category_kind(r.category) = wanted.kind
  ),
  keyword as (
    select k.category, 'rule'::public.classification_status as how, 2 as rank
    from public.category_keywords k, wanted
    where (' ' || p_merchant || ' ') like ('% ' || k.keyword || ' %')
      and public.category_kind(k.category) = wanted.kind
    order by char_length(k.keyword) desc
    limit 1
  )
  select category, how from (
    select * from learned union all select * from keyword
  ) found
  order by rank
  limit 1;
$$;

-- Seguridad por fila ------------------------------------------------------------

alter table public.financial_accounts enable row level security;
alter table public.transactions enable row level security;
alter table public.transaction_annotations enable row level security;
alter table public.balance_snapshots enable row level security;
alter table public.classification_rules enable row level security;
alter table public.category_keywords enable row level security;

create policy "financial_accounts: miembros"
  on public.financial_accounts for select to authenticated
  using (public.is_household_member(household_id));
create policy "transactions: miembros"
  on public.transactions for select to authenticated
  using (public.is_household_member(household_id));
create policy "transaction_annotations: miembros"
  on public.transaction_annotations for select to authenticated
  using (public.is_household_member(household_id));
create policy "balance_snapshots: miembros"
  on public.balance_snapshots for select to authenticated
  using (public.is_household_member(household_id));
create policy "classification_rules: miembros"
  on public.classification_rules for select to authenticated
  using (public.is_household_member(household_id));
create policy "category_keywords: todos"
  on public.category_keywords for select to authenticated
  using (true);

-- La app no escribe directamente: solo con las funciones de abajo.
revoke insert, update, delete on public.financial_accounts,
  public.transactions, public.transaction_annotations,
  public.balance_snapshots, public.classification_rules,
  public.category_keywords
  from anon, authenticated;
revoke all on public.financial_accounts, public.transactions,
  public.transaction_annotations, public.balance_snapshots,
  public.classification_rules, public.category_keywords
  from anon;

-- Ayudantes de las funciones ----------------------------------------------------

-- El hogar activo de quien llama; lanza not_signed_in o not_a_member.
create function public.current_household_id()
returns uuid
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  uid uuid := (select auth.uid());
  hid uuid;
begin
  if uid is null then
    raise exception 'not_signed_in';
  end if;
  select m.household_id into hid
  from public.household_members m
  where m.user_id = uid and m.status = 'active';
  if hid is null then
    raise exception 'not_a_member';
  end if;
  return hid;
end;
$$;

-- Cuenta del hogar de quien llama; lanza account_not_found.
create function public.household_account(p_account_id uuid)
returns public.financial_accounts
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  account public.financial_accounts;
begin
  select * into account from public.financial_accounts a
  where a.id = p_account_id
    and a.household_id = public.current_household_id()
    and a.archived_at is null;
  if account.id is null then
    raise exception 'account_not_found';
  end if;
  return account;
end;
$$;

-- Funciones -----------------------------------------------------------------------
-- Errores con el motivo en el mensaje: not_signed_in, not_a_member,
-- invalid_name, invalid_amount, invalid_type, invalid_category,
-- invalid_date, invalid_idempotency_key, account_not_found,
-- transaction_not_found, not_reversible.

-- Crea una cuenta con su saldo de hoy. Quien la crea queda como titular.
create function public.create_account(
  p_name text,
  p_institution text,
  p_kind public.account_kind,
  p_balance_cents bigint
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := (select auth.uid());
  hid uuid := public.current_household_id();
  aid uuid;
begin
  if char_length(trim(coalesce(p_name, ''))) not between 1 and 60
    or char_length(trim(coalesce(p_institution, ''))) > 60 then
    raise exception 'invalid_name';
  end if;
  if p_balance_cents is null then
    raise exception 'invalid_amount';
  end if;

  insert into public.financial_accounts
    (household_id, name, institution, kind, owner_user_id, created_by)
  values (hid, trim(p_name), trim(coalesce(p_institution, '')), p_kind, uid, uid)
  returning id into aid;

  insert into public.balance_snapshots
    (household_id, account_id, balance_cents, created_by)
  values (hid, aid, p_balance_cents, uid);

  insert into public.audit_logs (household_id, actor_id, action, details)
  values (hid, uid, 'account_created', jsonb_build_object(
    'account_id', aid, 'balance_cents', p_balance_cents
  ));
  return aid;
end;
$$;

-- Confirma el saldo actual de una cuenta (p. ej. el que muestra el banco).
create function public.record_balance(
  p_account_id uuid,
  p_balance_cents bigint
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := (select auth.uid());
  account public.financial_accounts := public.household_account(p_account_id);
begin
  if p_balance_cents is null then
    raise exception 'invalid_amount';
  end if;
  insert into public.balance_snapshots
    (household_id, account_id, balance_cents, created_by)
  values (account.household_id, account.id, p_balance_cents, uid);

  insert into public.audit_logs (household_id, actor_id, action, details)
  values (account.household_id, uid, 'balance_recorded', jsonb_build_object(
    'account_id', account.id, 'balance_cents', p_balance_cents
  ));
end;
$$;

-- Registra a mano un ingreso o un gasto. Con la misma clave de idempotencia
-- devuelve el que ya existe (evita duplicados al tocar dos veces). Sin
-- categoría, la pone la clasificación automática.
create function public.create_manual_transaction(
  p_account_id uuid,
  p_type public.transaction_type,
  p_amount_cents bigint,
  p_occurred_on date,
  p_description text,
  p_category text,
  p_note text,
  p_idempotency_key text
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := (select auth.uid());
  account public.financial_accounts := public.household_account(p_account_id);
  direction public.transaction_direction;
  merchant text := public.normalize_merchant(p_description);
  auto_category text;
  auto_how public.classification_status := 'unclassified';
  tid uuid;
begin
  if p_type not in ('income', 'expense') then
    raise exception 'invalid_type';
  end if;
  direction := case p_type when 'income' then 'in' else 'out' end;
  if p_amount_cents is null or p_amount_cents <= 0 then
    raise exception 'invalid_amount';
  end if;
  if p_occurred_on is null or p_occurred_on > public.bogota_today() then
    raise exception 'invalid_date';
  end if;
  if p_category is not null and public.category_kind(p_category)
      is distinct from (case direction when 'in' then 'income' else 'expense' end) then
    raise exception 'invalid_category';
  end if;
  if char_length(coalesce(p_idempotency_key, '')) not between 8 and 100 then
    raise exception 'invalid_idempotency_key';
  end if;

  select t.id into tid from public.transactions t
  where t.household_id = account.household_id
    and t.idempotency_key = 'manual:' || p_idempotency_key;
  if tid is not null then
    return tid;
  end if;

  select c.category, c.classification into auto_category, auto_how
  from public.classify_merchant(account.household_id, merchant, direction) c;

  insert into public.transactions (
    household_id, account_id, source, idempotency_key, description_original,
    merchant_normalized, amount_cents, type, direction, occurred_on,
    category, classification, created_by
  ) values (
    account.household_id, account.id, 'manual', 'manual:' || p_idempotency_key,
    trim(coalesce(p_description, '')), merchant, p_amount_cents, p_type,
    direction, p_occurred_on, auto_category, coalesce(auto_how, 'unclassified'),
    uid
  )
  returning id into tid;

  if p_category is not null or char_length(trim(coalesce(p_note, ''))) > 0 then
    insert into public.transaction_annotations
      (transaction_id, household_id, category, note, updated_by)
    values (tid, account.household_id, p_category,
      left(trim(coalesce(p_note, '')), 500), uid);
  end if;

  insert into public.audit_logs (household_id, actor_id, action, details)
  values (account.household_id, uid, 'transaction_created', jsonb_build_object(
    'transaction_id', tid, 'type', p_type, 'amount_cents', p_amount_cents
  ));
  return tid;
end;
$$;

-- Pone la categoría y la nota del hogar. Con categoría y comercio, NEXO
-- aprende: guarda la regla y la aplica a los movimientos de ese comercio que
-- solo tenían categoría automática.
create function public.annotate_transaction(
  p_transaction_id uuid,
  p_category text,
  p_note text
)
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
  where t.id = p_transaction_id and t.household_id = hid;
  if tx.id is null then
    raise exception 'transaction_not_found';
  end if;
  if p_category is not null and public.category_kind(p_category)
      is distinct from (case tx.direction when 'in' then 'income' else 'expense' end) then
    raise exception 'invalid_category';
  end if;

  insert into public.transaction_annotations
    (transaction_id, household_id, category, note, updated_by)
  values (tx.id, hid, p_category, left(trim(coalesce(p_note, '')), 500), uid)
  on conflict (transaction_id) do update
    set category = excluded.category,
        note = excluded.note,
        updated_by = excluded.updated_by,
        updated_at = clock_timestamp();

  if p_category is not null and tx.merchant_normalized <> '' then
    insert into public.classification_rules
      (household_id, merchant_key, category, updated_by)
    values (hid, tx.merchant_normalized, p_category, uid)
    on conflict (household_id, merchant_key) do update
      set category = excluded.category,
          updated_by = excluded.updated_by,
          updated_at = clock_timestamp();

    update public.transactions t
    set category = p_category, classification = 'history'
    where t.household_id = hid
      and t.merchant_normalized = tx.merchant_normalized
      and t.direction = tx.direction
      and t.id <> tx.id
      and not exists (
        select 1 from public.transaction_annotations a
        where a.transaction_id = t.id and a.category is not null
      );
  end if;

  insert into public.audit_logs (household_id, actor_id, action, details)
  values (hid, uid, 'transaction_annotated', jsonb_build_object(
    'transaction_id', tx.id, 'category', p_category
  ));
end;
$$;

-- Anula un movimiento registrado a mano (no se borra: queda como anulado).
create function public.reverse_transaction(p_transaction_id uuid)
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

  update public.transactions
  set status = 'reversed', reversed_at = clock_timestamp(), reversed_by = uid
  where id = tx.id;

  insert into public.audit_logs (household_id, actor_id, action, details)
  values (hid, uid, 'transaction_reversed', jsonb_build_object(
    'transaction_id', tx.id, 'amount_cents', tx.amount_cents
  ));
end;
$$;

-- Efecto de un movimiento en el saldo, con signo.
create function public.signed_cents(
  p_direction public.transaction_direction,
  p_amount_cents bigint
)
returns bigint
language sql
immutable
set search_path = ''
as $$ select case p_direction when 'in' then p_amount_cents else -p_amount_cents end $$;

-- Movimientos del hogar con su categoría efectiva (la del hogar o la
-- automática), del más reciente al más antiguo.
create function public.household_transactions(p_limit int default 500)
returns table (
  id uuid,
  account_id uuid,
  source public.transaction_source,
  description text,
  merchant text,
  amount_cents bigint,
  currency text,
  type public.transaction_type,
  direction public.transaction_direction,
  occurred_on date,
  status public.transaction_status,
  category text,
  category_by_user boolean,
  classification public.classification_status,
  note text,
  created_at timestamptz,
  created_by uuid
)
language sql
stable
security definer
set search_path = ''
as $$
  select t.id, t.account_id, t.source, t.description_original,
    t.merchant_normalized, t.amount_cents, t.currency, t.type, t.direction,
    t.occurred_on, t.status, coalesce(a.category, t.category),
    a.category is not null,
    case when a.category is not null then 'user'::public.classification_status
      else t.classification end,
    coalesce(a.note, ''), t.created_at, t.created_by
  from public.transactions t
  left join public.transaction_annotations a on a.transaction_id = t.id
  where t.household_id = public.current_household_id()
  order by t.occurred_on desc, t.created_at desc
  limit least(greatest(coalesce(p_limit, 500), 1), 2000);
$$;

-- Resumen financiero del hogar: saldo conciliado de cada cuenta (último
-- saldo confirmado + movimientos confirmados registrados después), total,
-- y los ingresos y gastos del mes y del anterior. Un movimiento entra en el
-- saldo si su fecha es posterior al día del saldo confirmado, o es del mismo
-- día y se registró después.
create function public.financial_snapshot()
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  with hid as (select public.current_household_id() as id),
  today as (select public.bogota_today() as d),
  months as (
    select date_trunc('month', d)::date as this_start,
      (date_trunc('month', d) - interval '1 month')::date as prev_start
    from today
  ),
  last_snapshot as (
    select distinct on (s.account_id) s.account_id, s.balance_cents,
      s.recorded_at
    from public.balance_snapshots s, hid
    where s.household_id = hid.id
    order by s.account_id, s.recorded_at desc
  ),
  accounts as (
    select a.id, a.name, a.institution, a.kind, a.created_at,
      ls.balance_cents as confirmed_cents, ls.recorded_at as confirmed_at,
      coalesce((
        select sum(public.signed_cents(t.direction, t.amount_cents))
        from public.transactions t
        where t.account_id = a.id and t.status = 'posted'
          and (
            t.occurred_on > (ls.recorded_at at time zone 'America/Bogota')::date
            or (
              t.occurred_on = (ls.recorded_at at time zone 'America/Bogota')::date
              and t.created_at > ls.recorded_at
            )
          )
      ), 0) as since_cents
    from public.financial_accounts a
    join hid on a.household_id = hid.id
    left join last_snapshot ls on ls.account_id = a.id
    where a.archived_at is null
  ),
  month_totals as (
    select
      coalesce(sum(t.amount_cents) filter (
        where t.type = 'income' and t.occurred_on >= m.this_start), 0)
        as income_cents,
      coalesce(sum(case
        when t.type = 'expense' then t.amount_cents
        when t.type = 'refund' then -t.amount_cents end) filter (
        where t.occurred_on >= m.this_start), 0) as expense_cents,
      coalesce(sum(t.amount_cents) filter (
        where t.type = 'income' and t.occurred_on >= m.prev_start
          and t.occurred_on < m.this_start), 0) as prev_income_cents,
      coalesce(sum(case
        when t.type = 'expense' then t.amount_cents
        when t.type = 'refund' then -t.amount_cents end) filter (
        where t.occurred_on >= m.prev_start
          and t.occurred_on < m.this_start), 0) as prev_expense_cents
    from public.transactions t, hid, months m
    where t.household_id = hid.id and t.status = 'posted'
      and t.occurred_on >= m.prev_start
  ),
  by_category as (
    select coalesce(a.category, t.category, 'other_expense') as category,
      sum(case t.type when 'refund' then -t.amount_cents
        else t.amount_cents end) as cents
    from public.transactions t
    left join public.transaction_annotations a on a.transaction_id = t.id,
      hid, months m
    where t.household_id = hid.id and t.status = 'posted'
      and t.type in ('expense', 'refund')
      and t.occurred_on >= m.this_start
    group by 1
  )
  select jsonb_build_object(
    'today', (select d from today),
    'month_start', (select this_start from months),
    'accounts', coalesce((
      select jsonb_agg(jsonb_build_object(
        'id', id, 'name', name, 'institution', institution, 'kind', kind,
        'confirmed_cents', confirmed_cents, 'confirmed_at', confirmed_at,
        'balance_cents', coalesce(confirmed_cents, 0) + since_cents
      ) order by created_at)
      from accounts
    ), '[]'::jsonb),
    'total_cents', coalesce((
      select sum(coalesce(confirmed_cents, 0) + since_cents) from accounts
    ), 0),
    'income_cents', (select income_cents from month_totals),
    'expense_cents', (select expense_cents from month_totals),
    'previous_income_cents', (select prev_income_cents from month_totals),
    'previous_expense_cents', (select prev_expense_cents from month_totals),
    'expense_by_category', coalesce((
      select jsonb_agg(jsonb_build_object('category', category, 'cents', cents)
        order by cents desc)
      from by_category where cents > 0
    ), '[]'::jsonb)
  );
$$;

-- Permisos de ejecución -----------------------------------------------------------

revoke execute on function public.current_household_id() from public, anon, authenticated;
revoke execute on function public.household_account(uuid) from public, anon, authenticated;
revoke execute on function public.classify_merchant(uuid, text, public.transaction_direction)
  from public, anon, authenticated;
revoke execute on function public.create_account(text, text, public.account_kind, bigint)
  from public, anon;
revoke execute on function public.record_balance(uuid, bigint) from public, anon;
revoke execute on function public.create_manual_transaction(
  uuid, public.transaction_type, bigint, date, text, text, text, text
) from public, anon;
revoke execute on function public.annotate_transaction(uuid, text, text)
  from public, anon;
revoke execute on function public.reverse_transaction(uuid) from public, anon;
revoke execute on function public.household_transactions(int) from public, anon;
revoke execute on function public.financial_snapshot() from public, anon;

grant execute on function public.create_account(text, text, public.account_kind, bigint)
  to authenticated;
grant execute on function public.record_balance(uuid, bigint) to authenticated;
grant execute on function public.create_manual_transaction(
  uuid, public.transaction_type, bigint, date, text, text, text, text
) to authenticated;
grant execute on function public.annotate_transaction(uuid, text, text)
  to authenticated;
grant execute on function public.reverse_transaction(uuid) to authenticated;
grant execute on function public.household_transactions(int) to authenticated;
grant execute on function public.financial_snapshot() to authenticated;
