// Alertas de movimientos de Bancolombia (docs/correos-bancolombia.md). Los
// formatos salen de correos reales; no se inventa ninguno. Lo que no encaja
// devuelve null y va a la bandeja de revisión.

import { parseAmountCents } from './amount.ts';
import type { BankEmail, MovementKind, ParsedMovement } from './movement.ts';

/** Remitentes de las alertas de movimientos; cualquier otro se descarta. */
export const BANCOLOMBIA_SENDERS: readonly string[] = [
  'alertasynotificaciones@ayn.notificacionesbancolombia.com',
  'alertasynotificaciones@an.notificacionesbancolombia.com',
  'alertasynotificaciones@bancolombia.com.co',
];

/** Dirección del remitente, sin el nombre («Nombre <correo>»). */
export function senderAddress(from: string): string {
  const angle = /<([^>]+)>/.exec(from);
  return (angle ? angle[1] : from).trim().toLowerCase();
}

export function isBancolombiaSender(from: string): boolean {
  return BANCOLOMBIA_SENDERS.includes(senderAddress(from));
}

// Lo que sigue a la frase del movimiento en las plantillas conocidas.
const SENTENCE_END = [
  '¿Dudas',
  'Si tienes dudas',
  '¿Tienes dudas',
  'Con Bre-b',
  'Con llaves',
  'Con codigo',
  'Con código',
  'Estamos cerca',
  'Siempre a tu lado',
];

/**
 * La frase del movimiento («Bancolombia: Compraste … a las 19:38.»), sin el
 * relleno del correo. El cuerpo es HTML convertido a texto: con tablas
 * (`| … |`) o con saltos de línea, según el remitente.
 */
export function alertSentence(body: string): string | null {
  const flat = body.replace(/\|/g, ' ').replace(/\s+/g, ' ');
  const start = flat.indexOf('Bancolombia:');
  if (start < 0) return null;
  let sentence = flat.slice(start + 'Bancolombia:'.length, start + 700);
  for (const end of SENTENCE_END) {
    const at = sentence.indexOf(end);
    if (at >= 0) sentence = sentence.slice(0, at);
  }
  sentence = sentence.trim().replace(/[.\s]+$/, '');
  return sentence.length > 0 ? sentence : null;
}

const MONEY = String.raw`\$\s?([\d.,]+)`;
const DATE = String.raw`(\d{1,2}/\d{1,2}/\d{2,4})`;
const TIME = String.raw`(\d{1,2}:\d{2})`;
// Algunas plantillas traen segundos («10:09:13»); se ignoran.
const TIME_SECONDS = String.raw`(\d{1,2}:\d{2})(?::\d{2})?`;
const DIGITS = String.raw`\*{1,2}(\d{4})`;

interface Rule {
  readonly kind: MovementKind;
  readonly pattern: RegExp;
  readonly read: (m: RegExpExecArray) => Omit<
    ParsedMovement,
    'bank' | 'kind' | 'direction' | 'amountCents' | 'occurredAt'
  > & { amount: string; date: string; time: string };
}

const OUT: readonly MovementKind[] = [
  'purchase',
  'withdrawal',
  'transfer_out',
  'key_transfer_out',
  'qr_payment',
  'button_payment',
];

function clean(text: string): string {
  return text.replace(/\s+/g, ' ').trim();
}

const RULES: readonly Rule[] = [
  {
    kind: 'purchase',
    pattern: new RegExp(
      String.raw`^Compraste ${MONEY} en (.+?) con tu T\.Deb ${DIGITS},? el ${DATE} a las ${TIME}`,
      'i',
    ),
    read: (m) => ({
      amount: m[1], date: m[4], time: m[5],
      counterparty: clean(m[2]), description: clean(m[2]),
      accountDigits: null, cardDigits: m[3], accountType: null,
    }),
  },
  {
    kind: 'withdrawal',
    pattern: new RegExp(
      String.raw`^Retiraste ${MONEY} en (.+?) de tu T\.Deb ${DIGITS},? el ${DATE} a las ${TIME}`,
      'i',
    ),
    read: (m) => ({
      amount: m[1], date: m[4], time: m[5],
      counterparty: clean(m[2]),
      description: `Retiro ${clean(m[2]).replace(/_/g, ' ')}`,
      accountDigits: null, cardDigits: m[3], accountType: null,
    }),
  },
  {
    kind: 'transfer_out',
    pattern: new RegExp(
      String.raw`^Transferiste ${MONEY} desde tu cuenta ${DIGITS} a la cuenta \*(\d+),? el ${DATE} a las ${TIME}`,
      'i',
    ),
    read: (m) => ({
      amount: m[1], date: m[4], time: m[5],
      counterparty: `*${m[3]}`, description: `Transferencia a *${m[3]}`,
      accountDigits: m[2], cardDigits: null, accountType: null,
    }),
  },
  {
    kind: 'key_transfer_out',
    pattern: new RegExp(
      String.raw`transferiste ${MONEY} a la llave (\S+) desde tu cuenta ${DIGITS} a (.+?) el ${DATE} a las ${TIME}`,
      'i',
    ),
    read: (m) => ({
      amount: m[1], date: m[5], time: m[6],
      counterparty: clean(m[4]), description: `Transferencia a ${clean(m[4])}`,
      accountDigits: m[3], cardDigits: null, accountType: null,
    }),
  },
  {
    kind: 'qr_payment',
    pattern: new RegExp(
      String.raw`pagaste ${MONEY} por c[oó]digo QR desde tu cuenta ${DIGITS} a la llave (\S+) el ${DATE} a las ${TIME}`,
      'i',
    ),
    read: (m) => ({
      amount: m[1], date: m[4], time: m[5],
      counterparty: m[3], description: `Pago QR ${m[3]}`,
      accountDigits: m[2], cardDigits: null, accountType: null,
    }),
  },
  {
    // Plantilla «Notificación Transaccional»: «Transferiste $33400.00 por
    // Boton Bancolombia a Wompi SAS desde producto *1234. 22/11/2026 10:09:13».
    kind: 'button_payment',
    pattern: new RegExp(
      String.raw`^Transferiste ${MONEY} por Bot[oó]n Bancolombia a (.+?) desde producto ${DIGITS}\.? ${DATE} ${TIME_SECONDS}`,
      'i',
    ),
    read: (m) => ({
      amount: m[1], date: m[4], time: m[5],
      counterparty: clean(m[2]), description: `Pago a ${clean(m[2])}`,
      accountDigits: m[3], cardDigits: null, accountType: null,
    }),
  },
  {
    kind: 'key_transfer_in',
    pattern: new RegExp(
      String.raw`recibiste una transferencia de (.+?) por ${MONEY} en tu cuenta ${DIGITS} conectada a la llave (\S+) el ${DATE} a las ${TIME}`,
      'i',
    ),
    read: (m) => ({
      amount: m[2], date: m[5], time: m[6],
      counterparty: clean(m[1]), description: `Transferencia de ${clean(m[1])}`,
      accountDigits: m[3], cardDigits: null, accountType: null,
    }),
  },
  {
    kind: 'transfer_in',
    pattern: new RegExp(
      String.raw`^Recibiste una transferencia por ${MONEY} de (.+?) en tu cuenta ${DIGITS},? el ${DATE} a las ${TIME}`,
      'i',
    ),
    read: (m) => ({
      amount: m[1], date: m[4], time: m[5],
      counterparty: clean(m[2]), description: `Transferencia de ${clean(m[2])}`,
      accountDigits: m[3], cardDigits: null, accountType: null,
    }),
  },
  {
    // En esta plantilla el banco invierte el orden: «el 15:32 a las 23/10/2026».
    kind: 'payment_in',
    pattern: new RegExp(
      String.raw`^Recibiste un pago por ${MONEY} de (.+?) a tu cuenta (AHORROS|CORRIENTE),? el (?:${TIME} a las ${DATE}|${DATE} a las ${TIME})`,
      'i',
    ),
    read: (m) => ({
      amount: m[1], date: m[5] ?? m[6], time: m[4] ?? m[7],
      counterparty: clean(m[2]), description: `Pago de ${clean(m[2])}`,
      accountDigits: null, cardDigits: null,
      accountType: m[3].toUpperCase() === 'AHORROS' ? 'savings' : 'checking',
    }),
  },
  {
    // «Recibiste un pago PROVEEDOR de FONDO DE CESANT por $3400000.00 en tu
    // cuenta de Ahorros el 24/08/2026 a las 11:54».
    kind: 'payment_in',
    pattern: new RegExp(
      String.raw`^Recibiste un pago (?:\S+ )?de (.+?) por ${MONEY} en tu cuenta de (Ahorros|Corriente),? el ${DATE} a las ${TIME}`,
      'i',
    ),
    read: (m) => ({
      amount: m[2], date: m[4], time: m[5],
      counterparty: clean(m[1]), description: `Pago de ${clean(m[1])}`,
      accountDigits: null, cardDigits: null,
      accountType: m[3].toLowerCase() === 'ahorros' ? 'savings' : 'checking',
    }),
  },
];

/** `12/11/2026` o `12/11/26` y `19:38` → hora de Colombia (UTC−5, sin verano). */
export function bogotaTimestamp(date: string, time: string): string | null {
  const d = /^(\d{1,2})\/(\d{1,2})\/(\d{2,4})$/.exec(date);
  const t = /^(\d{1,2}):(\d{2})$/.exec(time);
  if (!d || !t) return null;
  const day = Number(d[1]);
  const month = Number(d[2]);
  const year = d[3].length === 2 ? 2000 + Number(d[3]) : Number(d[3]);
  const hour = Number(t[1]);
  const minute = Number(t[2]);
  const check = new Date(Date.UTC(year, month - 1, day, hour, minute));
  if (
    check.getUTCFullYear() !== year || check.getUTCMonth() !== month - 1 ||
    check.getUTCDate() !== day || hour > 23 || minute > 59 || year < 2000
  ) {
    return null;
  }
  const pad = (n: number) => String(n).padStart(2, '0');
  return `${year}-${pad(month)}-${pad(day)}T${pad(hour)}:${pad(minute)}:00-05:00`;
}

/** Lee la frase de una alerta; null si no es un formato conocido. */
export function parseBancolombiaSentence(
  sentence: string,
): ParsedMovement | null {
  const text = sentence.replace(/\s+/g, ' ').trim();
  for (const rule of RULES) {
    const match = rule.pattern.exec(text);
    if (!match) continue;
    const { amount, date, time, ...rest } = rule.read(match);
    const amountCents = parseAmountCents(amount);
    const occurredAt = bogotaTimestamp(date, time);
    if (amountCents === null || occurredAt === null) return null;
    return {
      bank: 'bancolombia',
      kind: rule.kind,
      direction: OUT.includes(rule.kind) ? 'out' : 'in',
      amountCents,
      occurredAt,
      ...rest,
      counterparty: rest.counterparty.slice(0, 120),
      description: rest.description.slice(0, 120),
    };
  }
  return null;
}

/** Remitente válido + frase + lectura. */
export function parseBancolombiaEmail(email: BankEmail): {
  sentence: string | null;
  movement: ParsedMovement | null;
} {
  if (!isBancolombiaSender(email.from)) return { sentence: null, movement: null };
  const sentence = alertSentence(email.body);
  return {
    sentence,
    movement: sentence ? parseBancolombiaSentence(sentence) : null,
  };
}
