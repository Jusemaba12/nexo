# ADR-012: Tarjetas de crédito como cuentas con saldo negativo y transferencias en dos partes

- **Estado:** aceptada
- **Fecha:** 6 de noviembre de 2026

## Contexto

El hogar junta los sueldos en una cuenta principal, usa otras cuentas de ahorro y billeteras, y tiene tarjetas de crédito de dos bancos. Una compra con tarjeta es un gasto, pero pagar la tarjeta no lo es: si el pago contara como gasto, el mes sumaría dos veces lo mismo.

## Decisión

- Una tarjeta es una cuenta más (`kind = credit_card`) cuyo **saldo es negativo cuando se debe**: una deuda de $1.500.000 se guarda como −$1.500.000. Una compra con la tarjeta es un gasto de esa cuenta y la deuda sube. El cupo es opcional (`financial_accounts.credit_limit_cents`) y solo vale en tarjetas.
- Una **transferencia** entre cuentas del hogar son dos movimientos de tipo `transfer` (uno que sale y otro que entra) con el mismo `transfer_id`, creados juntos por `create_transfer`. Pagar la tarjeta es una transferencia de la cuenta que paga a la tarjeta. Las transferencias no son ingreso ni gasto, no llevan categoría y anular una parte anula las dos (`reverse_transaction`).
- `financial_snapshot` da el **neto** (`total_cents`, suma de todos los saldos), lo **disponible** (`available_cents`, cuentas que no son tarjetas) y la **deuda de tarjetas** (`credit_debt_cents`), además del cupo de cada cuenta.
- La prueba de referencia es `supabase/tests/cards_transfers_test.sql` (migración `20261107000000_cards_transfers`).

## Consecuencias

- Inicio muestra el neto con lo disponible y la deuda cuando hay tarjetas; en la pantalla se pide «Deuda actual» en positivo y la app la guarda en negativo.
- Cuando lleguen los correos del banco (fase 3), un pago de tarjeta detectado en las dos cuentas deberá emparejarse como transferencia en vez de registrarse como gasto e ingreso.
- El presupuesto y las proyecciones (fases siguientes) deben usar lo disponible y tener en cuenta la deuda, no solo el neto.
