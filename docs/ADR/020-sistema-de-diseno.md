# ADR-020: Sistema de diseño de NEXO

- Estado: sustituido por [ADR-021](021-sistema-de-diseno-nexo-3.md) (1 dic 2026)
- Fecha: 30 nov 2026
- Sustituye en lo visual a: ADR-008 (tipografía y contraste) en lo que se contradiga.

## Contexto

Tras el rediseño con el Figma y NEXO 2.0, la app tenía la idea clara pero la
interfaz era desigual:

- **Navegación duplicada.** Había un menú lateral además de la barra inferior,
  y el perfil, los préstamos y Ajustes se abrían desde varios sitios.
- **Encabezados caros.** Cada pestaña gastaba unos 150 pt en una fila con el
  botón del menú, el título y el subtítulo.
- **Tres grises de superficie** (fondo, tarjeta y tarjeta destacada) que se
  mezclaban y daban un aspecto apagado.
- **Dos tipografías** con funciones solapadas (Poppins también en etiquetas)
  y un interletrado abierto que dispersaba el texto.
- **Repeticiones en Inicio.** La misma cifra salía tres veces, la bandeja del
  banco duplicaba «Para hoy» y había una ilustración decorativa sin función.

## Decisión

### Principios

1. **Una cifra manda por pantalla.** El resto apoya con tamaño y color
   secundarios.
2. **Una sola capa.** Fondo y tarjeta, sin sombras ni bordes. La superficie
   de control solo va dentro de las tarjetas: campos, píldoras, iconos en
   caja.
3. **Un patrón por intención.**
   - Toda acción que lleva a otra pantalla es una fila con icono en caja,
     título, ayuda y chevrón (`NexoActionRow`, filas de «Para hoy», Ajustes).
   - Toda sección empieza con `NexoSectionHeader`.
   - Toda elección es una píldora (`NexoChoicePill`).
4. **El color es información.** El monocromo es la base y el lavanda el único
   acento: lo elegido, el «+», los enlaces y el foco. Verde, ámbar y rojo
   solo marcan datos.
5. **Navegación en un solo lugar.**
   - La barra inferior tiene Inicio, Movimientos, Plan y Análisis, con el
     «+» en el centro.
   - Ajustes, con el perfil arriba y «Cerrar sesión» abajo, se abre desde la
     foto de Inicio.
   - No hay menú lateral.

### Tokens

| Token | Oscuro | Claro | Uso |
|---|---|---|---|
| `background` | `#0E0E10` | `#F4F4F6` | Fondo de pantalla |
| `surface` | `#17171A` | `#FFFFFF` | Tarjetas, barra, hojas |
| `surfaceElevated` | `#232328` | `#EBEBEF` | Controles dentro de tarjetas |
| `textPrimary` | `#F5F5F7` | `#111114` | Texto y acción principal |
| `textSecondary` | `#A1A1AA` | `#5E5E68` | Ayudas, etiquetas |
| `avatarBackground` | `#B9BCFF` | `#B9BCFF` | Acento de fondo (con `onAvatar`) |
| `secondary` | `#B9BCFF` | `#4B4FBF` | Acento como texto: enlaces, foco |
| `success` / `warning` / `error` | `#34D399` / `#FBBF24` / `#F87171` | `#047857` / `#A14A07` / `#C81E1E` | Solo datos |

Todo texto y acento llega a 4,5:1 sobre las tres superficies. Lo comprueba
`test/shared/configurations/theme/contrast_test.dart`.

**Tipografía:**

- Poppins solo en títulos de pantalla (28/34), títulos de sección (17/22),
  cifras (protagonista 40, principal 28) y botones (15).
- Open Sans en todo lo demás: texto (16/22), filas (14/18) y etiquetas (12/16
  semibold).
- Sin interletrado extra.

**Espacios y radios:**

- Rejilla de 4: margen lateral 20, bloques a 24, separación interna 12 y
  relleno de tarjeta 18.
- Radios de 12 (controles), 16 (filas y botones), 20 (tarjetas) y 24 (barra).
- Botones de 52 de alto; zonas táctiles de al menos 44.

**Elevación:** ninguna, salvo una sombra muy suave en la barra flotante, para
separarla del contenido que pasa por debajo.

## Consecuencias

- `NexoCard(elevated:)` ya no cambia el aspecto; se mantiene por
  compatibilidad.
- Se borraron el menú lateral, el botón de la bandeja del banco y la cartera
  3D de Inicio.
- Las ilustraciones 3D quedan solo en el PIN, el momento de marca.
- El total de las cuentas solo se muestra con varias cuentas o con tarjetas
  de crédito.
- Toda pantalla nueva usa estos tokens y componentes. Si un patrón no existe,
  se añade aquí antes de usarlo en una sola pantalla.
