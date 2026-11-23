// Extracto leído (especificación §12.2). Lo produce un lector por banco y se
// muestra como vista previa; solo se guarda cuando el hogar lo confirma.

/** Una fila del PDF: sus textos de izquierda a derecha. */
export type StatementLine = readonly string[];

export interface StatementMovement {
  /** Clave estable dentro del extracto, para no importar dos veces. */
  readonly key: string;
  /** `2026-10-20`. */
  readonly date: string;
  readonly description: string;
  /** Centavos, siempre positivo. */
  readonly amountCents: number;
  readonly direction: 'in' | 'out';
  readonly kind:
    | 'transfer_in'
    | 'transfer_out'
    | 'tax'
    | 'fee'
    | 'yield'
    | 'other';
}

export interface StatementSummary {
  readonly openingCents: number;
  readonly inflowCents: number;
  readonly outflowCents: number;
  readonly taxCents: number;
  readonly feesCents: number;
  readonly yieldsCents: number;
  readonly closingCents: number;
}

export interface ParsedStatement {
  readonly bank: 'nu';
  readonly periodStart: string;
  readonly periodEnd: string;
  readonly summary: StatementSummary;
  readonly movements: readonly StatementMovement[];
  /** Filas de movimientos que no se entendieron (no se importan). */
  readonly unknown: readonly string[];
  /** El resumen cuadra y los movimientos suman lo que dice el resumen. */
  readonly balanced: boolean;
}
