// Dinero prestado por recuperar (ADR-019). Nunca se suma al dinero
// disponible ni al saldo proyectado: se separa según qué tan probable es
// que vuelva, para que la app y la IA lo expliquen sin darlo por hecho.

import type { LoanReceivable, ProjectionInputs } from './projection.ts';

/** probable: con fecha de devolución que no ha pasado; overdue: la fecha
 * ya pasó; no_date: sin fecha. Las dos últimas no están confirmadas. */
export type ReceivableStatus = 'probable' | 'overdue' | 'no_date';

export interface ReceivableLine extends LoanReceivable {
  readonly status: ReceivableStatus;
}

export interface Receivables {
  /** Todo lo que falta por recuperar. */
  readonly pendingCents: number;
  /** Con fecha de devolución futura. */
  readonly probableCents: number;
  /** Vencido o sin fecha: no se cuenta con él. */
  readonly unconfirmedCents: number;
  readonly overdueCents: number;
  readonly lines: readonly ReceivableLine[];
}

export function receivableStatus(loan: LoanReceivable, today: string): ReceivableStatus {
  if (loan.dueOn === null) return 'no_date';
  return loan.dueOn < today ? 'overdue' : 'probable';
}

export function receivables(inputs: ProjectionInputs): Receivables {
  const lines: ReceivableLine[] = (inputs.loans ?? [])
    .filter((l) => l.pendingCents > 0)
    .map((l) => ({ ...l, status: receivableStatus(l, inputs.today) }));
  const sum = (filter: (l: ReceivableLine) => boolean) =>
    lines.filter(filter).reduce((total, l) => total + l.pendingCents, 0);
  return {
    pendingCents: sum(() => true),
    probableCents: sum((l) => l.status === 'probable'),
    unconfirmedCents: sum((l) => l.status !== 'probable'),
    overdueCents: sum((l) => l.status === 'overdue'),
    lines,
  };
}
