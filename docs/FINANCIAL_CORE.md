# Núcleo financiero

Cómo calcula NEXO cada cifra. Todo vive en funciones SQL (ADR-011) y cada regla tiene su prueba en `supabase/tests/`. Cuando la app necesita una regla en local (modo sin servidor, pruebas), la copia en Dart con los mismos casos de prueba.

## Saldo conciliado (por cuenta)

Último saldo confirmado (`balance_snapshots`: escrito por el hogar, el saldo de cierre de un extracto…) más los movimientos `posted` posteriores.

- Un movimiento con hora exacta (`occurred_at`: alertas del banco, extractos) cuenta si ocurrió después del saldo confirmado.
- Sin hora exacta, cuenta si su fecha es posterior al día del saldo, o es del mismo día y se registró después.
- Los movimientos de un extracto llevan mediodía como hora: así quedan antes de su saldo de cierre (fin del último día), que ya los incluye.
- Las tarjetas de crédito tienen saldo negativo cuando se debe (ADR-012).

Prueba: `transactions_test.sql`, `bank_emails_test.sql`, `statement_import_test.sql`.

## Totales del hogar

- **Neto:** suma de todos los saldos (lo disponible menos lo que se debe en tarjetas).
- **En cuentas:** suma de los saldos de las cuentas que no son tarjeta.
- **Deuda de tarjetas:** suma de lo que se debe en tarjetas (positivo).

## Mes en curso

- **Ingresos:** movimientos `income` del mes.
- **Gastos:** `expense` menos `refund` del mes.
- **Gasto por categoría:** igual, con la categoría del hogar si la puso (`category_spend`).
- Las transferencias entre cuentas propias no son ingreso ni gasto. «Fue entre nuestras cuentas» convierte un ingreso o gasto en transferencia sin editar el original (lo anula).

## Presupuestos

Límite vigente de un mes = última versión con `valid_from` anterior o igual a ese mes (ADR-015). Gastado = gasto del mes en esa categoría.

## Pagos fijos y vencimientos

El vencimiento n se calcula desde la primera fecha (`obligation_due`): un pago del 31 vence el 28 en febrero y el 31 en marzo. Pagar cierra el vencimiento actual; solo con un movimiento o con la confirmación del hogar.

## Metas

Ahorrado = suma de aportes menos retiros (virtuales, ADR-016). Aporte mensual necesario = lo que falta ÷ meses hasta la fecha (contando el mes empezado, al menos 1), redondeado hacia arriba.

## Dinero disponible

```
disponible = en cuentas − comprometido − reservado
```

- **Horizonte:** hasta el día anterior al próximo ingreso esperado; si no hay ninguno o ya pasó, 30 días.
- **Comprometido:** cada vencimiento de pago fijo hasta el horizonte (también los vencidos sin pagar y cada repetición de los semanales o quincenales), más su **4x1000** (0,4 %, redondeado al centavo). El 4x1000 no aplica si el pago sale de una tarjeta o de una cuenta marcada como exenta; sin cuenta conocida se asume que aplica.
- **Reservado:** lo ahorrado en metas más los montos libres reservados en un reparto y no usados.
- La deuda de las tarjetas no se resta aparte: entra por su pago fijo («Cuota de la tarjeta»). Restarla también la contaría dos veces.

Prueba: `available_money_test.sql` y la misma tabla de casos en `test/features/planning/planning_test.dart`.

## Reparto de un ingreso

Ver ADR-017: pagos fijos (hasta el próximo ingreso), lo que queda de los presupuestos, metas (aporte mensual o 10 % para emergencias sin fecha), 5 % libre por miembro y el resto flexible. La suma ≤ ingreso; lo reservado (metas y montos libres) ≤ disponible al aprobar. Prueba: `distributions_test.sql`.

## Proyección (ADR-018)

Se proyecta día a día un año desde hoy (hoy incluido):

```
saldo(día) = saldo(día anterior) + ingresos esperados del día − pagos fijos del día (con 4x1000) − gasto variable diario
```

- **Saldo de partida:** el de las cuentas que no son tarjeta.
- **Programado:** cada vencimiento de pago fijo. Un vencimiento pasado sin pagar cuenta hoy.
- **Esperado:** cada fecha de un ingreso esperado desde hoy. Uno que ya pasó sin llegar no se cuenta.
- **Estimado (gasto variable diario):** gastos menos devoluciones de los últimos 90 días que no pagaron una obligación, entre los días de historia. Con menos de 30 días de historia se usa la suma de los presupuestos ÷ 30; sin presupuestos, lo gastado en esos días repartido en 30 (como gasto del mes); sin nada, cero.
- **Riesgo de liquidez** en cada horizonte (7, 15, 30, 90 y 365 días), según el punto más bajo: *no alcanza* si queda negativo, *justo* si queda por debajo de lo reservado, *bien* si no.
- **Capacidad de ahorro:** promedio de (ingresos − pagos fijos − variable) de los meses completos de la proyección.

## Simulador de compras

- Desde una cuenta: el valor más su 4x1000 el día de la compra. Con tarjeta: cuotas fijas (sistema francés, cuota = valor × i ÷ (1 − (1 + i)^−n), redondeada hacia arriba) desde el mes siguiente. Los gastos asociados salen el día de la compra.
- **Comprar en la fecha:** la proyección de un año con la compra; cuánto de lo reservado tocaría en su punto más bajo.
- **Más adelante:** la primera fecha (desde la elegida, dentro del año) en que la compra no toca lo reservado.
- **Ajustando gastos:** lo que falta se reparte entre los meses hasta el punto más bajo y se recorta de las categorías flexibles (restaurantes, entretenimiento, compras, suscripciones, otros gastos) en proporción a lo gastado en 30 días, sin pasar de la mitad de cada una; si no alcanza, lo dice.

Pruebas: `supabase/functions/_shared/finance/finance_test.ts`, `supabase/functions/finance/handler_test.ts` y `supabase/tests/projection_inputs_test.sql`.

## Préstamos (ADR-019)

- **Prestar:** crea un `loan_disbursement` que baja el saldo de la cuenta de origen. No es gasto: no cuenta en los gastos del mes, las categorías, los presupuestos ni el gasto variable.
- **Abonar:** crea un `loan_repayment` en la cuenta que elijan. No es ingreso ni prepara un reparto.
- **Pendiente** = valor prestado − abonos vigentes. Un abono no puede pasarlo (`over_pending`). En cero, el préstamo queda recuperado.
- **Estado que se muestra:** cancelado, recuperado, vencido (fecha de devolución pasada y falta dinero), parcialmente recuperado (hay abonos) o activo.
- **En la proyección:** lo pendiente no entra en el saldo ni en el dinero disponible. Se informa aparte: probable (con fecha futura) y sin confirmar (vencido o sin fecha).

Pruebas: `supabase/tests/loans_test.sql`, `supabase/functions/finance/handler_test.ts` y `test/features/loans/loans_test.dart`.
