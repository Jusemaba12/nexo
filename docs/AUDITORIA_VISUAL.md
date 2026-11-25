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

- Las ilustraciones 3D y el avatar del Figma son de otro autor: no se incluyen hasta confirmar su licencia (§4.1). En su lugar van iconos, la foto de perfil o el avatar por defecto.
- La pantalla de tarjetas apiladas del Figma no se copió tal cual: NEXO muestra una tarjeta por cuenta (fase A1), con el color de cada banco (fase A5).
- Las pantallas que no están en el Figma (Actividad, Metas, Inteligencia, presupuestos, simulador…) siguen el lenguaje del archivo; no hay un diseño de referencia con el que compararlas píxel a píxel.
