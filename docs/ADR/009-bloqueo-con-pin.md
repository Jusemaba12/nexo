# ADR-009: Bloqueo con PIN y biometría en el dispositivo

- **Estado:** aceptada
- **Fecha:** 4 de noviembre de 2026 (revisada el 5 de noviembre: PIN de 4 dígitos y obligatorio)

## Contexto

Las cifras del hogar no deben verse si alguien toma el teléfono desbloqueado ni en el selector de apps. La sesión de Supabase dura semanas, así que hace falta una barrera propia de la app.

## Decisión

- **PIN de 4 dígitos, obligatorio**, que no puede ser todo repetido ni seguido. Es del teléfono, no del hogar: cada miembro crea el suyo. Al entrar en un teléfono sin PIN, el router lleva a crearlo (después del aviso de privacidad y antes del hogar) y ofrece activar Face ID o la huella en el mismo paso. No se puede desactivar.
- Los intentos limitados compensan los pocos dígitos. Un PIN guardado con otra longitud (los de 6 de la primera versión) se descarta y se pide uno nuevo.
- Se guarda como **HMAC-SHA256 con sal aleatoria, repetido 10.000 veces**, en el llavero de iOS o el Keystore de Android (`flutter_secure_storage`, solo en este dispositivo y sin copias en iCloud). El PIN nunca sale del teléfono.
- **Intentos:** 5 fallos sin espera y después 30 s, 1, 5 y 15 minutos. Los fallos se guardan para que cerrar la app no los reinicie.
- La app se bloquea **al abrirse y tras 1 minuto en segundo plano**. `AppLockGate` pone la pantalla del PIN encima de todo y deja la app montada debajo, así que al desbloquear se vuelve a la misma pantalla.
- **Face ID, Touch ID o huella** opcionales (`local_auth`), solo biometría: el código del teléfono no sustituye al PIN de NEXO.
- **Cerrar sesión** vuelve a pedir el PIN sin salir de la cuenta. **Desvincular este teléfono** cierra la cuenta y borra el PIN y la biometría; para volver hay que entrar con un código en el correo y crear un PIN nuevo.
- Mientras la app no está activa se muestra una **portada** sin cifras. En Android 13+ además se desactiva la captura del selector de apps.
- **Olvidar el PIN:** desde la pantalla del PIN se desvincula el teléfono y se vuelve a entrar con el correo; los datos del hogar están en el servidor. Reinstalar también lo quita: como el llavero de iOS sobrevive a la desinstalación, el bloqueo se borra si faltan las preferencias que deja una instalación (`lock.installed`).

## Consecuencias

- Android necesita `FlutterFragmentActivity` y temas AppCompat para el diálogo de huella.
- Reinstalar borra los ajustes locales (apariencia, PIN). Los datos del hogar están en el servidor y no se pierden.
