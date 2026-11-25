import { assertEquals } from 'jsr:@std/assert@1.0.13';
import { handle, readPurchase } from './handler.ts';

const ROW = {
  today: '2026-11-24',
  balance_cents: 300_000_000,
  reserved_cents: 50_000_000,
  obligations: [{
    id: 'o1', name: 'Arriendo', amount_cents: 100_000_000, frequency: 'monthly',
    anchor_due: '2026-11-30', periods_done: 0, gmf_cents: 400_000,
  }],
  incomes: [{
    id: 'i1', name: 'Sueldo', amount_cents: 400_000_000, frequency: 'monthly',
    anchor_date: '2026-12-15', periods_done: 0,
  }],
  variable: { spent_cents: 90_000_000, days: 90 },
  budgets_cents: 0,
  recent_spend: [{ category: 'restaurants', cents: 30_000_000 }],
};

const post = (body: unknown) =>
  new Request('https://example.test/finance', {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify(body),
  });

Deno.test('proyección con horizontes, puntos, meses y capacidad de ahorro', async () => {
  const response = await handle(post({ action: 'projection' }), () => Promise.resolve(ROW));
  assertEquals(response.status, 200);
  const { data } = await response.json();
  assertEquals(data.points.length, 365);
  assertEquals(data.horizons.map((h: { days: number }) => h.days), [7, 15, 30, 90, 365]);
  assertEquals(data.horizons[2].lowest_date, '2026-12-14');
  assertEquals(data.horizons[0].risk, 'ok');
  assertEquals(data.variable_basis, 'history');
  assertEquals(data.events[0].certainty, 'scheduled');
  assertEquals(typeof data.savings_capacity_cents, 'number');
});

Deno.test('simulación y validación de la compra', async () => {
  const ok = await handle(post({
    action: 'simulate',
    purchase: { name: 'Televisor', amount_cents: 140_000_000, date: '2026-11-24', method: 'account' },
  }), () => Promise.resolve(ROW));
  const { data } = await ok.json();
  assertEquals(data.later_date, '2026-12-15');
  assertEquals(data.now.risk, 'tight');

  const bad = await handle(post({ action: 'simulate', purchase: { amount_cents: -1, method: 'account' } }),
    () => Promise.resolve(ROW));
  assertEquals(bad.status, 400);
  assertEquals(readPurchase({ purchase: { amount_cents: 100, method: 'card', installments: 60 } }, '2026-11-24'), null);
  assertEquals(readPurchase({ purchase: { amount_cents: 100, method: 'card', monthly_rate: 0.5 } }, '2026-11-24'), null);
});

Deno.test('errores: acción, cuerpo y sin hogar', async () => {
  const load = () => Promise.resolve(ROW);
  assertEquals((await handle(post({ action: 'otra' }), load)).status, 400);
  assertEquals((await handle(new Request('https://x.test', { method: 'POST', body: '{' }), load)).status, 400);
  const noHousehold = await handle(post({ action: 'projection' }), () => Promise.reject(new Error('not_a_member')));
  assertEquals(noHousehold.status, 403);
  assertEquals((await handle(new Request('https://x.test', { method: 'OPTIONS' }), load)).status, 200);
});

const WITH_LOANS = {
  ...ROW,
  loans: [
    { id: 'l1', borrower: 'Carlos', pending_cents: 30_000_000, due_on: '2026-12-10' },
    { id: 'l2', borrower: 'Laura', pending_cents: 10_000_000, due_on: '2026-11-20' },
    { id: 'l3', borrower: 'Pedro', pending_cents: 5_000_000, due_on: null },
  ],
};

Deno.test('préstamos: lo pendiente va aparte y no cambia la proyección', async () => {
  const load = () => Promise.resolve(WITH_LOANS);
  const withLoans = await (await handle(post({ action: 'projection' }), load)).json();
  const without = await (await handle(post({ action: 'projection' }), () => Promise.resolve(ROW)))
    .json();
  assertEquals(withLoans.data.points, without.data.points);
  assertEquals(withLoans.data.receivables, {
    pending_cents: 45_000_000,
    probable_cents: 30_000_000,
    unconfirmed_cents: 15_000_000,
    overdue_cents: 10_000_000,
  });
  assertEquals(without.data.receivables.pending_cents, 0);
});

Deno.test('préstamos: la consulta dice de quién, cuándo y su estado', async () => {
  const response = await handle(post({ action: 'loans' }), () => Promise.resolve(WITH_LOANS));
  const { data } = await response.json();
  assertEquals(data.pending_cents, 45_000_000);
  assertEquals(data.balance_if_probable_returns_cents, 330_000_000);
  assertEquals(
    data.loans.map((l: { borrower: string; status: string }) => `${l.borrower}:${l.status}`),
    ['Carlos:probable', 'Laura:overdue', 'Pedro:no_date'],
  );
});
