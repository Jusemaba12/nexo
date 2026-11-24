// Fechas como texto `AAAA-MM-DD` en hora de Colombia (sin horas), para que
// los cálculos no dependan de la zona horaria del servidor.

export type Frequency = 'once' | 'weekly' | 'biweekly' | 'monthly' | 'quarterly' | 'yearly';

function parts(day: string): [number, number, number] {
  const [y, m, d] = day.split('-').map(Number);
  return [y, m, d];
}

const pad = (n: number) => String(n).padStart(2, '0');

export function format(y: number, m: number, d: number): string {
  const date = new Date(Date.UTC(y, m - 1, d));
  return `${date.getUTCFullYear()}-${pad(date.getUTCMonth() + 1)}-${pad(date.getUTCDate())}`;
}

export function addDays(day: string, days: number): string {
  const [y, m, d] = parts(day);
  return format(y, m, d + days);
}

/** Suma meses sin pasar al mes siguiente: 31 ene + 1 mes = 28 feb. */
export function addMonths(day: string, months: number): string {
  const [y, m, d] = parts(day);
  const last = new Date(Date.UTC(y, m - 1 + months + 1, 0)).getUTCDate();
  return format(y, m + months, Math.min(d, last));
}

export function daysBetween(from: string, to: string): number {
  const [y1, m1, d1] = parts(from);
  const [y2, m2, d2] = parts(to);
  return Math.round((Date.UTC(y2, m2 - 1, d2) - Date.UTC(y1, m1 - 1, d1)) / 86400000);
}

export function monthOf(day: string): string {
  return day.slice(0, 7);
}

/** Vencimiento número n desde [anchor]. Igual que `obligation_due` en SQL. */
export function dueDate(anchor: string, frequency: Frequency, n: number): string {
  switch (frequency) {
    case 'once':
      return anchor;
    case 'weekly':
      return addDays(anchor, 7 * n);
    case 'biweekly':
      return addDays(anchor, 14 * n);
    case 'monthly':
      return addMonths(anchor, n);
    case 'quarterly':
      return addMonths(anchor, 3 * n);
    case 'yearly':
      return addMonths(anchor, 12 * n);
  }
}
