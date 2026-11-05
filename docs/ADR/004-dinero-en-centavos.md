# ADR-004: Dinero como entero en centavos con moneda explícita

- **Estado:** aceptada
- **Fecha:** 3 de noviembre de 2026

## Contexto

Los números de coma flotante (`double`, `float`) no representan exactamente cantidades como 0,10, y los errores se acumulan al sumar miles de movimientos. En una app financiera, un peso de diferencia en el saldo destruye la confianza.

## Decisión

- En la base de datos, los importes son `bigint` en **centavos de peso**.
- En Dart, el tipo `Money` (`lib/shared/domain/money.dart`) guarda un entero en centavos y una `Currency`. Las operaciones entre monedas distintas fallan.
- En TypeScript, el núcleo financiero usa el mismo modelo.
- Nunca `double` ni `float` para dinero. El formato para pantalla está en `formatMoney` y `moneyParts`, y se muestra con `NexoAmount`.
- Una sola moneda (COP) en esta etapa, pero explícita en cada importe.

## Consecuencias

- Sumas y restas exactas. Los repartos (p. ej. dividir un sobrante en porcentajes) deben decidir a dónde va el centavo que sobra, y probarlo.
- El COP casi no usa centavos en la práctica; guardarlos cuesta poco y evita migraciones si aparecen.
- Un entero de 64 bits alcanza para cualquier cifra de un hogar.
