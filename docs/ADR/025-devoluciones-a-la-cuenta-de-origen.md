# ADR-025: Devoluciones de préstamos a la cuenta de origen

- Estado: aceptado
- Fecha: 9 dic 2026
- Relacionado: ADR-019 (préstamos), ADR-024 (cuenta de origen del préstamo).

## Contexto

Un abono se registraba como `loan_repayment`: subía el saldo de la cuenta y no contaba como ingreso ni gasto. Eso funcionaba, pero había dos fallos:

1. **Ingresos del banco que pagan varios préstamos.** Cuando la devolución llegaba por transferencia, entraba como un ingreso normal (alerta del banco). «Es un abono de un préstamo» solo ofrecía los préstamos cuyo pendiente alcanzaba para el ingreso completo, y no se podía repartir. Si una transferencia pagaba varios préstamos, el hogar no podía convertirla y registraba los abonos a mano. El ingreso seguía contando como ingreso del mes, y el dinero entraba dos veces a la cuenta.
2. **El abono podía entrar a otra cuenta.** La cuenta de origen era solo la sugerencia.

## Decisión

1. **El dinero vuelve a la cuenta de origen.**
   - `record_loan_repayment` rechaza un abono a mano a otra cuenta (`not_source_account`).
   - La app muestra «Vuelve a» con la cuenta de origen, sin selector.
   - Las apps anteriores que pasan un ingreso con `p_transaction_id` siguen funcionando igual.
2. **Un ingreso se reparte entre uno o varios préstamos** (`record_loan_repayments_from_income`):
   - la suma tiene que ser el ingreso (`amount_mismatch`) y ninguna parte pasa de lo pendiente de su préstamo;
   - el ingreso queda anulado (no se borra) y deja de contar;
   - cada parte es un abono en la cuenta de origen de su préstamo, con la fecha, la hora y la descripción del ingreso;
   - el evento guarda `from_transaction_id`, y `audit_logs` registra `income_to_loan_repayments`;
   - con la misma clave no se repite; si algo falla, no queda nada a medias.
3. **App:** «Es la devolución de un préstamo», en el detalle de un ingreso, abre «Devolución de préstamos». Ahí se eligen los préstamos: cada uno toma lo que falta del ingreso hasta su pendiente, y el valor se puede ajustar. Se guarda cuando está repartido todo.

## Consecuencias

- Las devoluciones nunca suben los ingresos del mes ni el disponible por ingreso. Solo suben el saldo de la cuenta de origen. Si esa cuenta es del presupuesto mensual, el disponible sube por el saldo, que es dinero que vuelve.
- Si el ingreso llegó a otra cuenta (por ejemplo, la cuenta principal del banco y no el bolsillo), esa cuenta pierde el ingreso y la de origen recibe el abono.
- Para corregir un caso registrado dos veces (abonos a mano más el ingreso del banco), se anulan los abonos a mano y se reparte el ingreso. Todo queda en el historial.
