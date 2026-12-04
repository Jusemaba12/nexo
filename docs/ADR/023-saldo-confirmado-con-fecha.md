# ADR-023: Saldo confirmado con fecha

- Estado: aceptado
- Fecha: 3 dic 2026
- Relacionado: ADR-011 (saldo conciliado), ADR-014 (extractos), ADR-022 (cuenta de origen).

## Contexto

El saldo de una cuenta es su último saldo confirmado más los movimientos posteriores. Un saldo confirmado a mano siempre quedaba fechado en el momento en que se escribía. Si el hogar creaba una cuenta o escribía su saldo inicial hoy, todos los movimientos de días anteriores quedaban antes de ese saldo y se daban por incluidos, aunque el saldo escrito fuera el de antes de esos gastos. Daba igual que se registraran después o que se les asignara la cuenta después.

Con los datos reales del hogar (3 dic 2026), 72 de 73 movimientos vigentes no descontaban. Las cuentas tenían el saldo confirmado la noche del 2 dic, y los movimientos eran de noviembre.

## Decisión

1. **`record_balance` acepta la fecha del saldo** (`p_as_of`):
   - Sin fecha, o con la de hoy: el saldo queda con la hora en que se escribe, como antes.
   - Con una fecha anterior: queda al inicio de ese día en Bogotá, así que cuentan los movimientos de ese día en adelante. Una fecha futura se rechaza (`invalid_date`).
2. **Un saldo fechado reemplaza a los posteriores de esa cuenta.** Se marcan con `balance_snapshots.superseded_at`; no se borran. `financial_snapshot` parte del último saldo que no esté reemplazado. `audit_logs` guarda la fecha y cuántos saldos se reemplazaron.
3. **Los movimientos no se tocan:** ni se duplican ni se reescriben. Solo cambia desde dónde se cuentan.
4. **App:**
   - «Actualizar saldo» pide «Saldo al» (hoy por defecto).
   - Al registrar o editar con una fecha anterior al saldo confirmado de la cuenta, la hoja avisa que no cambiará ese saldo.
   - El detalle de un movimiento incluido en el saldo confirmado lo explica y dice cómo cambiar la fecha.
   - La regla está en `inConfirmedBalance` (`confirmed_balance.dart`).

## Consecuencias

- **Para corregir una cuenta**, se vuelve a confirmar su saldo inicial con la fecha correcta. Los movimientos posteriores a esa fecha empiezan a contar.
- **Saldo real de hoy:** un saldo confirmado hoy (el del banco) sigue mandando desde ahora, igual que antes.
- **Extractos:** un saldo fechado antes del cierre de un extracto importado reemplaza también ese cierre. El hogar acaba de decir cuál era el saldo antes.
- **Pruebas:** `supabase/tests/balance_as_of_test.sql` y `test/features/transactions/balance_as_of_test.dart`.
