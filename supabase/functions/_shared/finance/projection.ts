// Proyección del saldo (especificación §6.8). Determinista y sin IA: parte
// del saldo de hoy y suma, día a día, los pagos fijos (programados), los
// ingresos esperados y un gasto variable diario estimado. Metodología en
// docs/FINANCIAL_CORE.md.

import { addDays, dueDate, type Frequency, monthOf } from './dates.ts';

export interface ScheduledItem {
  readonly id: string;
  readonly name: string;
  readonly amountCents: number;
  readonly frequency: Frequency;
  readonly anchor: string;
  readonly periodsDone: number;
  /** 4x1000 de cada pago (solo obligaciones). */
  readonly gmfCents?: number;
}

export interface ProjectionInputs {
  readonly today: string;
  /** Saldo de las cuentas que no son tarjeta. */
  readonly balanceCents: number;
  /** Metas y montos libres reservados. */
  readonly reservedCents: number;
  readonly obligations: readonly ScheduledItem[];
  readonly incomes: readonly ScheduledItem[];
  /** Gasto variable de los últimos días (máx. 90) y cuántos días son. */
  readonly variable: { readonly spentCents: number; readonly days: number };
  /** Suma de los presupuestos del mes. */
  readonly budgetsCents: number;
  /** Gasto de los últimos 30 días por categoría, de mayor a menor. */
  readonly recentSpend: readonly { category: string; cents: number }[];
  /**
   * Préstamos activos: lo que falta por recuperar. No entra en el saldo de
   * la proyección (puede no volver); se informa aparte (`receivables.ts`).
   */
  readonly loans?: readonly LoanReceivable[];
}

export interface LoanReceivable {
  readonly id: string;
  readonly borrower: string;
  readonly pendingCents: number;
  /** Fecha en que dijeron que devolvían; null si no la hay. */
  readonly dueOn: string | null;
}

/** programado: pago fijo; esperado: ingreso registrado; estimado: gasto
 * variable calculado; compra: la del simulador. */
export type Certainty = 'scheduled' | 'expected' | 'estimated' | 'purchase';

export interface ProjectionEvent {
  readonly date: string;
  readonly name: string;
  /** Con signo: positivo entra, negativo sale. */
  readonly amountCents: number;
  readonly certainty: Certainty;
}

export interface DayPoint {
  readonly date: string;
  readonly balanceCents: number;
}

export type Risk = 'ok' | 'tight' | 'short';

export interface Projection {
  readonly today: string;
  readonly startCents: number;
  readonly reservedCents: number;
  readonly dailyVariableCents: number;
  readonly variableBasis: 'history' | 'budgets' | 'none';
  readonly days: readonly DayPoint[];
  readonly events: readonly ProjectionEvent[];
  readonly lowest: DayPoint;
  readonly endCents: number;
  /** short: el saldo queda negativo; tight: toca lo reservado; ok: no. */
  readonly risk: Risk;
}

/** Máximo de días que se proyectan (un año y algo). */
export const MAX_DAYS = 400;

/**
 * Gasto variable diario: el promedio de los últimos días si hay al menos
 * 30 de historia; si no, los presupuestos del mes entre 30; si tampoco hay,
 * lo gastado en esos pocos días repartido en 30 (como si fuera el gasto del
 * mes: unos pocos días con compras grandes no se multiplican por un año).
 */
export function dailyVariable(inputs: ProjectionInputs): {
  cents: number;
  basis: 'history' | 'budgets' | 'none';
} {
  const { spentCents, days } = inputs.variable;
  if (days >= 30) return { cents: Math.round(spentCents / days), basis: 'history' };
  if (inputs.budgetsCents > 0) {
    return { cents: Math.round(inputs.budgetsCents / 30), basis: 'budgets' };
  }
  if (days > 0 && spentCents > 0) {
    return { cents: Math.round(spentCents / 30), basis: 'history' };
  }
  return { cents: 0, basis: 'none' };
}

/**
 * Pagos fijos e ingresos esperados entre hoy y [end]. Un pago vencido sin
 * pagar se cuenta hoy; un ingreso esperado que ya pasó sin llegar no se
 * cuenta (no es seguro que llegue).
 */
export function scheduledEvents(inputs: ProjectionInputs, end: string): ProjectionEvent[] {
  const events: ProjectionEvent[] = [];
  for (const o of inputs.obligations) {
    for (let k = 0; k < MAX_DAYS; k++) {
      const due = dueDate(o.anchor, o.frequency, o.periodsDone + k);
      if (due > end) break;
      events.push({
        date: due < inputs.today ? inputs.today : due,
        name: o.name,
        amountCents: -(o.amountCents + (o.gmfCents ?? 0)),
        certainty: 'scheduled',
      });
      if (o.frequency === 'once') break;
    }
  }
  for (const i of inputs.incomes) {
    for (let k = 0; k < MAX_DAYS; k++) {
      const date = dueDate(i.anchor, i.frequency, i.periodsDone + k);
      if (date > end) break;
      if (date >= inputs.today) {
        events.push({ date, name: i.name, amountCents: i.amountCents, certainty: 'expected' });
      }
      if (i.frequency === 'once') break;
    }
  }
  return events.sort((a, b) => (a.date < b.date ? -1 : a.date > b.date ? 1 : 0));
}

/** Proyecta [days] días desde hoy (hoy incluido), con [extra] movimientos. */
export function project(
  inputs: ProjectionInputs,
  days: number,
  extra: readonly ProjectionEvent[] = [],
): Projection {
  const span = Math.max(1, Math.min(MAX_DAYS, Math.floor(days)));
  const end = addDays(inputs.today, span - 1);
  const variable = dailyVariable(inputs);
  const events = [...scheduledEvents(inputs, end), ...extra.filter((e) => e.date <= end)]
    .map((e) => (e.date < inputs.today ? { ...e, date: inputs.today } : e))
    .sort((a, b) => (a.date < b.date ? -1 : a.date > b.date ? 1 : 0));
  const byDate = new Map<string, number>();
  for (const e of events) byDate.set(e.date, (byDate.get(e.date) ?? 0) + e.amountCents);

  const points: DayPoint[] = [];
  let balance = inputs.balanceCents;
  let lowest: DayPoint = { date: inputs.today, balanceCents: Number.POSITIVE_INFINITY };
  for (let d = 0; d < span; d++) {
    const date = addDays(inputs.today, d);
    balance += (byDate.get(date) ?? 0) - variable.cents;
    const point = { date, balanceCents: balance };
    points.push(point);
    if (balance < lowest.balanceCents) lowest = point;
  }
  return {
    today: inputs.today,
    startCents: inputs.balanceCents,
    reservedCents: inputs.reservedCents,
    dailyVariableCents: variable.cents,
    variableBasis: variable.basis,
    days: points,
    events,
    lowest,
    endCents: balance,
    risk: lowest.balanceCents < 0
      ? 'short'
      : lowest.balanceCents < inputs.reservedCents
      ? 'tight'
      : 'ok',
  };
}

export interface MonthSummary {
  readonly month: string;
  readonly incomesCents: number;
  readonly obligationsCents: number;
  readonly variableCents: number;
  readonly netCents: number;
  /** La proyección cubre el mes entero. */
  readonly complete: boolean;
}

function daysInMonth(month: string): number {
  const [y, m] = month.split('-').map(Number);
  return new Date(Date.UTC(y, m, 0)).getUTCDate();
}

/** Resumen por mes de una proyección (para el horizonte de 12 meses). */
export function monthlySummary(projection: Projection): MonthSummary[] {
  const months = new Map<string, { incomes: number; obligations: number; days: number }>();
  for (const p of projection.days) {
    const m = monthOf(p.date);
    const row = months.get(m) ?? { incomes: 0, obligations: 0, days: 0 };
    row.days += 1;
    months.set(m, row);
  }
  for (const e of projection.events) {
    const row = months.get(monthOf(e.date));
    if (!row) continue;
    if (e.amountCents > 0) row.incomes += e.amountCents;
    else row.obligations += -e.amountCents;
  }
  return [...months.entries()].map(([month, r]) => {
    const variable = r.days * projection.dailyVariableCents;
    return {
      month,
      incomesCents: r.incomes,
      obligationsCents: r.obligations,
      variableCents: variable,
      netCents: r.incomes - r.obligations - variable,
      complete: r.days === daysInMonth(month),
    };
  });
}

/**
 * Capacidad de ahorro mensual: el promedio de lo que sobra en los meses
 * completos de la proyección (si no hay ninguno, el primero).
 */
export function savingsCapacity(projection: Projection): number {
  const months = monthlySummary(projection);
  const complete = months.filter((m) => m.complete);
  const used = complete.length > 0 ? complete : months.slice(0, 1);
  if (used.length === 0) return 0;
  return Math.round(used.reduce((s, m) => s + m.netCents, 0) / used.length);
}
