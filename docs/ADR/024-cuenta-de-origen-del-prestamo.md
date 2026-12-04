# ADR-024: Cuenta de origen de un préstamo

- Estado: aceptado
- Fecha: 3 dic 2026
- Relacionado: ADR-019 (préstamos), ADR-022 (cuenta de origen de los movimientos), ADR-023 (saldo confirmado con fecha).

## Contexto

Un préstamo guarda la cuenta de la que salió el dinero en tres sitios:

- el préstamo (`loans.source_account_id`);
- su movimiento de desembolso (`transactions.account_id`, tipo `loan_disbursement`);
- el evento `disbursed`.

Hasta ahora no se podía cambiar. Para corregirla había que cancelar el préstamo y registrarlo de nuevo, y eso solo era posible si no tenía abonos. El hogar había registrado desde «Bancolombia» varios préstamos que en realidad salieron de «Bolsillo».

## Decisión

1. **`update_loan` recibe la cuenta** (`p_source_account_id`, opcional). Si es distinta de la actual:
   - cambian a la vez el préstamo, el movimiento de desembolso y el evento `disbursed`;
   - el valor, la fecha, lo pendiente y los abonos no cambian (cada abono sigue en la cuenta donde se recibió);
   - la cuenta tiene que ser del hogar y estar activa (`account_not_found`);
   - un préstamo cancelado no se edita.
2. **Historial:** el evento `updated` guarda la cuenta antes y después, y `audit_logs` registra `loan_source_changed`. Nada se borra.
3. **Compatibilidad:** sin la cuenta (apps anteriores) funciona igual que antes.
4. **App:** «Editar préstamo» muestra «Sale de» con la cuenta actual. Al guardar con otra cuenta se recargan los saldos.

## Consecuencias

- El desembolso deja de descontarse de la cuenta anterior y se descuenta de la nueva, con la regla del saldo confirmado (ADR-023): si la fecha del préstamo es anterior al saldo confirmado de una cuenta, ese saldo no cambia.
- Sigue sin contar como gasto ni ingreso.
