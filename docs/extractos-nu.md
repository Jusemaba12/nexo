# Extracto mensual de Nu (cuenta)

Estructura del extracto en PDF de la cuenta de Nu Colombia, sacada de un extracto real (octubre de 2026, 2 páginas). Los ejemplos están **anonimizados**: nombres, valores, placa y número de cuenta son inventados; la redacción y los formatos son los reales. Nu no envía alertas por correo, así que el extracto es la fuente de sus movimientos (ADR-002, fuente 2).

## Cómo se lee

- PDF con texto (no escaneado), sin contraseña. pdf.js da cada texto con su posición: agrupando por altura (`y`) y ordenando por `x` salen las filas.
- Trae datos personales que **no se guardan ni se envían a la IA**: nombre, dirección, cédula, «Nu Placa» y número de cuenta. El lector solo usa el período, el resumen y los movimientos.

## Página 1: encabezado y resumen

| Texto | Ejemplo | Uso |
|---|---|---|
| Período | `01 - 31 OCT 2026` | Año y mes de los movimientos (que solo traen día y mes). |
| Tu dinero al inicio del mes | `$1.000,00` | Comprobación. |
| Lo que entró a tu cuenta | `+$250.000,00` | Comprobación: suma de lo recibido. |
| Lo que salió de tu cuenta | `-$200.000,00` | Comprobación: suma de lo enviado. |
| Impuesto del 4x1000 | `-$800,00` | Movimiento del mes (gasto). |
| Costos por retiro | `$0,00` | Movimiento del mes si no es cero (gasto). |
| Rendimiento total de tu cuenta | `+$6,20` | Movimiento del mes (ingreso). |
| Tu dinero a final del mes | `$50.206,20` | Saldo confirmado al cierre del período. |

También separa «Dinero en tu Cuenta Nu» y «Dinero en tus cajitas», cada uno con su rendimiento anual. El saldo final es la suma de los dos.

**Cuadre:** inicio + entró − salió − 4x1000 − costos + rendimientos = final. En el extracto real cuadra al centavo. Si no cuadra, el lector se equivocó y no se importa nada.

## Página 2: movimientos

Una fila por movimiento: fecha corta, descripción y valor con signo.

```
20 oct | Recibiste de NOMBRE APELLIDO            | +$250.000,00
20 oct | Enviaste a NOMBRE APELLIDO              | -$200.000,00
       | Impuesto del 4x1000                     |
       |                                         | -$800,00
       | Rendimiento total de tu cuenta          | +$6,20
```

- Fecha: día y mes abreviado en español (`20 oct`); el año sale del período.
- Valores: `$` con punto de miles y coma decimal, signo `+` o `-` delante.
- El 4x1000 y los rendimientos van al final, **sin fecha** (son del mes entero) y el valor del 4x1000 puede caer en la línea siguiente. Se registran con la fecha de cierre del período.
- Los nombres pueden venir cortados: en el extracto real una misma persona aparece una vez con nombre completo y otra solo con dos nombres.

## Tipos vistos y por ver

Vistos: transferencia recibida (`Recibiste de`), transferencia enviada (`Enviaste a`), 4x1000 y rendimientos.

Faltan ejemplos reales de: compras con la tarjeta débito de Nu, pagos con PSE o QR, movimientos con las cajitas, abono de nómina y meses con varias páginas de movimientos. Hasta tenerlos, una fila que no encaje se muestra en la vista previa como «no reconocida» y no se importa sola.

## Cómo se importa

Ajustes → Cuentas → tocar la cuenta → «Importar extracto» → elegir el PDF. La función `statement-import` lo lee y la app muestra el período, si cuadra y los movimientos; solo si cuadra se puede importar (`import_statement`). Detalles en ADR-014.

