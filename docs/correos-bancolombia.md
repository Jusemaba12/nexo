# Alertas por correo de Bancolombia

Estructura de las alertas de movimientos, sacada de correos reales (sept.–nov. 2026). Los ejemplos están **anonimizados**: nombres, cuentas, tarjetas, llaves, valores y fechas son inventados; la redacción y los formatos son los reales.

## Cómo llegan

- **Asunto:** siempre `Alertas y Notificaciones` (no sirve para saber el tipo).
- **Remitentes** (los tres válidos; el banco ha ido cambiando):
  - `alertasynotificaciones@ayn.notificacionesbancolombia.com` (el actual, desde oct. 2026)
  - `alertasynotificaciones@an.notificacionesbancolombia.com`
  - `alertasynotificaciones@bancolombia.com.co` (antiguo)
- **Cuerpo:** HTML con mucho relleno (publicidad de «Día a Día», avisos de seguridad, teléfonos). El dato está en **una sola frase** que empieza por `Bancolombia:` y termina antes de `¿Dudas?`, `Si tienes dudas` o `¿Tienes dudas?`. El resumen (*snippet*) de Gmail ya trae esa frase casi siempre completa.
- Con el remitente `ayn.` el texto plano sale como tabla (`| ... |`) y con `an.` como texto con saltos de línea: hay que normalizar espacios y saltos antes de leer.
- Otros remitentes del banco (`extractosbancolombia@…`, `info@mercadeo…`, `informacion@solicitudes…`) **no son movimientos**: se ignoran.

## Tipos de alerta

| Tipo | Sentido | Frase (anonimizada) |
|---|---|---|
| Compra con débito | sale | `Bancolombia: Compraste $45.900,00 en TIENDAS ARA con tu T.Deb *5678, el 12/11/2026 a las 19:38.` |
| Retiro en cajero | sale | `Bancolombia: Retiraste $100.000,00 en CAJERO_CENTRO de tu T.Deb **5678 el 22/11/2026 a las 13:20.` |
| Transferencia enviada (a cuenta o celular) | sale | `Bancolombia: Transferiste $25000.00 desde tu cuenta *1234 a la cuenta *3001234567 el 19/11/26 a las 21:53.` |
| Transferencia enviada por llave Bre‑B | sale | `Bancolombia: NOMBRE, transferiste $180000.00 a la llave 3001234567 desde tu cuenta *1234 a NOMBRE APELLIDO el 20/11/26 a las 22:36. Con Bre-b es de una y gratis.` |
| Pago con código QR | sale | `Bancolombia: NOMBRE COMPLETO pagaste $24000.00 por codigo QR desde tu cuenta *1234 a la llave @comercio el 27/09/2026 a las 19:30.` |
| Transferencia recibida | entra | `Bancolombia: Recibiste una transferencia por $469,000 de NOMBRE APELLIDO en tu cuenta **1234, el 17/11/2026 a las 14:51.` |
| Transferencia recibida por llave Bre‑B | entra | `Bancolombia: NOMBRE, recibiste una transferencia de NOMBRE APELLIDO por $112000.00 en tu cuenta *1234 conectada a la llave 3001234567 el 19/10/26 a las 19:45.` |
| Pago recibido (nómina, proveedores) | entra | `Bancolombia: Recibiste un pago por $3500000.00 de EMPRESA EJEMPLO a tu cuenta AHORROS, el 15:32 a las 23/10/2026.` |
| Pago recibido como proveedor | entra | `Bancolombia: Recibiste un pago PROVEEDOR de FONDO EJEMPLO por $3400000.00 en tu cuenta de Ahorros el 24/08/2026 a las 11:54.` |
| Pago con Botón Bancolombia (plantilla «Notificación Transaccional») | sale | `Notificación Transaccional Bancolombia: Transferiste $33400.00 por Boton Bancolombia a Wompi SAS desde producto *1234. 22/11/2026 10:09:13` (hora con segundos) |

No apareció ninguna alerta de la **tarjeta de crédito** Bancolombia (ni compras ni pagos) en los últimos meses: o no tiene alertas por correo activadas o no se usó. Hace falta un ejemplo antes de leerlas.

## Trampas que el lector debe manejar

1. **El formato del valor cambia según el tipo:**
   - Compras y retiros: `$45.900,00` (punto de miles, coma decimal).
   - Transferencias, Bre‑B, QR y pagos: `$25000.00` (sin separador de miles, punto decimal) o `$25000` sin decimales.
   - Transferencia recibida (plantilla `an.`): `$469,000` (coma de miles, sin decimales).
   - Regla: si termina en separador seguido de exactamente 2 dígitos, eso son los centavos; los demás puntos y comas son de miles. `$469,000` → 469.000 pesos (3 dígitos tras la coma = miles).
2. **La fecha cambia de formato:** `12/11/2026` y `19/11/26` (año de 2 dígitos). Siempre día/mes/año, hora local de Colombia en 24 h.
3. **Fecha y hora invertidas** en «Recibiste un pago»: `el 15:32 a las 23/10/2026`. Leer por patrón (`\d{1,2}:\d{2}` es la hora, `\d{1,2}/\d{1,2}/\d{2,4}` la fecha), no por posición.
4. **Cuenta enmascarada** con uno o dos asteriscos: `*1234` o `**1234`. Con los últimos 4 dígitos se elige la cuenta de NEXO (la tarjeta débito `T.Deb *5678` pertenece a la cuenta de ahorros).
5. **Destino de una transferencia:** `*3001234567` (10 dígitos que empiezan por 3) es un celular (Nequi u otra billetera); con 11 dígitos suele ser una cuenta de otro banco. La llave Bre‑B puede ser número, `@usuario` o cédula.
6. **El nombre del comercio viene recortado y en mayúsculas** (`JUAN VALDEZ CAFE UNI`, `UNE TELCO UNE PAGO E`) y a veces con caracteres dañados (`OCA@A` por `OCAÑA`). Sirve para clasificar con `category_keywords` y lo que aprende el hogar.
7. **Movimientos entre cuentas propias:** una transferencia recibida cuyo remitente es el propio titular (p. ej. desde Nu a Bancolombia por llave) debe proponerse como **transferencia** entre cuentas del hogar, no como ingreso. Lo mismo con envíos a la pareja si su cuenta también está en NEXO.
8. **Varios correos por hilo:** Gmail agrupa alertas en un mismo hilo; hay que leer cada mensaje, no cada hilo.
9. **Idempotencia:** usar el id del mensaje de Gmail como clave para no registrar dos veces la misma alerta.

## Lo que falta

- Un ejemplo de alerta de la tarjeta de crédito Bancolombia (compra y pago).
- Nu y Nequi no envían correos: sus movimientos tendrán que llegar por extracto, por notificación del teléfono (fase posterior) o a mano. Las transferencias de Bancolombia hacia Nequi/Nu sí se ven desde el lado de Bancolombia.
