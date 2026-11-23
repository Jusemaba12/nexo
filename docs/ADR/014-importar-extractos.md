# ADR-014: Importar extractos con vista previa y cuadre

- **Estado:** aceptada
- **Fecha:** 23 de noviembre de 2026

## Contexto

Nu, la cuenta donde el hogar junta los sueldos, no envía alertas por correo. Sus movimientos solo pueden llegar del extracto mensual en PDF (ADR-002, fuente 2). Un extracto mal leído metería cifras falsas en el núcleo financiero, y la especificación prohíbe inventar formatos (§12.1).

## Decisión

- **Dos pasos.** La función `statement-import` recibe el PDF, lo lee con pdf.js (sin IA) y devuelve una vista previa; no guarda nada. Si el hogar confirma, la app llama a la función SQL `import_statement` con los movimientos.
- **Lector por banco** (`supabase/functions/_shared/statements/`), probado con filas anonimizadas de un extracto real (`docs/extractos-nu.md`). Una fila con fecha y valor con signo se lee aunque su descripción sea de un tipo nuevo («otro»); lo que no tiene esa forma se muestra aparte y no se importa.
- **Cuadre obligatorio.** El resumen del extracto (inicio + entradas − salidas − 4x1000 − costos + rendimientos = final) debe cuadrar, y los movimientos deben sumar las entradas y salidas del resumen. Si no, la app no deja importar: es la garantía contra un lector equivocado.
- **Sin duplicados.** Cada movimiento lleva una clave estable dentro del extracto (fecha, sentido, valor, descripción y orden entre iguales): importar dos veces no duplica. Lo que ya estaba registrado a mano o por correo el mismo día, por el mismo valor y en el mismo sentido se concilia en vez de sumarse.
- **Saldo de cierre** como saldo confirmado al final del último día del período. Solo manda si es el más reciente; los movimientos del extracto llevan hora de mediodía para quedar antes de ese cierre y no contarse dos veces.
- **Datos personales.** El encabezado (nombre, cédula, dirección, número de cuenta) no se guarda ni se devuelve.

## Consecuencias

- Por ahora solo se leen extractos de la cuenta de Nu; otros PDF responden «no reconocido».
- Cada tipo nuevo de movimiento (compras, PSE, nómina, cajitas) necesita un extracto real que lo traiga; mientras tanto, si rompe el cuadre, ese extracto no se puede importar.
- El 4x1000 y los rendimientos entran como gasto e ingreso del mes con la fecha de cierre.
