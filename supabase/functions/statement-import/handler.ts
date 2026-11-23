// Vista previa de un extracto: recibe el PDF, lo lee y devuelve lo que
// encontró. No guarda nada; la app lo muestra y, si el hogar confirma, lo
// importa con la función SQL import_statement. Sin IA.

import { json, preflight } from '../_shared/http.ts';
import { parseNuStatement } from '../_shared/statements/nu.ts';
import type { ParsedStatement, StatementLine } from '../_shared/statements/statement.ts';

/** Un extracto mensual no debería pesar más. */
export const MAX_BYTES = 5 * 1024 * 1024;

const error = (code: string, status: number) =>
  json({ error: { code, message: code } }, status);

export function toPreview(statement: ParsedStatement): Record<string, unknown> {
  return {
    bank: statement.bank,
    period_start: statement.periodStart,
    period_end: statement.periodEnd,
    balanced: statement.balanced,
    summary: {
      opening_cents: statement.summary.openingCents,
      inflow_cents: statement.summary.inflowCents,
      outflow_cents: statement.summary.outflowCents,
      tax_cents: statement.summary.taxCents,
      fees_cents: statement.summary.feesCents,
      yields_cents: statement.summary.yieldsCents,
      closing_cents: statement.summary.closingCents,
    },
    movements: statement.movements.map((m) => ({
      key: m.key,
      date: m.date,
      description: m.description,
      amount_cents: m.amountCents,
      direction: m.direction,
      kind: m.kind,
    })),
    unknown: statement.unknown,
  };
}

export async function handle(
  request: Request,
  readLines: (data: Uint8Array) => Promise<StatementLine[]>,
): Promise<Response> {
  if (request.method === 'OPTIONS') return preflight();
  if (request.method !== 'POST') return error('method_not_allowed', 405);

  let pdfBase64: unknown;
  try {
    ({ pdf_base64: pdfBase64 } = await request.json());
  } catch {
    return error('invalid_body', 400);
  }
  if (typeof pdfBase64 !== 'string' || pdfBase64.length === 0) {
    return error('invalid_body', 400);
  }
  if (pdfBase64.length > (MAX_BYTES * 4) / 3 + 4) return error('too_large', 413);
  let data: Uint8Array;
  try {
    data = Uint8Array.from(atob(pdfBase64), (c) => c.charCodeAt(0));
  } catch {
    return error('invalid_body', 400);
  }

  let lines: StatementLine[];
  try {
    lines = await readLines(data);
  } catch (e) {
    console.error('statement-import: PDF ilegible', e instanceof Error ? e.message : e);
    return error('unreadable', 422);
  }
  const statement = parseNuStatement(lines);
  if (statement === null) return error('unsupported_statement', 422);
  return json({ data: toPreview(statement) });
}
