# ADR-001: Supabase como backend en lugar de un servidor propio

- **Estado:** aceptada
- **Fecha:** 3 de noviembre de 2026

## Contexto

La primera versión de la especificación proponía un monolito modular en NestJS con Prisma, Redis y BullMQ. NEXO lo van a usar dos personas y el equipo es una sola persona: alojar, actualizar y pagar un servidor propio sería la parte más cara del proyecto sin aportar nada que los usuarios noten.

Lo que el backend tiene que garantizar es concreto: aislar los datos por hogar, que la app no escriba directamente en el registro financiero, guardar secretos fuera del teléfono, ejecutar tareas programadas y llamar a servicios externos (IA, correo).

## Decisión

Usar **Supabase** (plan gratuito):

- **Postgres con seguridad por fila (RLS)** en todas las tablas, con `is_household_member(household_id)` como regla común.
- **Lecturas** desde la app con PostgREST, protegidas por RLS.
- **Escrituras críticas** solo con funciones de la base de datos (`security definer`, `search_path` vacío) o Edge Functions que validan permisos. La app no tiene `insert`, `update` ni `delete` sobre esas tablas.
- **Edge Functions** (Deno/TypeScript) para la lógica que necesita secretos o servicios externos.
- **pg_cron** y **Vault** para tareas programadas y secretos.
- **Supabase Auth** con código de un solo uso por correo.

## Consecuencias

- Sin servidor que mantener ni costo fijo mientras el uso quepa en el plan gratuito.
- La seguridad vive en la base de datos: hay que probarla con scripts como `supabase/tests/households_rls_test.sql`.
- Las migraciones las aplica el dueño del proyecto en el SQL Editor.
- Si NEXO se vuelve comercial, el núcleo financiero en TypeScript (`supabase/functions/_shared/finance/`) se puede mover a un servicio propio sin reescribirlo.
