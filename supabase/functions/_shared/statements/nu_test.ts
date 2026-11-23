// Filas como las devuelve pdf.js de un extracto real de Nu, anonimizadas:
// nombres, valores, placa y número de cuenta inventados; textos y orden
// reales (docs/extractos-nu.md).

import { assertEquals, assertObjectMatch } from 'jsr:@std/assert@1.0.13';
import { nuMoney, parseNuStatement } from './nu.ts';
import type { StatementLine } from './statement.ts';

function statement(movements: StatementLine[], closing = '$50.206,20'): StatementLine[] {
  return [
    ['Hola, Nombre'],
    ['Llegó tu extracto de Octubre'],
    ['Nombre Apellido Ejemplo'],
    ['calle 1 #2-3'],
    ['CC-1000000000'],
    ['Nu Placa', 'Número de Cuenta', 'Período'],
    ['ABC123', '12345678', '01 - 31 OCT 2026'],
    ['Si solo tienes unos minutos, hicimos un resumen para ti'],
    ['Dinero Disponible', 'Resumen de tus movimientos'],
    ['Tu dinero al inicio del mes', '$1.000,00'],
    ['Dinero en tu Cuenta Nu'],
    ['Lo que entró a tu cuenta', '+$250.000,00'],
    ['$40.000,00'],
    ['Rendimientos', '0,10% Efectivo Anual'],
    ['Lo que salió de tu cuenta'],
    ['-$200.000,00'],
    ['$0,00'],
    ['Impuesto del 4x1000', '-$800,00'],
    ['Dinero en tus cajitas'],
    ['Costos por retiro', '$0,00'],
    ['$10.206,20'],
    ['Rendimientos', '9,35% Efectivo Anual'],
    ['Rendimiento total de tu cuenta', '+$6,20'],
    ['+$6,20'],
    ['Tu dinero a final del mes', closing],
    ['Nu Colombia Compañía de Financiamiento S.A.'],
    ['Nu Financiera', 'Los rendimientos que genera tu cuenta los'],
    ['1/2'],
    ['Movimientos'],
    ...movements,
    ['Impuesto del 4x1000'],
    ['-$800,00'],
    ['Rendimiento total de tu cuenta', '+$6,20'],
    ['Los rendimientos se pagan a diario'],
    ['¿Tienes preguntas sobre tu extracto?'],
    ['Puedes contactar al Defensor del consumidor'],
  ];
}

const MOVEMENTS: StatementLine[] = [
  ['20 oct', 'Recibiste de Persona Uno Ejemplo', '+$249.800,00'],
  ['20 oct', 'Recibiste de Persona Dos Ejemplo', '+$100,00'],
  ['20 oct', 'Recibiste de Persona Dos', '+$100,00'],
  ['20 oct', 'Enviaste a Persona Dos Ejemplo', '-$200.000,00'],
];

Deno.test('valores con signo y con cero', () => {
  assertEquals(nuMoney('+$128.000,00'), 12800000);
  assertEquals(nuMoney('-$508,00'), -50800);
  assertEquals(nuMoney('$0,00'), 0);
  assertEquals(nuMoney('$1.811,77'), 181177);
  assertEquals(nuMoney('0,10% Efectivo Anual'), null);
});

Deno.test('lee período, resumen y movimientos, y cuadra', () => {
  const parsed = parseNuStatement(statement(MOVEMENTS))!;
  assertEquals(parsed.periodStart, '2026-10-01');
  assertEquals(parsed.periodEnd, '2026-10-31');
  assertEquals(parsed.summary, {
    openingCents: 100000,
    inflowCents: 25000000,
    outflowCents: 20000000,
    taxCents: 80000,
    feesCents: 0,
    yieldsCents: 620,
    closingCents: 5020620,
  });
  assertEquals(parsed.balanced, true);
  assertEquals(parsed.unknown, []);
  assertEquals(parsed.movements.length, 6);
  assertObjectMatch(parsed.movements[0], {
    date: '2026-10-20',
    description: 'Recibiste de Persona Uno Ejemplo',
    amountCents: 24980000,
    direction: 'in',
    kind: 'transfer_in',
  });
  assertObjectMatch(parsed.movements[3], { direction: 'out', kind: 'transfer_out' });
  // El 4x1000 y los rendimientos del mes, con la fecha de cierre.
  assertObjectMatch(parsed.movements[4], {
    kind: 'tax', date: '2026-10-31', amountCents: 80000, direction: 'out',
  });
  assertObjectMatch(parsed.movements[5], {
    kind: 'yield', date: '2026-10-31', amountCents: 620, direction: 'in',
  });
});

Deno.test('dos movimientos iguales tienen claves distintas', () => {
  const same: StatementLine[] = [
    ['20 oct', 'Recibiste de Persona Uno Ejemplo', '+$125.000,00'],
    ['20 oct', 'Recibiste de Persona Uno Ejemplo', '+$125.000,00'],
    ['20 oct', 'Enviaste a Persona Dos Ejemplo', '-$200.000,00'],
  ];
  const parsed = parseNuStatement(statement(same))!;
  assertEquals(parsed.balanced, true);
  const keys = parsed.movements.map((m) => m.key);
  assertEquals(new Set(keys).size, keys.length);
});

Deno.test('si no cuadra se marca para no importarlo', () => {
  assertEquals(parseNuStatement(statement(MOVEMENTS, '$60.000,00'))!.balanced, false);
  const missing = parseNuStatement(statement(MOVEMENTS.slice(1)))!;
  assertEquals(missing.balanced, false);
});

Deno.test('una fila desconocida se muestra aparte', () => {
  const parsed = parseNuStatement(
    statement([...MOVEMENTS, ['Algo que no es un movimiento']]),
  )!;
  assertEquals(parsed.unknown, ['Algo que no es un movimiento']);
  assertEquals(parsed.balanced, true);
});

Deno.test('una fila con fecha y valor de un tipo nuevo se lee como «otro»', () => {
  const parsed = parseNuStatement(statement([
    ['20 oct', 'Recibiste de Persona Uno Ejemplo', '+$250.000,00'],
    ['21 oct', 'Compra en TIENDA EJEMPLO', '-$200.000,00'],
  ]))!;
  assertObjectMatch(parsed.movements[1], { kind: 'other', direction: 'out' });
  assertEquals(parsed.balanced, true);
});

Deno.test('otro documento no es un extracto de Nu', () => {
  assertEquals(parseNuStatement([['Extracto de otro banco'], ['01 - 31 OCT 2026']]), null);
});
