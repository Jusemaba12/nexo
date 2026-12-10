# ADR-026: Dividir movimientos entre cuentas, eliminarlos y su hora

- Estado: aceptado
- Fecha: 9 dic 2026
- Relacionado: ADR-003 (lo que llega no se reescribe), ADR-019 (préstamos), ADR-022 (cuenta de origen), ADR-023 (saldo confirmado con fecha).

## Contexto

Cada movimiento tenía una sola cuenta. Un gasto o una transferencia pagados con plata de varias cuentas no se podían registrar como tal. Tampoco se podía quitar un movimiento: los registrados a mano solo se anulaban, y quedaban en Actividad. Y la lista solo mostraba el día, aunque las alertas del banco traen la hora.

## Decisión

### Dividir entre cuentas

- **Modelo.** Cada parte es un movimiento de su cuenta, con el mismo `transactions.split_id`. Así nada de la lógica financiera cambia:
  - saldos, «Pueden gastar» y presupuestos por categoría ya suman por cuenta, y el presupuesto mensual solo cuenta las partes de sus cuentas (ADR-022);
  - gastos del mes, estadísticas y reportes suman cada parte una vez, sin duplicar.
- **El original.** Queda anulado con el mismo `split_id` (no se borra, ADR-003) y no se lista. Las partes copian su fecha, su hora, su hora de registro (para el saldo confirmado, ADR-023), su categoría y su nota.
- **`split_transaction(p_transaction_id, p_parts, p_idempotency_key)`:**
  - de 2 a 10 cuentas sin repetir, cada una con un valor positivo, y la suma exacta del original (`amount_mismatch`);
  - solo ingresos o gastos vigentes que no pagaron un pago fijo ni tienen un reparto (`not_splittable`);
  - desde una parte, vuelve a dividir: reemplaza las partes;
  - con la misma clave no se repite; queda en `audit_logs` (`transaction_split`).
- **Partes bloqueadas.** Un trigger impide cambiar sueltos el valor o la fecha de una parte (`split_locked`). La categoría y la nota se cambian en todas a la vez.
- **App.**
  - Actividad e Inicio muestran el grupo como una sola fila, con el total y «N cuentas». Al filtrar por una cuenta se ve lo que puso esa cuenta.
  - El detalle muestra lo que puso cada cuenta, con «Dividir entre cuentas» o «Cambiar división».
  - En el registro rápido, «Dividir» reparte el valor antes de guardar: se crea el movimiento y se divide con la misma clave, así que un reintento no duplica.
  - No se pasa a transferencia, préstamo ni reparto una parte suelta.

### Transferencia desde varias cuentas

- `create_transfer_multi(p_sources, p_to_account_id, …)` crea una salida por origen y una entrada por la suma, con el mismo `transfer_id`.
- No es ingreso ni gasto, igual que una transferencia normal.
- El destino no puede ser un origen (`same_account`).

### Eliminar

- **Qué hace `delete_transaction(p_transaction_id)`.** El movimiento deja de contar (anulado) y sale del historial (`deleted_at`, `deleted_by`), pero no se borra: queda auditado (`transaction_deleted`).
- **Por qué no se borra.** Lo del banco no vuelve a entrar al sincronizar, porque su clave de idempotencia sigue ahí.
- **Se elimina el grupo entero:** todas las puntas de una transferencia y todas las partes de un movimiento dividido.
- **Casos especiales:**
  - lo de un préstamo no se elimina (`loan_movement`): se corrige desde el préstamo;
  - si pagó un pago fijo, el pago vuelve a pendiente (solo el último; con pagos posteriores, `has_later_payment`);
  - si es un ingreso con reparto propuesto, el reparto se descarta; con reparto aprobado no se elimina (`has_distribution`).
- **App.** «Eliminar movimiento» reemplaza a «Anular». La confirmación dice la descripción, el valor y qué más se elimina (la transferencia completa, las partes, «no vuelve a aparecer al sincronizar»).

### Hora

- La lista trae `occurred_at` y se ordena por día y hora real; sin hora, por la hora de registro.
- `Transaction.time` (hora de Bogotá) es la del banco o, si se registró a mano el mismo día, la del registro. Si no, no hay hora: no se inventa.
- Actividad la muestra en el subtítulo y el detalle dice «Fecha y hora». En lo del banco, también «Llegó a NEXO» si es otra hora.

## Consecuencias

- Toda consulta que liste movimientos debe excluir `deleted_at` y los originales divididos (`split_id` con estado anulado). Las que suman solo `posted` ya los excluyen.
- Crear un movimiento a mano devuelve su id (`FinanceRepository.createManual`).
- Migración `20261210000000_movements.sql`, con prueba `supabase/tests/movements_test.sql`.
