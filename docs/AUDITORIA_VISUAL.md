# Auditoría visual frente al Figma (24 nov 2026)

Fuente: archivo de la comunidad «Fintech – Mobile App UI Design» (especificación §4.1). Tiene cuatro pantallas en claro y oscuro: PIN, Inicio, Tarjetas y Menú lateral. El resto de pantallas de NEXO no existe en el Figma y sigue su mismo lenguaje (§4.2). Por el límite del plan de Figma solo se consultaron en esta revisión el menú lateral (`1:2`) y las tarjetas (`1:321`); los tokens ya estaban extraídos en `NexoColors`, `NexoTypography` y `NexoSizes`.

## Lo que ya estaba alineado

- **Colores:** todos salen de `NexoColors` (`context.colors`), claro y oscuro, con contraste AA comprobado en `contrast_test.dart`. No hay colores fijos en los widgets. Excepción documentada: los colores de marca de los bancos, centralizados en `bank_identity.dart` y con su propia prueba de contraste.
- **Tipografía:** Poppins para títulos y etiquetas y Open Sans para texto y cifras, todo en `NexoTypography`. Solo `NexoAmount` (decimales al 65 %) y `BankMark` (tamaño según el largo de la marca) ajustan el tamaño, a partir de un estilo del tema.
- **Superficies y radios:** fondo, superficie de lista y superficie destacada del Figma; radios de 20 (tarjeta), 18 (lista) y 14 (avatar); barra flotante de 80 de alto.
- **Componentes comunes:** `NexoCard`, `NexoPrimaryButton`, `NexoInput`, `NexoAppBar`, `NexoScreenHeader`, `NexoBottomNavigation`, `NexoBottomSheet`, `NexoEmptyState`, `NexoLoadingView` y `NexoErrorView` (estados vacío, de carga y de error), `NexoAmount` y `NexoPinPad`.
- **Iconos:** una sola familia (Material Icons): `_outlined` para opciones e iconos de lista y `_rounded` para acciones y estados activos.

## Diferencias encontradas y corregidas

| Diferencia | Corrección |
|---|---|
| El menú lateral era una fila con avatar pequeño y opción activa en azul; el Figma tiene botón de cerrar, foto grande centrada con lápiz, nombre centrado y opciones con icono de contorno sobre superficie neutra. | `NexoDrawer` rehecho así; la opción activa usa la superficie de lista, el icono en el color principal y el texto en negrita (el Figma no muestra estado activo). |
| Las acciones de la pantalla de tarjetas son filas en superficie destacada con una flecha en un círculo oscuro; NEXO no tenía ese componente. | `NexoActionRow`, usado en Inteligencia (Proyección y Simulador). |
| El relleno de las filas de lista estaba copiado en seis archivos. | `NexoSizes.tilePadding`. |
| Espacios de 2, 4 y 8 px y el radio de 4 px de las barras escritos a mano en muchos archivos. | Escala `NexoSizes.hairline` / `tight` / `small`, `radiusBar`, `iconSmall` y `actionButton`. |

## Limitaciones

- Las ilustraciones 3D y el avatar del Figma son de otro autor: en esta revisión no se incluyeron (ver el rediseño del 25 nov, que sí las incluye).
- La pantalla de tarjetas apiladas del Figma no se copió tal cual: NEXO muestra una tarjeta por cuenta (fase A1), con el color de cada banco (fase A5).
- Las pantallas que no están en el Figma (Actividad, Metas, Inteligencia, presupuestos, simulador…) siguen el lenguaje del archivo; no hay un diseño de referencia con el que compararlas píxel a píxel.

## Rediseño completo con el Figma (25 nov 2026)

El usuario pidió seguir el Figma al 100 % en diseño, iconos y colores. Se consultó el contexto de diseño de los cuatro nodos en oscuro (`1:621` PIN, `1:517` Inicio, `1:321` Tarjetas, `1:2` Menú) y se descargaron sus iconos e ilustraciones.

| Área | Cambio |
|---|---|
| Colores | Monocromo del Figma: fondo `#202020`, superficie `#2C2C2C`, destacada `#3D3D3D`, texto `#FAFAFA`/`#CACACA`, acento único lavanda `#BDC0FF`. Botones principales blancos en oscuro y negros en claro. Chips y botones segmentados en lavanda al seleccionarlos. |
| Iconos | Familia Feather (paquete `feather_icons`, trazo 2) en toda la app, en lugar de Material Icons. Los iconos propios del Figma (menú, enviar, añadir, seguir, Face ID, barra inferior) van como SVG en `assets/figma/icons/` y se pintan con `NexoFigmaIconView`, que cambia sus colores por los del tema. |
| Ilustraciones | Las 3D del Figma (cartera, recibo, billetes, moneda, caja fuerte, cupón) en `assets/figma/illustrations/`, reducidas con sips. |
| PIN | `PinHero`: dos anillos con degradado, ilustraciones flotando alrededor y la foto de perfil en un círculo lavanda; puntos de 14 px, dígitos en Poppins, Face ID con el icono del Figma. Las imágenes se precargan para que no aparezcan tarde. |
| Inicio | Barra con menú, foto centrada y bandeja de correos del banco (`BankInboxButton`, punto rojo si hay pendientes). Tarjeta «Registrar un movimiento» con el recibo que sobresale; saldo con la cartera a la izquierda y los últimos movimientos en el mismo bloque (`HomeBalanceGroup`). |
| Menú lateral | Filas de 50 px con icono Feather de 24 y Open Sans 16; la activa en blanco y negrita. Mismos iconos que la barra inferior. |
| Pestañas | `NexoTabHeader`: fila con el menú (y la acción de la pantalla) y debajo el título y el subtítulo, como en la pantalla de tarjetas. |
| Barra inferior | 80 de alto, radio 20, cajas de 40; la pestaña inactiva al 50 % de opacidad, sin punto. |

Limitaciones que siguen:

- SF Pro Rounded aparece en algunos textos del Figma, pero no se puede incluir en la app (licencia de Apple): se usa Poppins.
- Las ilustraciones y los iconos propios son del autor del archivo de la comunidad. Los archivos de la comunidad de Figma se publican, salvo que el autor diga otra cosa, con licencia CC BY 4.0, que pide atribución: falta añadir el crédito en la app (por ejemplo, en «Acerca de») antes de repartirla fuera de la pareja.
- Las pantallas que no están en el Figma (formularios, presupuestos, préstamos…) heredan los colores, iconos y componentes, pero no tienen un diseño de referencia propio.

## Rediseño NEXO 3 (1 dic 2026)

El usuario aprobó una propuesta de diseño propia («NEXO · Propuesta de diseño», artifact privado). Sustituye al Figma de la comunidad como guía, y se aplicó en 12 fases sin tocar la lógica ni el servidor. El sistema vigente está en [ADR-021](ADR/021-sistema-de-diseno-nexo-3.md).

| Área | Cambio |
|---|---|
| Tokens | Monocromo más oscuro (`#0B0B0D` / `#141417`) y lavanda como único acento. Se añaden el coral de la pareja, el separador y el segmento elegido. |
| Tipografía | Inter en toda la app, con cifras tabulares. |
| Iconos | Lucide con trazo 2 (el paquete no tiene 1,75: ver ADR-021). Se retiran Feather y los SVG del Figma. |
| Listas | Una tarjeta por grupo con separadores interiores, en vez de una tarjeta por fila. |
| Inicio | Avatares del hogar, ojo para ocultar cifras, cifra del mes con ritmo de gasto, «Para hoy», carrusel de cuentas y últimos movimientos. |
| Registro | Una sola hoja con teclado propio para gasto, ingreso y transferencia. |
| Movimientos | Selector de mes, búsqueda, filtros en píldora, entradas y salidas del mes, y días en mayúsculas. |
| Plan | Control segmentado con Presupuestos, Pagos, Metas y Préstamos. Cada sección tiene resumen, lista agrupada y «Añadir…». |
| Análisis | Mes elegido con Entró, Salió y Quedó, comparación con el mes anterior, «En qué se fue», próximos 30 días y herramientas. |
| Ajustes | Tarjeta de perfil con avatares y los grupos Hogar, Dinero, App y Cuenta. «Cerrar sesión» y la versión van al final. |
| Formularios | Cifra primero, lista agrupada, «Más detalles» y botón fijo. |
| Estados | Vacío en tarjeta, esqueleto de carga y error en línea. |
| Bloqueo y entrada | Marca de dos círculos, «Hola de nuevo», teclado de círculos y encabezado común en la entrada. |

### Revisión final (fase 12)

**Modo claro.** Se recorrieron en el simulador Bloqueo, Inicio, Movimientos, Plan, Análisis, Ajustes y los formularios, con datos y sin ellos.

**Contraste.** Dos combinaciones no llegaban al mínimo:

- El marcador «$ 0» (2,5 en oscuro y 2,1 en claro). Ahora usa el gris secundario entero.
- La tercera barra de «En qué se fue» en claro (2,3). Las opacidades pasan a 1, 0,83 y 0,66.

Ambas quedan en `contrast_test.dart`.

**Texto grande y lectores de pantalla.** `test/accessibility/large_text_test.dart` encontró y corrigió:

- El título de pestaña y el mes se desbordaban.
- Las filas de «En qué se fue» se desbordaban.
- El teclado del PIN quedaba fuera de la pantalla al 200 %.
- Las píldoras no tenían nombre para los lectores de pantalla.
- Toda la pantalla aparecía como un botón sin nombre (el toque que oculta el teclado).

**Coherencia.** La categoría de la cuenta usa la etiqueta de sección en mayúsculas y un campo en lista agrupada.

### Lo que queda

- **Recursos de terceros.** Ya no hay ninguno del Figma de la comunidad (ilustraciones 3D, SVG y Poppins), así que la atribución CC BY de la revisión anterior ya no hace falta.
- **Pantallas no rediseñadas por dentro.** El simulador de compras, la proyección completa y la revisión de correos del banco heredan los componentes, pero no tienen un diseño propio en la propuesta.
