# ADR-019: Préstamos como dinero por cobrar

- **Estado:** aceptada
- **Fecha:** 24 de noviembre de 2026

## Contexto

El hogar presta dinero a otras personas y luego lo recupera, a veces en abonos y a veces en otra cuenta. Si el desembolso se registra como un gasto y el abono como un ingreso, los gastos e ingresos del mes, los presupuestos y la proyección quedan inflados. Además, las alertas de Bancolombia ya crean esos movimientos como gasto o ingreso.

## Decisión

- **Dos tipos de movimiento nuevos:** `loan_disbursement` (sale) y `loan_repayment` (entra). Mueven el saldo de su cuenta, pero no son gasto ni ingreso: los totales del mes, las categorías, los presupuestos, el gasto variable de la proyección y el reparto solo cuentan `income`, `expense` y `refund`. Van en una migración aparte (`20261117000000_loan_types`) porque Postgres no deja usar un valor nuevo de un enum en la misma transacción.
- **`loans` y `loan_events`** (`20261117100000_loans`). El valor prestado no cambia. Lo recuperado es la suma de los abonos vigentes y lo pendiente es lo que falta. El estado guardado (`active`, `repaid`, `cancelled`) lo cambian las funciones. El estado que se muestra sale de reglas: vencido si pasó la fecha de devolución y falta dinero; parcialmente recuperado si hay abonos.
- **Escrituras solo por funciones** (`create_loan`, `record_loan_repayment`, `reverse_loan_repayment`, `update_loan`, `cancel_loan`):
  - Validan, son idempotentes con su clave y dejan cada paso en el historial.
  - Un abono no puede pasar de lo pendiente.
  - El dinero vuelve a la cuenta que elijan, que no tiene que ser la de origen.
- **Nada se borra:**
  - Un abono equivocado se anula: su movimiento queda anulado y el evento, marcado.
  - Un préstamo equivocado sin abonos se cancela, y su desembolso se anula.
  - El valor no se edita. La cuenta de origen sí, desde el 3 dic 2026 (ADR-024).
  - `reverse_transaction` rechaza los movimientos de un préstamo (`loan_movement`).
- **Movimientos que ya existen:** con `p_transaction_id`, un gasto que llegó por correo pasa a ser el desembolso, o un ingreso pasa a ser el abono. El original queda anulado y se conservan su fecha y su descripción. Así no se cuenta dos veces.
- **Proyección e IA:**
  - Lo pendiente no se suma al saldo proyectado ni al dinero disponible.
  - `projection_inputs` lo envía, y el núcleo (`receivables.ts`) lo separa en «probable» (con fecha de devolución futura) y «sin confirmar» (vencido o sin fecha).
  - La función `finance` tiene la acción `loans`, la herramienta de solo lectura que usará la IA: cuánto falta, de quién, cuándo y cómo quedaría la liquidez si vuelve lo probable.
  - No hay intereses automáticos (MVP).

## Consecuencias

- Prestar baja el saldo de la cuenta de origen y el dinero disponible, pero no los gastos del mes.
- Un abono sube el saldo de la cuenta de destino, pero no los ingresos del mes.
- No hay flujo de «pendiente de desembolso»: el préstamo se registra cuando el dinero ya salió.
- Si algún día hay intereses, irán como un ingreso aparte, no dentro del abono.
