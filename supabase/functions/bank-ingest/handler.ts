// Lógica de bank-ingest sin dependencias de red, para probarla: valida la
// petición del script, filtra remitentes, lee cada alerta y entrega el
// resultado a `ingest` (que en producción llama a la función SQL
// ingest_bank_email con la clave de servicio).
//
// Los correos son datos, nunca instrucciones: no hay IA en este camino y el
// texto solo se compara con patrones fijos.

import {
  isBancolombiaSender,
  parseBancolombiaEmail,
} from '../_shared/banks/bancolombia.ts';
import type { ParsedMovement } from '../_shared/banks/movement.ts';
import { json, preflight, sha256Hex } from '../_shared/http.ts';

export const MAX_MESSAGES = 50;
export const MAX_BODY_CHARS = 20000;

export interface IncomingMessage {
  readonly id: string;
  readonly from: string;
  readonly subject: string;
  readonly date: string;
  readonly body: string;
}

export interface IngestInput {
  readonly keyHash: string;
  readonly messageId: string;
  readonly sender: string;
  readonly receivedAt: string;
  readonly sentence: string;
  readonly parsed: Record<string, unknown> | null;
}

export type IngestResult =
  | { status: 'posted' | 'unparsed' | 'no_account' | 'ignored'; duplicate: boolean }
  | { error: 'invalid_key' | 'failed' };

export type Ingest = (input: IngestInput) => Promise<IngestResult>;

/** El movimiento con los nombres de columnas que espera la función SQL. */
export function toRow(movement: ParsedMovement): Record<string, unknown> {
  return {
    bank: movement.bank,
    kind: movement.kind,
    direction: movement.direction,
    amount_cents: movement.amountCents,
    occurred_at: movement.occurredAt,
    account_digits: movement.accountDigits,
    card_digits: movement.cardDigits,
    account_type: movement.accountType,
    counterparty: movement.counterparty,
    description: movement.description,
  };
}

function readMessages(body: unknown): IncomingMessage[] | null {
  if (typeof body !== 'object' || body === null) return null;
  const list = (body as { messages?: unknown }).messages;
  if (!Array.isArray(list) || list.length > MAX_MESSAGES) return null;
  const messages: IncomingMessage[] = [];
  for (const item of list) {
    if (typeof item !== 'object' || item === null) return null;
    const m = item as Record<string, unknown>;
    if (typeof m.id !== 'string' || m.id.length === 0 || m.id.length > 200) {
      return null;
    }
    messages.push({
      id: m.id,
      from: typeof m.from === 'string' ? m.from.slice(0, 200) : '',
      subject: typeof m.subject === 'string' ? m.subject.slice(0, 200) : '',
      date: typeof m.date === 'string' ? m.date : '',
      body: typeof m.body === 'string' ? m.body.slice(0, MAX_BODY_CHARS) : '',
    });
  }
  return messages;
}

function receivedAt(date: string): string {
  const parsed = new Date(date);
  return Number.isNaN(parsed.getTime())
    ? new Date().toISOString()
    : parsed.toISOString();
}

export async function handle(request: Request, ingest: Ingest): Promise<Response> {
  if (request.method === 'OPTIONS') return preflight();
  if (request.method !== 'POST') return json({ error: 'method_not_allowed' }, 405);

  const key = request.headers.get('x-sync-key') ?? '';
  if (!/^nexo_[0-9a-f]{48}$/.test(key)) return json({ error: 'invalid_key' }, 401);

  let body: unknown;
  try {
    body = await request.json();
  } catch {
    return json({ error: 'invalid_body' }, 400);
  }
  const messages = readMessages(body);
  if (messages === null) return json({ error: 'invalid_body' }, 400);

  const keyHash = await sha256Hex(key);
  const results: Array<{ id: string; status: string }> = [];
  for (const message of messages) {
    // Solo cuenta el remitente: un correo de otro que imite el texto del
    // banco no se guarda (phishing).
    if (!isBancolombiaSender(message.from)) {
      results.push({ id: message.id, status: 'skipped' });
      continue;
    }
    const { sentence, movement } = parseBancolombiaEmail(message);
    const result = await ingest({
      keyHash,
      messageId: message.id,
      sender: message.from,
      receivedAt: receivedAt(message.date),
      // Sin frase reconocible, el asunto basta para revisarlo en la app.
      sentence: sentence ?? message.subject,
      parsed: movement ? toRow(movement) : null,
    });
    if ('error' in result) {
      if (result.error === 'invalid_key') return json({ error: 'invalid_key' }, 401);
      results.push({ id: message.id, status: 'failed' });
      continue;
    }
    results.push({
      id: message.id,
      status: result.duplicate ? 'duplicate' : result.status,
    });
  }
  return json({ results });
}
