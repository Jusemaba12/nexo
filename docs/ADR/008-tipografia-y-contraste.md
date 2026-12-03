# ADR-008: Tipografía de los importes y ajuste de contraste

- **Estado:** aceptada
- **Fecha:** 3 de noviembre de 2026

## Contexto

La especificación (§4.3) fija Poppins para títulos y cifras, Open Sans para el texto, y pide dígitos tabulares en los importes y contraste WCAG AA en cada combinación de texto y fondo.

1. **Dígitos tabulares.** Al revisar las fuentes con fontTools, Poppins (Medium y SemiBold) no tiene la función `tnum` y cada dígito tiene un ancho distinto (de 350 a 661 unidades). Open Sans tiene `tnum`, y además todos sus dígitos miden lo mismo por defecto (1171 unidades).
2. **Contraste.** Varios tokens de la especificación no llegan a 4,5:1 sobre alguna de las superficies (`background`, `surface`, `surfaceElevated`).

## Decisión

1. Los importes (`NexoTypography.amount` y `listAmount`) usan **Open Sans SemiBold** con `FontFeature.tabularFigures()`. La especificación permitía usar una fuente monoespaciada solo para los importes; Open Sans ya está incluida y sus dígitos son tabulares, así que se evita añadir otra fuente y que las cifras parezcan código. Poppins se queda para el saludo, los títulos, las etiquetas y los botones.
2. Se ajustan los tonos que no llegaban (contraste sobre la peor superficie):

| Tema | Token | Especificación | NEXO | Antes → después |
|---|---|---|---|---|
| Oscuro | `primary` | `#3B82F6` | `#7AB4FB` | 2,95 → 5,04 |
| Oscuro | `secondary` | `#8B5CF6` | `#B39BFB` | 2,57 → 4,65 |
| Oscuro | `error` | `#F87171` | `#FB8A8A` | 3,93 → 4,71 |
| Claro | `textSecondary` (Figma) | `#727272` | `#636363` | 4,00 → 4,99 |
| Claro | `primary` | `#2563EB` | `#1D4ED8` | 4,30 → 5,57 |
| Claro | `success` | `#059669` | `#047857` | 3,13 → 4,56 |
| Claro | `warning` | `#D97706` | `#A14A07` | 2,65 → 4,99 |
| Claro | `error` | `#DC2626` | `#C81E1E` | 4,01 → 4,77 |

   Sin cambios: en oscuro, `success`, `warning`, el texto y las superficies; en claro, `secondary`, el texto principal y las superficies.
3. En oscuro, el texto sobre `primary` es `#202020` (7,56:1). El blanco sobre el azul claro no llega al mínimo (2,15:1); es el mismo criterio de Material 3, con un primario claro y texto oscuro encima. En claro, el texto sobre `primary` es blanco (6,70:1).

## Consecuencias

- `test/shared/configurations/theme/contrast_test.dart` comprueba todas las combinaciones. Cambiar un token que rompa el contraste hace fallar los tests.
- En oscuro, el azul y el violeta son algo más claros que en la paleta original de la especificación.

## Revisión del 25 de noviembre de 2026: rediseño con el Figma

Por decisión del usuario, el Figma de la comunidad («Fintech – Mobile App UI Design») pasa a ser la guía completa de diseño, iconos y colores. Cambia:

1. **Importe principal** (`NexoTypography.amount`): Poppins SemiBold 30/36, como el saldo del Figma, sin dígitos tabulares. Es una sola cifra grande y no se alinea en columnas, así que el ancho variable de los dígitos no molesta. `listAmount` sigue en Open Sans con dígitos tabulares porque las listas sí alinean cifras. Los dígitos del PIN usan `NexoTypography.pinDigit` (Poppins SemiBold 32).
2. **Paleta**: el Figma es monocromo con un único acento lavanda (`#BDC0FF`). En oscuro, `primary` es `#FAFAFA` (botones blancos con texto `#202020`) y `secondary` el lavanda; en claro, `primary` es `#202020` y `secondary` `#4B4FBF` (el lavanda no llega a 4,5:1 sobre blanco). El azul y el violeta anteriores desaparecen. `contrast_test.dart` sigue comprobando todas las combinaciones.

## Revisión del 1 de diciembre de 2026: NEXO 3

[ADR-021](021-sistema-de-diseno-nexo-3.md) sustituye la tipografía y la paleta:

1. **Tipografía.** Inter en toda la app, con cifras tabulares también en las cifras grandes. Poppins y Open Sans se retiran. El problema de los dígitos de ancho variable de Poppins desaparece.
2. **Paleta.** La tabla de tokens vigente está en ADR-021.
3. **Contraste.** `contrast_test.dart` sigue comprobando todas las combinaciones de texto (4,5:1). Ahora incluye además las franjas de error y de aviso, el segmento elegido, el coral de la pareja y las barras de «En qué se fue» (3:1, al ser gráficos).
