// Simulador de compras (especificación §7). Tres escenarios: comprar ahora,
// más adelante (la primera fecha en que no toca lo reservado) o ajustando
// otros gastos (cuánto y en qué). Nunca da por segura una compra solo
// porque el saldo de hoy alcanza: mira toda la proyección.

import { addDays, addMonths, daysBetween } from './dates.ts';
import {
  project,
  type Projection,
  type ProjectionEvent,
  type ProjectionInputs,
  type Risk,
} from './projection.ts';

export interface Purchase {
  readonly name: string;
  readonly amountCents: number;
  /** Cuándo se compraría. */
  readonly date: string;
  /** Desde una cuenta (con 4x1000) o con tarjeta de crédito en cuotas. */
  readonly method: 'account' | 'card';
  readonly installments: number;
  /** Interés mensual de la tarjeta (0,02 = 2 %). */
  readonly monthlyRate: number;
  /** Gastos asociados (envío, instalación…), pagados desde una cuenta. */
  readonly extraCents: number;
}

/** Días que se miran hacia adelante. */
export const SIMULATION_DAYS = 365;

/** Categorías que se pueden recortar en el escenario de ajustar gastos. */
export const FLEXIBLE_CATEGORIES = [
  'restaurants',
  'entertainment',
  'shopping',
  'subscriptions',
  'other_expense',
] as const;

/** Un recorte sugerido no pasa de la mitad de lo gastado en la categoría. */
export const MAX_CUT_SHARE = 0.5;

/** Cuota fija de un crédito (sistema francés). */
export function installmentCents(amountCents: number, installments: number, monthlyRate: number): number {
  const n = Math.max(1, Math.floor(installments));
  if (monthlyRate <= 0) return Math.ceil(amountCents / n);
  return Math.ceil((amountCents * monthlyRate) / (1 - Math.pow(1 + monthlyRate, -n)));
}

/** Pagos que genera la compra si se hace el día [date]. */
export function purchaseOutflows(p: Purchase, date: string = p.date): ProjectionEvent[] {
  const events: ProjectionEvent[] = [];
  if (p.method === 'account') {
    events.push({
      date,
      name: p.name,
      amountCents: -(p.amountCents + Math.round((p.amountCents * 4) / 1000)),
      certainty: 'purchase',
    });
  } else {
    const n = Math.max(1, Math.floor(p.installments));
    const cuota = installmentCents(p.amountCents, n, p.monthlyRate);
    for (let k = 1; k <= n; k++) {
      events.push({
        date: addMonths(date, k),
        name: `${p.name} (${k}/${n})`,
        amountCents: -cuota,
        certainty: 'purchase',
      });
    }
  }
  if (p.extraCents > 0) {
    events.push({ date, name: p.name, amountCents: -p.extraCents, certainty: 'purchase' });
  }
  return events;
}

export interface ScenarioNow {
  readonly lowestCents: number;
  readonly lowestDate: string;
  readonly risk: Risk;
  /** Cuánto de lo reservado (metas, montos libres) se tocaría. */
  readonly touchesReservedCents: number;
  readonly balanceAfterCents: number;
}

export interface CategoryCut {
  readonly category: string;
  readonly monthlyCents: number;
}

export interface Simulation {
  readonly totalCostCents: number;
  readonly interestCents: number;
  /** Cuota mensual si es con tarjeta; cero si sale de una cuenta. */
  readonly monthlyPaymentCents: number;
  readonly before: { readonly lowestCents: number; readonly risk: Risk };
  readonly now: ScenarioNow;
  /** Primera fecha desde la elegida en que la compra no toca lo reservado;
   * nula si no la hay en un año. */
  readonly laterDate: string | null;
  /** Recorte mensual para comprar en la fecha elegida sin tocar lo
   * reservado (cero si no hace falta). */
  readonly adjust: {
    readonly monthlyCutCents: number;
    readonly months: number;
    readonly cuts: readonly CategoryCut[];
    /** Los recortes sugeridos alcanzan. */
    readonly feasible: boolean;
  };
}

function scenario(base: ProjectionInputs, outflows: ProjectionEvent[], date: string): {
  projection: Projection;
  now: ScenarioNow;
} {
  const projection = project(base, SIMULATION_DAYS, outflows);
  const after = projection.days.find((d) => d.date === date) ?? projection.days[0];
  return {
    projection,
    now: {
      lowestCents: projection.lowest.balanceCents,
      lowestDate: projection.lowest.date,
      risk: projection.risk,
      touchesReservedCents: Math.max(0, base.reservedCents - projection.lowest.balanceCents),
      balanceAfterCents: after.balanceCents,
    },
  };
}

export function simulatePurchase(inputs: ProjectionInputs, p: Purchase): Simulation {
  const date = p.date < inputs.today ? inputs.today : p.date;
  const outflows = purchaseOutflows(p, date);
  const totalCost = -outflows.reduce((s, e) => s + e.amountCents, 0);
  const before = project(inputs, SIMULATION_DAYS);
  const { now } = scenario(inputs, outflows, date);

  // Más adelante: la primera fecha en que no se toca lo reservado.
  let laterDate: string | null = null;
  const last = addDays(inputs.today, SIMULATION_DAYS - 1);
  for (let offset = 0; ; offset++) {
    const candidate = addDays(date, offset);
    if (candidate > last) break;
    const result = scenario(inputs, purchaseOutflows(p, candidate), candidate);
    if (result.now.touchesReservedCents === 0) {
      laterDate = candidate;
      break;
    }
  }

  // Ajustando gastos: repartir lo que falta entre los meses hasta el punto
  // más bajo, recortando las categorías flexibles en proporción a lo que
  // se gasta en ellas (máximo la mitad de cada una).
  const needed = now.touchesReservedCents;
  const months = Math.max(1, Math.ceil((daysBetween(inputs.today, now.lowestDate) + 1) / 30));
  const monthlyCut = Math.ceil(needed / months);
  const flexible = inputs.recentSpend.filter((s) =>
    (FLEXIBLE_CATEGORIES as readonly string[]).includes(s.category) && s.cents > 0
  );
  const flexibleTotal = flexible.reduce((s, c) => s + c.cents, 0);
  const cuts: CategoryCut[] = monthlyCut === 0 || flexibleTotal === 0 ? [] : flexible.map((c) => ({
    category: c.category,
    monthlyCents: Math.min(
      Math.ceil((monthlyCut * c.cents) / flexibleTotal),
      Math.floor(c.cents * MAX_CUT_SHARE),
    ),
  })).filter((c) => c.monthlyCents > 0);
  const covered = cuts.reduce((s, c) => s + c.monthlyCents, 0);

  return {
    totalCostCents: totalCost,
    interestCents: p.method === 'card'
      ? Math.max(0, totalCost - p.amountCents - p.extraCents)
      : 0,
    monthlyPaymentCents: p.method === 'card'
      ? installmentCents(p.amountCents, p.installments, p.monthlyRate)
      : 0,
    before: { lowestCents: before.lowest.balanceCents, risk: before.risk },
    now,
    laterDate,
    adjust: {
      monthlyCutCents: monthlyCut,
      months,
      cuts,
      feasible: monthlyCut === 0 || covered >= monthlyCut,
    },
  };
}
