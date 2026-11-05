# ADR-002: Los correos de alerta del banco como fuente principal de movimientos

- **Estado:** aceptada
- **Fecha:** 3 de noviembre de 2026

## Contexto

NEXO tiene que enterarse sola de cada ingreso y cada gasto; si hay que anotarlos a mano, la app se abandona. En Colombia, las Finanzas Abiertas todavía no permiten a una persona conectar su cuenta a una app propia, y los agregadores cobran y piden un contrato comercial. El scraping con las credenciales del banco está descartado por seguridad y por las condiciones de los bancos.

Los bancos colombianos sí envían un correo por cada compra, transferencia, retiro o abono.

## Decisión

Las fuentes de movimientos, en orden:

1. **Correos de alerta del banco.** El titular instala un script de Google Apps Script (lo genera la app) que reenvía a una Edge Function solo los correos de los remitentes del banco, con una clave que se guarda como hash. Sin OAuth ni tokens de Gmail en el servidor.
2. **Extractos CSV/PDF** para conciliar y recuperar lo que no llegó por correo.
3. **Notificaciones de la app del banco en Android**, opcional y más adelante (iOS no lo permite).
4. **Finanzas Abiertas o agregadores** cuando exista un proveedor verificado para personas.

Todas terminan en el mismo flujo: validar, normalizar, aplicar idempotencia, conciliar, clasificar, guardar y emitir el evento.

## Consecuencias

- Los movimientos llegan en minutos desde el primer día y sin costo.
- Cada banco y cada tipo de alerta necesita un parser propio, probado con correos reales anonimizados. Los formatos no se inventan.
- El correo no siempre trae el saldo: el saldo conciliado parte del último saldo confirmado (ADR-003).
- Hay que validar el remitente para que un correo falso no cree movimientos, y tratar el texto como datos, nunca como instrucciones.
