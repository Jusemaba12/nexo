// Movimiento leído de una alerta del banco. Lo produce un lector por banco
// (especificación §12.1) y lo guarda la función SQL `ingest_bank_email`.
// Nunca escribe nada: solo interpreta el texto.

export type MovementKind =
  | 'purchase' // compra con tarjeta débito
  | 'withdrawal' // retiro en cajero
  | 'transfer_out' // transferencia a una cuenta o un celular
  | 'key_transfer_out' // transferencia por llave Bre-B
  | 'qr_payment' // pago con código QR
  | 'button_payment' // pago con Botón Bancolombia (p. ej. a Wompi)
  | 'transfer_in' // transferencia recibida
  | 'key_transfer_in' // transferencia recibida por llave Bre-B
  | 'payment_in'; // pago recibido (nómina, proveedores)

export interface ParsedMovement {
  readonly bank: 'bancolombia';
  readonly kind: MovementKind;
  readonly direction: 'in' | 'out';
  /** Centavos de peso, siempre positivo. */
  readonly amountCents: number;
  /** Hora de Colombia con su desfase, p. ej. `2026-11-12T19:38:00-05:00`. */
  readonly occurredAt: string;
  /** Últimos 4 dígitos de la cuenta, si la alerta los trae. */
  readonly accountDigits: string | null;
  /** Últimos 4 dígitos de la tarjeta débito, si la alerta los trae. */
  readonly cardDigits: string | null;
  /** Tipo de cuenta cuando no hay dígitos («AHORROS»). */
  readonly accountType: 'savings' | 'checking' | null;
  /** Comercio, persona o llave al otro lado. */
  readonly counterparty: string;
  /** Texto corto para la lista de movimientos. */
  readonly description: string;
}

export interface BankEmail {
  readonly from: string;
  readonly subject: string;
  readonly body: string;
}
