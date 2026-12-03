# ADR-022: Cuenta de origen y presupuesto mensual

- Estado: aceptado
- Fecha: 2 dic 2026
- Relacionado: ADR-003 (movimientos inmutables), ADR-015 (presupuestos), ADR-016 (metas), ADR-017 (reparto), ADR-018 (proyección).

## Contexto

Cada movimiento ya tenía su cuenta (`transactions.account_id`), y el saldo de cada cuenta salía solo de sus movimientos. Pero la categoría «Presupuesto mensual» de una cuenta solo servía para ordenarlas. Los presupuestos, el disponible («Pueden gastar») y la proyección sumaban todas las cuentas. Una compra pagada con Ahorros se comía el presupuesto del mes y bajaba «Pueden gastar». Además, un movimiento no se podía corregir: solo anular.

## Decisión

1. **El presupuesto mensual es el conjunto de cuentas de esa categoría.**
   - Si el hogar tiene alguna (`budget_scoped`), solo esas cuentan para `category_spend` (presupuestos y ritmo de gasto), `available_money` y `projection_inputs` (saldo de partida, pagos fijos y gasto variable). Varias se suman.
   - Si no tiene ninguna, todo sigue como antes.
2. **La clasificación se lee al consultar** (`in_budget`). No se guarda en el movimiento. Reclasificar una cuenta, o cambiar la cuenta de un movimiento, recalcula todo, también hacia atrás, sin duplicar nada.
3. **Pagos fijos:** solo restan los que salen de una cuenta del presupuesto o no tienen cuenta elegida.
4. **Metas:** lo ahorrado en metas es una reserva virtual. Se cubre primero con el saldo positivo de las cuentas que no son del presupuesto, y del presupuesto solo se resta lo que esas cuentas no cubren. Sin separación, todo se resta, como antes.
5. **Editar un movimiento** (`edit_transaction`): ingresos y gastos vigentes, corregidos en su sitio, con el antes y el después en `audit_logs`.
   - Registrado a mano: valor, cuenta, fecha y descripción.
   - Llegado del banco: solo la cuenta. El valor y la fecha se rechazan (`imported_locked`); la descripción del banco se conserva. Así sigue cuadrando con los extractos y se respeta ADR-003.
   - Si está atado a un pago fijo, un ingreso esperado o un reparto, el valor no cambia (`linked_movement`), porque esos registros guardan el suyo.
   - Transferencias y préstamos no se editan.
6. **Lo del hogar no cambia:** «Entró», «Salió», gasto por categoría y la nueva vista por cuenta suman todas las cuentas, una vez cada movimiento. Transferencias y préstamos siguen fuera de gastos e ingresos.

## Consecuencias

- **Gastos ya registrados:** los que se hicieron desde Ahorros u otras cuentas dejan de contar en los presupuestos en cuanto el hogar marca una cuenta como presupuesto mensual.
- **Tarjetas:** una tarjeta en «Otras» o «Ahorros» deja sus compras fuera de los presupuestos. Si se usa para el gasto del mes, debe clasificarse como presupuesto mensual.
- **Saldos confirmados:** un movimiento movido a una cuenta cuyo saldo se confirmó después de su fecha no cambia ese saldo, porque el saldo confirmado ya lo incluye. Pasa lo mismo al registrar un movimiento con fecha anterior.
- **App:**
  - El registro dice «Cuenta de origen» (en los ingresos, «Entró a») y propone la primera cuenta de presupuesto mensual (`defaultSourceAccount`).
  - El detalle tiene «Editar», que abre la misma hoja en modo edición.
  - Las filas de Movimientos llevan la marca del banco sobre el icono (`NexoListRow.iconBadge`).
  - Análisis añade «De dónde salió» (`monthAccountSpend`).
  - El desglose del disponible dice «En el presupuesto mensual» y explica la regla.
- **Modo local:** `BudgetScope` (Dart) replica la regla en el repositorio en memoria y en `computeAvailable`.
- **Pruebas:** `supabase/tests/source_account_test.sql` y `test/features/transactions/source_account_test.dart`.
