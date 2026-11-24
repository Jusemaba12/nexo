# ADR-018: Proyecciones y simulador en el núcleo TypeScript

- **Estado:** aceptada
- **Fecha:** 24 de noviembre de 2026

## Contexto

ADR-011 dejó el núcleo financiero en funciones SQL y anticipó que los cálculos que no encajan bien en SQL, como las proyecciones, irían a un módulo TypeScript. La proyección recorre día a día un año, y el simulador repite esa proyección hasta para 365 fechas de compra: es lógica de bucles, no de consultas.

## Decisión

- **SQL reúne, TypeScript calcula.** `projection_inputs()` devuelve los datos del hogar de quien llama (saldo de cuentas sin tarjetas, reservado, pagos fijos con su 4x1000, ingresos esperados, gasto variable de 90 días sin los pagos de obligaciones, presupuestos y gasto de 30 días por categoría). El cálculo vive en `supabase/functions/_shared/finance/` (TypeScript sin dependencias, probado con Deno).
- **Función `finance`** con verificación de JWT: lee `projection_inputs` con la sesión de quien llama (RLS y `current_household_id`) y responde `projection` o `simulate`. Sin IA.
- **La app no recalcula**: muestra lo que responde la función. Sin servidor, la proyección y el simulador no están disponibles.
- La metodología está en `docs/FINANCIAL_CORE.md`.

## Consecuencias

- Las herramientas del agente de IA (fase 6) llamarán a la misma función, así que la IA nunca calcula cifras.
- Los vencimientos se calculan igual en SQL, Dart y TypeScript; los tres tienen los mismos casos de prueba (31 de enero → 28 de febrero → 31 de marzo).
