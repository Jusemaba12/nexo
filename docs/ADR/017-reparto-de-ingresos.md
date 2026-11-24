# ADR-017: Reparto de ingresos con reservas virtuales

- **Estado:** aceptada
- **Fecha:** 23 de noviembre de 2026

## Contexto

La funcionalidad central (§6.6) es que NEXO prepare una propuesta para repartir cada ingreso confirmado y el hogar la apruebe. Las reservas son virtuales: NEXO no mueve plata (§2). La regla de aprobación está en ADR-007 (basta un miembro).

## Decisión

- **Una propuesta por movimiento de ingreso** (`distributions`, único por `transaction_id`). Se prepara al confirmar un ingreso esperado con su movimiento o al tocar «Repartir este ingreso».
- **Partidas, en orden**, cada una con la cifra en la que se basa para explicarla:
  1. Pagos fijos hasta el próximo ingreso (el comprometido del disponible).
  2. Lo que queda de los presupuestos del mes.
  3. Metas pendientes, el fondo de emergencias primero: su aporte mensual o, si no tiene fecha, el 10 % del ingreso; nunca más de lo que le falta.
  4. Un monto libre del 5 % del ingreso para cada miembro.
  5. El resto, flexible.
- **Informativas y reservas.** Pagos fijos, presupuestos y flexible no reservan nada: los dos primeros ya se descuentan del disponible y reservarlos los contaría dos veces. Al aprobar, las metas reciben su aporte (`goal_contributions`) y los montos libres quedan en `reservations` hasta que su dueño marque «Ya lo usé».
- **Validación.** La suma no pasa del ingreso (`over_income`) y lo que se reserva no pasa del disponible en el momento de aprobar (`over_available`).
- **Edición y aprobación.** Cualquier miembro cambia los valores; la aprobación guarda quién y cuándo (`decided_by`, `decided_at`). Una propuesta decidida no se vuelve a decidir.

## Consecuencias

- Los porcentajes (10 % emergencias, 5 % libre) son valores por defecto; cuando existan las preferencias financieras (§8, memoria estructurada) serán editables.
- El detalle del monto libre de cada uno es visible para el otro; ocultarlo queda para cuando existan preferencias por miembro.
- Las propuestas para ingresos que llegan por correo sin ingreso esperado se preparan a mano; en la fase 7 (automatización) se podrán preparar solas.
