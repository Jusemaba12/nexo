# ADR-011: Núcleo financiero en funciones de Postgres en esta etapa

- **Estado:** aceptada
- **Fecha:** 6 de noviembre de 2026

## Contexto

La especificación pide que las cifras (saldo, disponible, resumen del mes, proyecciones) salgan de un único núcleo financiero determinista, el mismo para la app, para el agente de IA y para las tareas programadas, y nunca de la IA. Proponía hacerlo en TypeScript dentro de las Edge Functions.

En la fase 2 las cifras son sumas sobre los movimientos y los saldos confirmados. Hacerlas en una Edge Function obligaría a leer todos los movimientos desde la base de datos para sumarlos fuera, y a desplegar y mantener una función más.

## Decisión

- El núcleo de la fase 2 vive en **funciones SQL** de la migración `20261106000000_transactions`: `financial_snapshot()` (saldo conciliado por cuenta, total, ingresos y gastos del mes y del anterior, gasto por categoría), `household_transactions()` (movimientos con su categoría efectiva) y las escrituras `create_account`, `record_balance`, `create_manual_transaction`, `annotate_transaction` y `reverse_transaction`.
- **Saldo conciliado:** último saldo confirmado de la cuenta más los movimientos confirmados posteriores. Un movimiento cuenta si su fecha es posterior al día del saldo confirmado, o es del mismo día y se registró después (`clock_timestamp()`).
- **Gasto del mes:** gastos menos devoluciones; las transferencias y los ajustes no son ingreso ni gasto.
- **Clasificación por reglas** al registrar: lo que el hogar enseñó (`classification_rules`, por comercio normalizado) y, si no, palabras de comercios comunes (`category_keywords`, gana la más larga). Al corregir una categoría se guarda la regla y se aplica a los movimientos de ese comercio que no tenían categoría puesta por el hogar.
- La prueba de referencia es `supabase/tests/transactions_test.sql`. El repositorio en memoria de la app (modo local y tests) imita las mismas reglas en versión sencilla; si difieren, manda la del servidor.

## Consecuencias

- Las herramientas del agente de IA (fase 6) llamarán a estas mismas funciones, así que la IA nunca calcula cifras.
- Cuando haya cálculos que no encajan bien en SQL (proyecciones, distribución del ingreso), se escribirán en el módulo TypeScript `supabase/functions/_shared/finance/`, que podrá leer estas funciones. Un ADR nuevo marcará esa división.
- Cambiar una regla de cálculo exige una migración nueva y actualizar la prueba SQL.
