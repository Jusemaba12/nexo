// Casos calculados a mano. Los mismos vencimientos que
// supabase/tests/budgets_obligations_test.sql y obligation_schedule.dart.

import { assertEquals } from 'jsr:@std/assert@1.0.13';
import { addMonths, dueDate } from './dates.ts';
import {
  dailyVariable,
  monthlySummary,
  project,
  type ProjectionInputs,
  savingsCapacity,
  scheduledEvents,
} from './projection.ts';
import { installmentCents, purchaseOutflows, simulatePurchase } from './simulation.ts';

const PESO = 100;

function inputs(overrides: Partial<ProjectionInputs> = {}): ProjectionInputs {
  return {
    today: '2026-11-24',
    balanceCents: 3_000_000 * PESO,
    reservedCents: 500_000 * PESO,
    obligations: [
      {
        id: 'o1', name: 'Arriendo', amountCents: 1_000_000 * PESO,
        frequency: 'monthly', anchor: '2026-11-30', periodsDone: 0, gmfCents: 4_000 * PESO,
      },
    ],
    incomes: [
      {
        id: 'i1', name: 'Sueldo', amountCents: 4_000_000 * PESO,
        frequency: 'monthly', anchor: '2026-12-15', periodsDone: 0,
      },
    ],
    variable: { spentCents: 900_000 * PESO, days: 90 },
    budgetsCents: 0,
    recentSpend: [
      { category: 'housing', cents: 1_000_000 * PESO },
      { category: 'restaurants', cents: 300_000 * PESO },
      { category: 'shopping', cents: 100_000 * PESO },
    ],
    ...overrides,
  };
}

Deno.test('fechas: meses sin corrimiento y vencimientos como en SQL', () => {
  assertEquals(addMonths('2026-01-31', 1), '2026-02-28');
  assertEquals(dueDate('2026-01-31', 'monthly', 2), '2026-03-31');
  assertEquals(dueDate('2026-01-31', 'biweekly', 2), '2026-02-28');
  assertEquals(dueDate('2026-03-15', 'yearly', 1), '2027-03-15');
  assertEquals(dueDate('2026-03-15', 'once', 5), '2026-03-15');
});

Deno.test('gasto variable diario: historia, presupuestos o nada', () => {
  assertEquals(dailyVariable(inputs()), { cents: 10_000 * PESO, basis: 'history' });
  assertEquals(
    dailyVariable(inputs({ variable: { spentCents: 100, days: 5 }, budgetsCents: 900_000 * PESO })),
    { cents: 30_000 * PESO, basis: 'budgets' },
  );
  assertEquals(
    dailyVariable(inputs({ variable: { spentCents: 300_000 * PESO, days: 5 } })),
    { cents: 10_000 * PESO, basis: 'history' },
  );
  assertEquals(
    dailyVariable(inputs({ variable: { spentCents: 0, days: 0 } })),
    { cents: 0, basis: 'none' },
  );
});

Deno.test('eventos: el pago vencido cuenta hoy; el ingreso que no llegó no', () => {
  const events = scheduledEvents(inputs({
    obligations: [{
      id: 'o', name: 'Internet', amountCents: 100 * PESO, frequency: 'monthly',
      anchor: '2026-11-20', periodsDone: 0,
    }],
    incomes: [{
      id: 'i', name: 'Pago atrasado', amountCents: 50 * PESO, frequency: 'once',
      anchor: '2026-11-10', periodsDone: 0,
    }],
  }), '2026-12-31');
  assertEquals(events.map((e) => [e.date, e.amountCents]), [
    ['2026-11-24', -100 * PESO],
    ['2026-12-20', -100 * PESO],
  ]);
});

Deno.test('proyección de 30 días: saldo, punto más bajo y riesgo', () => {
  const p = project(inputs(), 30);
  assertEquals(p.days.length, 30);
  assertEquals(p.days[0], { date: '2026-11-24', balanceCents: 2_990_000 * PESO });
  // El 30 de noviembre sale el arriendo con 4x1000.
  assertEquals(
    p.days.find((d) => d.date === '2026-11-30')!.balanceCents,
    (3_000_000 - 7 * 10_000 - 1_004_000) * PESO,
  );
  // Punto más bajo el 14 de diciembre, justo antes del sueldo.
  assertEquals(p.lowest, { date: '2026-12-14', balanceCents: (3_000_000 - 21 * 10_000 - 1_004_000) * PESO });
  assertEquals(p.risk, 'ok');
  assertEquals(p.endCents, (3_000_000 - 30 * 10_000 - 1_004_000 + 4_000_000) * PESO);

  assertEquals(project(inputs({ balanceCents: 1_500_000 * PESO }), 30).risk, 'tight');
  assertEquals(project(inputs({ balanceCents: 500_000 * PESO }), 30).risk, 'short');
});

Deno.test('12 meses: resumen por mes y capacidad de ahorro', () => {
  const p = project(inputs(), 365);
  const months = monthlySummary(p);
  const december = months.find((m) => m.month === '2026-12')!;
  assertEquals(december.complete, true);
  assertEquals(december.incomesCents, 4_000_000 * PESO);
  assertEquals(december.obligationsCents, 1_004_000 * PESO);
  assertEquals(december.variableCents, 31 * 10_000 * PESO);
  assertEquals(months[0].complete, false);
  // Cada mes completo deja 4.000.000 − 1.004.000 − días × 10.000.
  const capacity = savingsCapacity(p);
  assertEquals(capacity > 2_650_000 * PESO && capacity < 2_720_000 * PESO, true);
});

Deno.test('cuotas con interés (sistema francés) y pagos de una compra', () => {
  assertEquals(installmentCents(1_000_000 * PESO, 12, 0.02), 9_455_960);
  assertEquals(installmentCents(1_200_000 * PESO, 3, 0), 400_000 * PESO);
  const account = purchaseOutflows({
    name: 'Nevera', amountCents: 1_000_000 * PESO, date: '2026-11-24',
    method: 'account', installments: 1, monthlyRate: 0, extraCents: 50_000 * PESO,
  });
  assertEquals(account.map((e) => e.amountCents), [-1_004_000 * PESO, -50_000 * PESO]);
  const card = purchaseOutflows({
    name: 'Nevera', amountCents: 1_200_000 * PESO, date: '2026-11-24',
    method: 'card', installments: 3, monthlyRate: 0, extraCents: 0,
  });
  assertEquals(card.map((e) => e.date), ['2026-12-24', '2027-01-24', '2027-02-24']);
});

Deno.test('simulador: ahora toca lo reservado; más adelante no; o recortando', () => {
  const s = simulatePurchase(inputs(), {
    name: 'Televisor', amountCents: 1_400_000 * PESO, date: '2026-11-24',
    method: 'account', installments: 1, monthlyRate: 0, extraCents: 0,
  });
  assertEquals(s.totalCostCents, 1_405_600 * PESO);
  assertEquals(s.before.risk, 'ok');
  // Comprar hoy deja el punto más bajo (14 dic) por debajo de lo reservado.
  const lowest = (3_000_000 - 21 * 10_000 - 1_004_000 - 1_405_600) * PESO;
  assertEquals(s.now.lowestCents, lowest);
  assertEquals(s.now.risk, 'tight');
  assertEquals(s.now.touchesReservedCents, 500_000 * PESO - lowest);
  // Después del sueldo del 15 de diciembre ya no toca lo reservado.
  assertEquals(s.laterDate, '2026-12-15');
  // Ajustando: lo que falta en 1 mes, solo en categorías flexibles.
  assertEquals(s.adjust.months, 1);
  assertEquals(s.adjust.monthlyCutCents, 500_000 * PESO - lowest);
  assertEquals(s.adjust.cuts.map((c) => c.category), ['restaurants', 'shopping']);
  // 119.600: 89.700 en restaurantes y 29.900 en compras (menos de la mitad
  // de lo que se gasta en cada una), así que alcanza.
  assertEquals(s.adjust.cuts.map((c) => c.monthlyCents), [89_700 * PESO, 29_900 * PESO]);
  assertEquals(s.adjust.feasible, true);

  const cheap = simulatePurchase(inputs(), {
    name: 'Audífonos', amountCents: 100_000 * PESO, date: '2026-11-24',
    method: 'card', installments: 3, monthlyRate: 0.02, extraCents: 0,
  });
  assertEquals(cheap.now.touchesReservedCents, 0);
  assertEquals(cheap.laterDate, '2026-11-24');
  assertEquals(cheap.adjust.monthlyCutCents, 0);
  assertEquals(cheap.adjust.feasible, true);
  assertEquals(cheap.interestCents > 0, true);
});

Deno.test('simulador: si recortar no alcanza, lo dice', () => {
  const s = simulatePurchase(inputs(), {
    name: 'Moto', amountCents: 2_500_000 * PESO, date: '2026-11-24',
    method: 'account', installments: 1, monthlyRate: 0, extraCents: 0,
  });
  assertEquals(s.now.risk, 'short');
  // Como mucho la mitad de restaurantes (150.000) y de compras (50.000).
  assertEquals(s.adjust.cuts.reduce((t, c) => t + c.monthlyCents, 0), 200_000 * PESO);
  assertEquals(s.adjust.feasible, false);
});
