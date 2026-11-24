-- NEXO, fase 5, paso 3: datos para proyecciones y simulador (§6.8, §7).
--
-- La proyección y la simulación se calculan en TypeScript
-- (supabase/functions/_shared/finance/, ADR-018); aquí solo se reúnen los
-- datos del hogar de quien llama, ya validados por RLS y por
-- current_household_id().

-- Gasto variable reciente: gastos menos devoluciones de los últimos 90 días
-- que no pagaron una obligación (esos ya se proyectan como pagos fijos).
create function public.projection_inputs()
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
    'recent_spend', coalesce((
      select jsonb_agg(jsonb_build_object('category', s.category, 'cents', s.cents)
        order by s.cents desc)
      from public.category_spend(hid, today - 29, today + 1) s
      where s.cents > 0
    ), '[]'::jsonb)
  );
end;
$$;

revoke execute on function public.projection_inputs() from public, anon;
grant execute on function public.projection_inputs() to authenticated;
