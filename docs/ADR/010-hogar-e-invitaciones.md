# ADR-010: Hogar, miembros e invitaciones por código

- **Estado:** aceptada
- **Fecha:** 4 de noviembre de 2026

## Contexto

El hogar es el tenant financiero: todo lo del hogar lleva `household_id` y solo lo ven sus miembros activos. Las dos personas tienen que poder encontrarse en el mismo hogar sin que nadie más pueda entrar, y la app no debe poder saltarse esas reglas.

## Decisión

- Tablas `profiles`, `households`, `household_members`, `household_invitations` y `audit_logs` (migración `20261104000000_households`), todas con RLS.
- La app **solo lee**. Crear un hogar, invitar y unirse se hace con funciones de la base de datos (`create_household`, `create_household_invitation`, `accept_household_invitation`, `my_household`) que comprueban la sesión, la pertenencia y los límites, y lanzan el motivo como mensaje (`already_in_household`, `household_full`, `invalid_invitation`, `invalid_name`, `not_a_member`).
- **Un hogar activo por persona** y **dos miembros como máximo** en esta etapa (`household_member_limit`). El modelo admite más en el futuro.
- **Invitación:** código de 8 caracteres sin O, 0, I ni 1, generado con bytes aleatorios del servidor, válido 48 horas y de un solo uso. Solo se guarda su hash SHA-256; crear uno nuevo anula los anteriores.
- El perfil (`profiles`) lo crea un trigger al registrarse la cuenta. Ahí van el nombre visible y la aceptación del aviso de privacidad (Ley 1581 de 2012).
- El orden de entrada lo decide `entryRedirect`: correo, aviso, hogar, Inicio.

## Consecuencias

- El aislamiento entre hogares se prueba con `supabase/tests/households_rls_test.sql` (tres usuarios de prueba y rollback), que debe fallar si se abre una política.
- Para salir de un hogar o cambiar de hogar hará falta una función nueva (`leave_household`) y decidir qué pasa con los datos.
- Pertenecer al hogar no hace a nadie titular de las cuentas bancarias: eso irá en cada cuenta.
