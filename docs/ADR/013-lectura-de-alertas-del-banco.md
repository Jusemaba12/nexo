# ADR-013: Cómo se leen las alertas del banco y a qué cuenta van

- **Estado:** aceptada
- **Fecha:** 23 de noviembre de 2026

## Contexto

ADR-002 eligió los correos de alerta como fuente principal. Faltaba decidir cómo se leen, cómo se evita duplicar, cómo se sabe a qué cuenta va cada alerta y qué pasa con lo que no encaja. La estructura de las alertas reales de Bancolombia está en `docs/correos-bancolombia.md`.

## Decisión

- **Script de Google Apps Script** en el Gmail del titular, generado por la app con una clave propia (`nexo_` + 48 hex). En la base de datos solo queda su SHA-256 (`email_sync_keys`), una clave activa por persona. Cada 5 minutos envía a `bank-ingest` solo los correos de los remitentes de alertas del banco y avanza su marca de tiempo solo si el servidor respondió bien.
- **Lector determinista por banco** (`supabase/functions/_shared/banks/`), con pruebas en Deno basadas en correos reales anonimizados. Sin IA en este camino: el texto del correo solo se compara con patrones fijos, así que no puede dar instrucciones. Lo que no encaja no se adivina.
- **Remitente validado** en la función: un correo de otra dirección que imite el texto del banco se descarta sin guardarse.
- **Idempotencia** por el id del mensaje de Gmail (`email:<id>`): reenviar el mismo correo no crea otro movimiento.
- **Cuenta por dígitos:** cada cuenta guarda los últimos 4 dígitos de la cuenta y de sus tarjetas débito (`financial_accounts.match_digits`). Si la alerta no trae dígitos («a tu cuenta AHORROS»), va a la única cuenta de ese tipo con dígitos configurados.
- **Bandeja de revisión** (`bank_emails`, estados `unparsed` y `no_account`): nada se descarta sin que el hogar lo decida. Al asignar una cuenta a un correo, NEXO aprende sus dígitos. Solo se guarda la frase del movimiento, no el correo entero.
- **Hora exacta:** las alertas traen la hora del movimiento (`transactions.occurred_at`). El saldo conciliado la usa para no sumar una alerta atrasada a un saldo confirmado que ya la incluía.
- **Movimientos entre cuentas propias:** una transferencia de Nu a Bancolombia llega como ingreso. «Fue entre nuestras cuentas» (`convert_to_transfer`) anula el original y deja una transferencia de dos partes; el original no se edita (ADR-003).

## Consecuencias

- Las alertas de un formato nuevo (p. ej. la tarjeta de crédito Bancolombia) quedan en revisión hasta que haya un ejemplo real y su regla con prueba.
- `bank-ingest` se publica sin verificación de JWT (`--no-verify-jwt`): su autenticación es la clave del script.
- Si el script deja de enviar, Inicio avisa a los 7 días sin correos.
- Los bancos sin correos (Nu, Nequi) siguen entrando por extracto o a mano; lo que se mueve desde Bancolombia hacia ellos sí se ve en las alertas.
