import { assertEquals } from 'jsr:@std/assert@1.0.13';
import { piecesToLines } from '../_shared/statements/pdf_lines.ts';
import type { StatementLine } from '../_shared/statements/statement.ts';
import { handle } from './handler.ts';

const request = (body: unknown) =>
  new Request('https://example.test/statement-import', {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify(body),
  });

const NU: StatementLine[] = [
  ['Nu Placa', 'Número de Cuenta', 'Período'],
  ['ABC123', '12345678', '01 - 31 OCT 2026'],
  ['Tu dinero al inicio del mes', '$1.000,00'],
  ['Lo que entró a tu cuenta', '+$500,00'],
  ['Lo que salió de tu cuenta'],
  ['-$0,00'],
  ['Tu dinero a final del mes', '$1.500,00'],
  ['Nu Financiera'],
  ['Movimientos'],
  ['5 oct', 'Recibiste de Persona Ejemplo', '+$500,00'],
  ['¿Tienes preguntas sobre tu extracto?'],
];

Deno.test('agrupa los trozos del PDF en filas de izquierda a derecha', () => {
  assertEquals(
    piecesToLines([
      { x: 461, y: 500, text: '+$500,00' },
      { x: 68, y: 501, text: '5 oct' },
      { x: 121, y: 500.5, text: 'Recibiste de Persona Ejemplo' },
      { x: 116, y: 600, text: 'Movimientos' },
    ]),
    [['Movimientos'], ['5 oct', 'Recibiste de Persona Ejemplo', '+$500,00']],
  );
});

Deno.test('devuelve la vista previa del extracto de Nu', async () => {
  const response = await handle(request({ pdf_base64: btoa('pdf') }), () => Promise.resolve(NU));
  assertEquals(response.status, 200);
  const { data } = await response.json();
  assertEquals(data.bank, 'nu');
  assertEquals(data.balanced, true);
  assertEquals(data.movements.length, 1);
  assertEquals(data.movements[0].amount_cents, 50000);
});

Deno.test('errores: cuerpo, PDF ilegible y extracto no soportado', async () => {
  const lines = () => Promise.resolve(NU);
  assertEquals((await handle(request({}), lines)).status, 400);
  assertEquals((await handle(request({ pdf_base64: '%%%' }), lines)).status, 400);
  const unreadable = await handle(
    request({ pdf_base64: btoa('x') }),
    () => Promise.reject(new Error('roto')),
  );
  assertEquals(unreadable.status, 422);
  assertEquals((await unreadable.json()).error.code, 'unreadable');
  const other = await handle(
    request({ pdf_base64: btoa('x') }),
    () => Promise.resolve([['Otro banco']]),
  );
  assertEquals((await other.json()).error.code, 'unsupported_statement');
  const options = await handle(new Request('https://x.test', { method: 'OPTIONS' }), lines);
  assertEquals(options.status, 200);
});
