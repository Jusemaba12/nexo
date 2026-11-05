# ADR-003: Movimientos inmutables con anotaciones y ajustes, sin partida doble

- **Estado:** aceptada
- **Fecha:** 3 de noviembre de 2026

## Contexto

La especificación pide trazabilidad completa: no sobrescribir nunca lo que llegó del banco, corregir con ajustes o reversiones y poder explicar de dónde sale cada cifra. La primera versión lo resolvía con contabilidad de partida doble (`ledger_entries`).

Para un hogar con una cuenta compartida, la partida doble obliga a modelar cuentas contables para cada categoría, reserva y meta, y complica cada consulta sin dar más trazabilidad que un registro inmutable bien hecho.

## Decisión

- `transactions` guarda el movimiento **tal como llegó** (descripción original, importe, fecha, fuente) más los datos normalizados, con una clave de idempotencia única por hogar. La app no puede modificarlo.
- Lo que decide el usuario (categoría, notas) va en `transaction_annotations`. La vista `transactions_effective` combina las dos.
- Las correcciones son registros de `adjustments` o un cambio de estado a `reversed`, nunca una edición del importe original.
- Cada cambio queda en `audit_logs`.
- El **saldo conciliado** es el último saldo confirmado (`balance_snapshots`: escrito por el usuario, leído de un correo o de un extracto) más los movimientos confirmados posteriores.

## Consecuencias

- Se puede reconstruir cualquier cifra desde los movimientos originales.
- Las consultas son directas: sumas sobre movimientos efectivos.
- Si NEXO llega a manejar varias cuentas, activos y pasivos, habrá que reevaluar la partida doble en un ADR nuevo.
