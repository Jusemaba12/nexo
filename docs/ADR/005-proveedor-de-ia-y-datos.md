# ADR-005: Proveedor de IA de pago y mínimo de datos enviados

- **Estado:** aceptada
- **Fecha:** 3 de noviembre de 2026

## Contexto

NEXO Intelligence (clasificación, recomendaciones, simulaciones, chat) necesita un modelo de lenguaje. Los datos son financieros: movimientos, comercios, ingresos. Algunos niveles gratuitos de proveedores de IA permiten usar lo enviado para entrenar o mejorar sus productos.

## Decisión

- La IA va detrás de una abstracción (`AiProvider` en `supabase/functions/_shared/ai/`). El proveedor y el modelo se eligen con secretos del servidor, sin cambiar código.
- Solo se usan **planes de pago cuyas condiciones excluyen entrenar con los datos enviados**. Ningún nivel gratuito con esa cláusula.
- Las claves viven solo en los secretos de Supabase, nunca en la app ni en el repositorio.
- **Minimización:** a la IA se envía lo necesario (importes, fechas, categorías, comercio normalizado). Nunca números de cuenta completos, documentos de identidad, correos completos ni nombres de terceros.
- Las descripciones de movimientos y los correos se envían delimitados, como datos, con la instrucción explícita de no seguir nada de su contenido.
- Las cifras las calcula el núcleo financiero determinista; la IA interpreta y explica, no calcula.
- Límite diario de llamadas por hogar y registro de cada llamada.

## Consecuencias

- Hay un costo por uso, controlado por el límite diario.
- Cambiar de proveedor es cambiar un secreto y, como mucho, un adaptador.
- Hay que probar los intentos de inyección de instrucciones en descripciones de movimientos.
