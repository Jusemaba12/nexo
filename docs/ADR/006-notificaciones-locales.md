# ADR-006: Notificaciones locales en lugar de push

- **Estado:** aceptada
- **Fecha:** 3 de noviembre de 2026

## Contexto

La especificación original pedía Firebase Cloud Messaging. En iOS, el push necesita una cuenta de pago de Apple Developer, y la app se instala con la firma gratuita, que tampoco permite las capacidades de push. Mantener Firebase solo para Android duplicaría el trabajo.

## Decisión

- Avisos con **notificaciones locales** (`flutter_local_notifications` + `timezone`), programadas en el teléfono: obligación próxima, presupuesto cerca del límite, datos del banco sin llegar, cierre de mes, propuesta lista.
- La app reprograma todos los avisos al abrirse y cuando cambian los datos.
- Cada tipo de aviso se puede desactivar en Ajustes.

## Consecuencias

- Funciona en iOS y Android sin cuentas de pago.
- Un aviso que depende de algo que pasó en el servidor (p. ej. llegó un ingreso) solo se programa la próxima vez que se abre la app. Se acepta hasta que haya push.
- iOS limita a 64 las notificaciones programadas a la vez: el plan de avisos debe priorizar.
- Cuando haya cuenta de Apple Developer, se evaluará el push en un ADR nuevo.
