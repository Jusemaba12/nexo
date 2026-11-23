# ADR-015: Presupuestos con versiones y obligaciones que solo se pagan con confirmación

- **Estado:** aceptada
- **Fecha:** 23 de noviembre de 2026

## Contexto

La fase 4 pide presupuestos con historial de versiones (§6.4) y obligaciones que no se marcan como pagadas hasta que exista un movimiento conciliado o la confirmación del usuario (§6.5).

## Decisión

- **Presupuestos mensuales por categoría de gasto.** Cada cambio es una fila nueva en `budget_lines` que vale desde el mes actual (`valid_from`); el límite de un mes es la última versión con `valid_from` anterior o igual. Un límite de cero quita el presupuesto. Así se puede comparar cualquier mes con el límite que tenía. Por ahora solo hay períodos mensuales; los personalizados quedan para cuando hagan falta.
- **Lo gastado** sale de los movimientos (gastos menos devoluciones, con la categoría del hogar si la puso), con `category_spend`, la misma regla que el resumen del mes.
- **Obligaciones** con frecuencia (única, semanal, quincenal, mensual, trimestral, anual), primera fecha y cuántos períodos ya se cerraron. El vencimiento n se calcula desde la primera fecha (`obligation_due`), así que un 31 pasa a 28 en febrero y vuelve a 31 en marzo. La misma regla está en Dart (`obligation_schedule.dart`) con los mismos casos de prueba.
- **Pagos solo con confirmación.** NEXO sugiere el movimiento que parece el pago (sale dinero, de la misma cuenta si la obligación la tiene, ±10 días del vencimiento, ±10 % del valor, sin pagar ya otra obligación) y pregunta. El hogar confirma con ese movimiento o lo marca a mano. Un movimiento paga una sola obligación (índice único).
- **Plantillas colombianas** en la app: arriendo, administración, servicios, internet, celular, cuota de la tarjeta, SOAT, impuesto vehicular, predial y declaración de renta (agosto). La prima y las cesantías son ingresos esperados, no pagos: entran en la fase 5 con el próximo ingreso.

## Consecuencias

- El 4x1000 todavía no se suma al valor de las obligaciones; entra con el dinero comprometido de la fase 5, que debe saber qué cuentas están exentas.
- Las alertas de presupuesto y de vencimientos (notificaciones) llegan en la fase 7.
- Las metas quedan para el siguiente paso de la fase 4.
