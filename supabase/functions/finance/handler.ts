// Lógica de la función `finance` sin red, para probarla: valida la
// petición, pide los datos del hogar a `loadInputs` (en producción,
// `projection_inputs` con la sesión de quien llama) y responde la
// proyección, la simulación o el resumen de préstamos. Sin IA.

import type { Frequency } from '../_shared/finance/dates.ts';
import {
  monthlySummary,
  project,
  type Projection,
  type ProjectionInputs,
  type ScheduledItem,
  savingsCapacity,
} from '../_shared/finance/projection.ts';
import { type Receivables, receivables } from '../_shared/finance/receivables.ts';
import { type Purchase, simulatePurchase } from '../_shared/finance/simulation.ts';
import { json, preflight } from '../_shared/http.ts';

/** Horizontes que muestra la app (§6.8). */
export const HORIZONS = [7, 15, 30, 90, 365] as const;

const error = (code: string, status: number) => json({ error: { code, message: code } }, status);

type Row = Record<string, unknown>;

function item(row: Row, anchorKey: string): ScheduledItem {
  return {
    id: String(row.id),
    name: String(row.name ?? ''),
    amountCents: Number(row.amount_cents),
    frequency: String(row.frequency) as Frequency,
    anchor: String(row[anchorKey]),
    periodsDone: Number(row.periods_done ?? 0),
    gmfCents: row.gmf_cents == null ? undefined : Number(row.gmf_cents),
  };
}

/** Respuesta de `projection_inputs` → datos del núcleo. */
export function inputsFromRow(row: Row): ProjectionInputs {
  const variable = (row.variable ?? {}) as Row;
  return {
    today: String(row.today),
    balanceCents: Number(row.balance_cents ?? 0),
    reservedCents: Number(row.reserved_cents ?? 0),
    obligations: ((row.obligations ?? []) as Row[]).map((r) => item(r, 'anchor_due')),
    incomes: ((row.incomes ?? []) as Row[]).map((r) => item(r, 'anchor_date')),
    variable: {
      spentCents: Number(variable.spent_cents ?? 0),
      days: Number(variable.days ?? 0),
    },
    budgetsCents: Number(row.budgets_cents ?? 0),
    recentSpend: ((row.recent_spend ?? []) as Row[]).map((r) => ({
      category: String(r.category),
      cents: Number(r.cents),
    })),
    loans: ((row.loans ?? []) as Row[]).map((r) => ({
      id: String(r.id),
      borrower: String(r.borrower ?? ''),
      pendingCents: Number(r.pending_cents ?? 0),
      dueOn: r.due_on == null ? null : String(r.due_on),
    })),
  };
}

function receivablesBody(r: Receivables): Row {
  return {
    pending_cents: r.pendingCents,
    probable_cents: r.probableCents,
    unconfirmed_cents: r.unconfirmedCents,
    overdue_cents: r.overdueCents,
  };
}

function projectionBody(p: Projection): Row {
  return {
    today: p.today,
    start_cents: p.startCents,
    reserved_cents: p.reservedCents,
    daily_variable_cents: p.dailyVariableCents,
    variable_basis: p.variableBasis,
    horizons: HORIZONS.map((days) => {
      const span = p.days.slice(0, days);
      const lowest = span.reduce((a, b) => (b.balanceCents < a.balanceCents ? b : a), span[0]);
      return {
        days,
        end_date: span[span.length - 1].date,
        end_cents: span[span.length - 1].balanceCents,
        lowest_date: lowest.date,
        lowest_cents: lowest.balanceCents,
        risk: lowest.balanceCents < 0
          ? 'short'
          : lowest.balanceCents < p.reservedCents
          ? 'tight'
          : 'ok',
      };
    }),
    points: p.days.map((d) => ({ date: d.date, balance_cents: d.balanceCents })),
    events: p.events.map((e) => ({
      date: e.date,
      name: e.name,
      amount_cents: e.amountCents,
      certainty: e.certainty,
    })),
    months: monthlySummary(p).map((m) => ({
      month: m.month,
      incomes_cents: m.incomesCents,
      obligations_cents: m.obligationsCents,
      variable_cents: m.variableCents,
      net_cents: m.netCents,
      complete: m.complete,
    })),
    savings_capacity_cents: savingsCapacity(p),
  };
}

/**
 * Herramienta de consulta de préstamos (para la app y, en la fase 6, para
 * la IA): cuánto falta por recuperar, de quién, cuándo y qué pasa con la
 * liquidez si vuelve o no. Solo lee; no cobra ni mueve nada.
 */
function loansBody(inputs: ProjectionInputs): Row {
  const r = receivables(inputs);
  return {
    today: inputs.today,
    ...receivablesBody(r),
    balance_cents: inputs.balanceCents,
    balance_if_probable_returns_cents: inputs.balanceCents + r.probableCents,
    loans: r.lines.map((l) => ({
      id: l.id,
      borrower: l.borrower,
      pending_cents: l.pendingCents,
      due_on: l.dueOn,
      status: l.status,
    })),
  };
}

/** Compra pedida por la app; null si algo no es válido. */
export function readPurchase(body: Row, today: string): Purchase | null {
  const p = (body.purchase ?? {}) as Row;
  const amount = Number(p.amount_cents);
  const installments = Number(p.installments ?? 1);
  const rate = Number(p.monthly_rate ?? 0);
  const extra = Number(p.extra_cents ?? 0);
  const date = String(p.date ?? today);
  if (!Number.isSafeInteger(amount) || amount <= 0) return null;
  if (!Number.isInteger(installments) || installments < 1 || installments > 48) return null;
  if (!Number.isFinite(rate) || rate < 0 || rate > 0.1) return null;
  if (!Number.isSafeInteger(extra) || extra < 0) return null;
  if (!/^\d{4}-\d{2}-\d{2}$/.test(date)) return null;
  if (p.method !== 'account' && p.method !== 'card') return null;
  return {
    name: String(p.name ?? '').slice(0, 60),
    amountCents: amount,
    date,
    method: p.method,
    installments,
    monthlyRate: rate,
    extraCents: extra,
  };
}

export async function handle(request: Request, loadInputs: () => Promise<Row>): Promise<Response> {
  if (request.method === 'OPTIONS') return preflight();
  if (request.method !== 'POST') return error('method_not_allowed', 405);
  let body: Row;
  try {
    body = await request.json();
  } catch {
    return error('invalid_body', 400);
  }
  let inputs: ProjectionInputs;
  try {
    inputs = inputsFromRow(await loadInputs());
  } catch (e) {
    console.error('finance: sin datos', e instanceof Error ? e.message : e);
    return error('no_household', 403);
  }
  if (body.action === 'projection') {
    return json({
      data: {
        ...projectionBody(project(inputs, 365)),
        receivables: receivablesBody(receivables(inputs)),
      },
    });
  }
  if (body.action === 'loans') {
    return json({ data: loansBody(inputs) });
  }
  if (body.action === 'simulate') {
    const purchase = readPurchase(body, inputs.today);
    if (purchase === null) return error('invalid_purchase', 400);
    const s = simulatePurchase(inputs, purchase);
    return json({
      data: {
        total_cost_cents: s.totalCostCents,
        interest_cents: s.interestCents,
        monthly_payment_cents: s.monthlyPaymentCents,
        before: { lowest_cents: s.before.lowestCents, risk: s.before.risk },
        now: {
          lowest_cents: s.now.lowestCents,
          lowest_date: s.now.lowestDate,
          risk: s.now.risk,
          touches_reserved_cents: s.now.touchesReservedCents,
          balance_after_cents: s.now.balanceAfterCents,
        },
        later_date: s.laterDate,
        adjust: {
          monthly_cut_cents: s.adjust.monthlyCutCents,
          months: s.adjust.months,
          feasible: s.adjust.feasible,
          cuts: s.adjust.cuts.map((c) => ({ category: c.category, monthly_cents: c.monthlyCents })),
        },
      },
    });
  }
  return error('invalid_action', 400);
}
