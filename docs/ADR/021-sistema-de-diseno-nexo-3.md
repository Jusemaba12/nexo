# ADR-021: Sistema de diseño NEXO 3

- Estado: aceptado
- Fecha: 1 dic 2026
- Sustituye a: ADR-020 (sistema de diseño). Actualiza ADR-008 en tipografía y contraste.

## Contexto

ADR-020 ordenó la interfaz, pero seguía atada al Figma de la comunidad: dos
tipografías, iconos Feather y SVG ajenos, ilustraciones 3D y una tarjeta por
fila. El usuario aprobó un rediseño completo («NEXO · Propuesta de diseño»,
artifact privado) y se aplicó en 12 fases sin cambiar la lógica, la
arquitectura ni el servidor:

1. Tokens, Inter y Lucide.
2. Componentes base.
3. Lista agrupada.
4. Inicio.
5. Registro unificado.
6. Movimientos y detalle.
7. Plan.
8. Análisis.
9. Ajustes y perfil.
10. Formularios.
11. Estados, bloqueo y entrada.
12. Pulido y documentación.

## Decisión

### Principios

1. **Una cifra manda por pantalla**: grande, en Inter con cifras
   tabulares. Lo demás apoya en gris.
2. **Lista agrupada, nunca una tarjeta por fila.** Las filas van dentro de
   una sola tarjeta con separadores interiores, y el separador empieza
   después del icono.
3. **El color es información.**
   - El lavanda es el único acento: lo elegido, el «+», los enlaces y el foco.
   - Verde, ámbar y rojo solo marcan datos.
   - El coral representa a la pareja.
4. **Un patrón por intención.**

| Intención | Patrón |
|---|---|
| Ir a otra pantalla | `NexoListRow` con chevrón |
| Crear otro elemento | `NexoAddRow` al final de la lista («Añadir…») |
| Cambiar de vista | `NexoSegmented` |
| Filtrar o elegir | `NexoPill` / `NexoChoicePill` |
| Resumen de una sección | `NexoSummaryCard` + `NexoProgressBar` |
| Formulario | `NexoFormScaffold`: cifra primero (`NexoAmountField`), lista agrupada (`NexoFormTextField`, `NexoFormValueRow`), «Más detalles» (`NexoMoreDetails`) y botón fijo |
| Elegir de una lista | `showNexoPicker` (hoja con visto) |
| Mes | `NexoMonthButton` + `showNexoMonthPicker` |
| Vacío | `NexoEmptyState`: tarjeta alineada a la izquierda y botón secundario |
| Cargando | `NexoLoadingView` / `NexoSkeletonList`: esqueleto arriba, nunca una rueda |
| Error | `NexoErrorView` / `NexoInlineError`: franja roja en línea con «Reintentar» |
| Confirmación | `showNexoConfirmation`: aviso breve, sin diálogo |
| Marca | `NexoBrandMark` (lavanda y coral) en el bloqueo y la entrada |

5. **Navegación en un solo lugar.**
   - La barra flotante tiene Inicio, Movimientos, «+», Plan y Análisis.
   - Ajustes se abre desde los avatares del hogar en Inicio.
   - Plan agrupa Presupuestos, Pagos, Metas y Préstamos en un control segmentado.

### Tokens

| Token | Oscuro | Claro | Uso |
|---|---|---|---|
| `background` | `#0B0B0D` | `#F5F5F7` | Fondo |
| `surface` | `#141417` | `#FFFFFF` | Tarjetas, listas, barra, hojas |
| `surfaceElevated` | `#1E1E22` | `#EDEDF1` | Controles e iconos en caja |
| `controlSelected` | `#2E2E35` | `#FFFFFF` | Segmento elegido |
| `divider` | `#26262C` | `#E4E4EA` | Separadores de lista |
| `textPrimary` | `#F2F2F4` | `#111114` | Texto, botón principal |
| `textSecondary` | `#9A9AA3` | `#5E5E68` | Ayudas, etiquetas, marcadores |
| `secondary` | `#B4B7FF` | `#4B4FBF` | Acento como texto e icono |
| `avatarBackground` / `onAvatar` | `#B4B7FF` / `#101014` | igual | Acento de fondo con texto oscuro |
| `partner` | `#FFB4A2` | `#FFB4A2` | La pareja |
| `success` / `warning` / `error` | `#4ADE80` / `#F5B544` / `#F87171` | `#047857` / `#A14A07` / `#C81E1E` | Solo datos |

**Contraste.** `test/shared/configurations/theme/contrast_test.dart` hace
fallar las pruebas si se rompe alguna de estas condiciones:

- Todo texto y acento llega a 4,5:1 sobre las tres superficies.
- El error en línea y el aviso ámbar se leen sobre su franja.
- Las barras de «En qué se fue» llegan a 3:1. Sus opacidades son 1, 0,83 y
  0,66, en `AnalysisMonthCard.barOpacity`.

El marcador «$ 0» de las cifras usa `textSecondary` entero: al 50 % no llegaba
a 3:1.

**Tipografía.** Inter en toda la app (OFL, recortada al alfabeto latino, con
cifras tabulares). `NexoTypography` define los estilos:

| Estilo | Uso |
|---|---|
| `greeting` 28/34 bold | Título de pestaña |
| `amountHero` 44 bold | Cifra de los formularios |
| `amount` 28 bold | Cifra principal |
| `cardTitle` 17/22 semibold | Títulos de tarjeta |
| `text` y `listRow` 15/20 | Texto y filas |
| `helper` 13/18 | Ayudas |
| `label` 12/16 semibold | Etiquetas en mayúsculas de `NexoSectionLabel` |

En el bloqueo y la entrada, el título va a 24 bold.

**Espacios y radios.**

- Margen lateral de 20.
- Bloques a 28.
- Separación interna de 12.
- Relleno de tarjeta de 16.
- Radios: 22 (tarjeta), 14 (filas y controles), 12 (icono en caja), 24 (barra).
- Botones de 52 de alto; zonas táctiles de al menos 44.

**Iconos.** Lucide (`lucide_icons_flutter`), trazo 2.

La propuesta sugería 1,75. Se midió el paquete y sus grosores son
100–600 = 0,5 / 1 / 1,54 / 2 / 2,5 / 3. No hay 1,75, y 1,54 queda en 1,2 px
en los iconos de 18, demasiado fino.

**Accesibilidad.**

- Texto grande: con la escala por encima del 130 %:
  - la acción del encabezado de pestaña baja bajo el título;
  - las filas de «En qué se fue» parten la cifra en otra línea;
  - el teclado del PIN se compacta. Ese teclado también se compacta en
    pantallas de menos de 700 pt, y limita el texto al 160 %.
- Semántica: las píldoras son un solo nodo con nombre, estado y acción. El
  toque que oculta el teclado no se anuncia.
- `test/accessibility/large_text_test.dart` recorre la app a 402 × 874 pt
  con el texto al 100 % y al 200 %. Comprueba que no haya desbordes y que
  las zonas táctiles tengan nombre y tamaño.

## Consecuencias

- **Recursos borrados:**
  - las ilustraciones 3D y los SVG del Figma de la comunidad;
  - `PinHero`, `NexoDrawer` y `HomeMonthCard`;
  - Poppins y Open Sans.

  Ya no hay recursos de terceros que pidan atribución (la nota CC BY de
  `AUDITORIA_VISUAL.md` deja de aplicar).
- **Pantallas no rediseñadas:** el simulador y la proyección completa
  conservan su contenido. Solo heredan los componentes.
- **Pantallas nuevas:** toda pantalla nueva usa estos tokens y componentes.
  Si falta un patrón, se añade aquí antes de usarlo en una sola pantalla.
