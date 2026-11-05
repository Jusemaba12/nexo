# ADR-009: Bloqueo con PIN y biometría en el dispositivo

- **Estado:** aceptada
- **Fecha:** 4 de noviembre de 2026

## Contexto

Las cifras del hogar no deben verse si alguien toma el teléfono desbloqueado ni en el selector de apps. La sesión de Supabase dura semanas, así que hace falta una barrera propia de la app.

## Decisión

- **PIN de 6 dígitos** (no cuatro, como en el diseño de referencia), que no puede ser todo repetido ni seguido. Es del teléfono, no del hogar: cada miembro elige el suyo.
- Se guarda como **HMAC-SHA256 con sal aleatoria, repetido 10.000 veces**, en el llavero de iOS o el Keystore de Android (`flutter_secure_storage`, solo en este dispositivo y sin copias en iCloud). El PIN nunca sale del teléfono.
- **Intentos:** 5 fallos sin espera y después 30 s, 1, 5 y 15 minutos. Los fallos se guardan para que cerrar la app no los reinicie.
- La app se bloquea **al abrirse y tras 1 minuto en segundo plano**. `AppLockGate` pone la pantalla del PIN encima de todo y deja la app montada debajo, así que al desbloquear se vuelve a la misma pantalla.
- **Face ID, Touch ID o huella** opcionales (`local_auth`), solo biometría: el código del teléfono no sustituye al PIN de NEXO.
- Mientras la app no está activa se muestra una **portada** sin cifras. En Android 13+ además se desactiva la captura del selector de apps.
- **Olvidar el PIN:** reinstalar la app lo quita. Como el llavero de iOS sobrevive a la desinstalación, el bloqueo se borra si faltan las preferencias que deja una instalación (`lock.installed`).

## Consecuencias

- Android necesita `FlutterFragmentActivity` y temas AppCompat para el diálogo de huella.
- Reinstalar borra los ajustes locales (apariencia, PIN). Los datos del hogar están en el servidor y no se pierden.
- Cuando la sesión con correo sea obligatoria, «olvidé el PIN» podrá ofrecer volver a entrar con un código.
