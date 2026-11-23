// Extracto mensual de la cuenta de Nu (docs/extractos-nu.md). Solo se leen
// el período, el resumen y los movimientos; los datos personales del
// encabezado (nombre, cédula, dirección, número de cuenta) se ignoran.

import type {
  ParsedStatement,
  StatementLine,
  StatementMovement,
  StatementSummary,
} from './statement.ts';

const MONTHS: Record<string, number> = {
  ene: 1, feb: 2, mar: 3, abr: 4, may: 5, jun: 6,
  jul: 7, ago: 8, sep: 9, oct: 10, nov: 11, dic: 12,
};

const MONEY = /^([+-])?\s?\$\s?(\d{1,3}(?:\.\d{3})*|\d+),(\d{2})$/;
const SHORT_DATE = /^(\d{1,2}) (ene|feb|mar|abr|may|jun|jul|ago|sep|oct|nov|dic)\.?$/i;

/** `+$128.000,00`, `-$508,00`, `$0,00` → centavos con signo. */
export function nuMoney(text: string): number | null {
  const m = MONEY.exec(text.trim());
  if (!m) return null;
  const cents = Number(m[2].replace(/\./g, '')) * 100 + Number(m[3]);
  return m[1] === '-' ? -cents : cents;
}

export function isNuStatement(lines: readonly StatementLine[]): boolean {
  return lines.some((l) =>
    l.some((t) => /Nu Colombia Compañía de Financiamiento|Nu Financiera/.test(t))
  );
}

const pad = (n: number) => String(n).padStart(2, '0');

/** `01 - 31 OCT 2026` → inicio y fin. */
function period(lines: readonly StatementLine[]): { start: string; end: string } | null {
  for (const line of lines) {
    for (const text of line) {
      const m = /^(\d{1,2})\s*-\s*(\d{1,2})\s+([A-Za-z]{3})\.?\s+(\d{4})$/.exec(text.trim());
      const month = m ? MONTHS[m[3].toLowerCase()] : undefined;
      if (m && month) {
        return {
          start: `${m[4]}-${pad(month)}-${pad(Number(m[1]))}`,
          end: `${m[4]}-${pad(month)}-${pad(Number(m[2]))}`,
        };
      }
    }
  }
  return null;
}

/** Valor que acompaña a una etiqueta del resumen: en su fila o, si no lo
 * trae, en la siguiente fila cuando esta solo tiene un valor. */
function summaryValue(lines: readonly StatementLine[], label: string): number | null {
  for (let i = 0; i < lines.length; i++) {
    const at = lines[i].findIndex((t) => t.trim() === label);
    if (at < 0) continue;
    for (const text of lines[i].slice(at + 1)) {
      const value = nuMoney(text);
      if (value !== null) return value;
    }
    const next = lines[i + 1];
    if (next && next.length === 1 && nuMoney(next[0]) !== null) return nuMoney(next[0]);
    if (next) {
      const values = next.map(nuMoney).filter((v): v is number => v !== null);
      if (values.length === 1 && next.length <= 2) return values[0];
    }
  }
  return null;
}

// Filas del bloque de movimientos que no son movimientos.
const IGNORED = [
  /^Impuesto del 4x1000$/,
  /^Rendimiento total de tu cuenta$/,
  /^Costos por retiro$/,
  /^Los rendimientos se pagan a diario$/,
];

function normalize(text: string): string {
  return text.toLowerCase().normalize('NFD').replace(/[̀-ͯ]/g, '')
    .replace(/[^a-z0-9 ]/g, ' ').replace(/\s+/g, ' ').trim();
}

export function parseNuStatement(lines: readonly StatementLine[]): ParsedStatement | null {
  if (!isNuStatement(lines)) return null;
  const range = period(lines);
  if (!range) return null;
  const year = Number(range.end.slice(0, 4));

  // Las etiquetas del resumen se repiten en la lista de movimientos: el
  // resumen se lee antes del título «Movimientos».
  const start = lines.findIndex((l) => l.length === 1 && l[0].trim() === 'Movimientos');
  const head = start < 0 ? lines : lines.slice(0, start);
  const read = (label: string) => summaryValue(head, label);
  const opening = read('Tu dinero al inicio del mes');
  const inflow = read('Lo que entró a tu cuenta');
  const outflow = read('Lo que salió de tu cuenta');
  const tax = read('Impuesto del 4x1000') ?? 0;
  const fees = read('Costos por retiro') ?? 0;
  const yields = read('Rendimiento total de tu cuenta') ?? 0;
  const closing = read('Tu dinero a final del mes');
  if (opening === null || inflow === null || outflow === null || closing === null || start < 0) {
    return null;
  }
  const summary: StatementSummary = {
    openingCents: opening,
    inflowCents: Math.abs(inflow),
    outflowCents: Math.abs(outflow),
    taxCents: Math.abs(tax),
    feesCents: Math.abs(fees),
    yieldsCents: Math.abs(yields),
    closingCents: closing,
  };

  const movements: StatementMovement[] = [];
  const unknown: string[] = [];
  const seen = new Map<string, number>();
  for (const line of lines.slice(start + 1)) {
    const cells = line.map((t) => t.trim()).filter((t) => t.length > 0);
    if (cells.length === 0) continue;
    if (cells.some((t) => /^¿Tienes preguntas/.test(t))) break;
    const date = SHORT_DATE.exec(cells[0]);
    const amount = cells.length >= 3 ? nuMoney(cells[cells.length - 1]) : null;
    if (date && amount !== null && amount !== 0) {
      const description = cells.slice(1, -1).join(' ');
      const iso = `${year}-${pad(MONTHS[date[2].toLowerCase()])}-${pad(Number(date[1]))}`;
      const direction = amount > 0 ? 'in' : 'out';
      const base = `${iso}|${direction}|${Math.abs(amount)}|${normalize(description)}`;
      const ordinal = (seen.get(base) ?? 0) + 1;
      seen.set(base, ordinal);
      movements.push({
        key: `${base}|${ordinal}`,
        date: iso,
        description: description.slice(0, 200),
        amountCents: Math.abs(amount),
        direction,
        kind: /^Recibiste de /i.test(description)
          ? 'transfer_in'
          : /^Enviaste a /i.test(description)
          ? 'transfer_out'
          : 'other',
      });
      continue;
    }
    const text = cells.join(' ');
    const onlyMoney = cells.length === 1 && nuMoney(cells[0]) !== null;
    const ignoredLabel = IGNORED.some((r) => r.test(cells[0]));
    if (!onlyMoney && !ignoredLabel) unknown.push(text.slice(0, 200));
  }

  // El 4x1000, los costos y los rendimientos son del mes: van con la fecha de
  // cierre y su valor sale del resumen.
  const monthly: Array<[StatementMovement['kind'], number, 'in' | 'out', string]> = [
    ['tax', summary.taxCents, 'out', 'Impuesto del 4x1000'],
    ['fee', summary.feesCents, 'out', 'Costos por retiro'],
    ['yield', summary.yieldsCents, 'in', 'Rendimientos'],
  ];
  for (const [kind, cents, direction, description] of monthly) {
    if (cents > 0) {
      movements.push({
        key: `${kind}|${range.end}`,
        date: range.end,
        description,
        amountCents: cents,
        direction,
        kind,
      });
    }
  }

  const sum = (kinds: StatementMovement['kind'][], direction: 'in' | 'out') =>
    movements.filter((m) => m.direction === direction && kinds.includes(m.kind))
      .reduce((total, m) => total + m.amountCents, 0);
  const everyDated: StatementMovement['kind'][] = ['transfer_in', 'transfer_out', 'other'];
  const balanced =
    summary.openingCents + summary.inflowCents - summary.outflowCents -
          summary.taxCents - summary.feesCents + summary.yieldsCents ===
      summary.closingCents &&
    sum(everyDated, 'in') === summary.inflowCents &&
    sum(everyDated, 'out') === summary.outflowCents &&
    movements.every((m) => m.date >= range.start && m.date <= range.end);

  return {
    bank: 'nu',
    periodStart: range.start,
    periodEnd: range.end,
    summary,
    movements,
    unknown,
    balanced,
  };
}
