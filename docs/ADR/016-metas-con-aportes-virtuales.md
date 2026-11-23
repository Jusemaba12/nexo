# ADR-016: Metas con aportes virtuales

- **Estado:** aceptada
- **Fecha:** 23 de noviembre de 2026

## Contexto

La pestaña Metas (§5) debe mostrar fondo de emergencias, viajes, vivienda, vehículo, compras importantes y metas propias con su avance. NEXO no mueve dinero (§2): no puede pasar plata a un bolsillo ni a otra cuenta.

## Decisión

- Una meta tiene nombre, tipo, valor objetivo y fecha opcional (`financial_goals`).
- **Lo ahorrado son aportes virtuales** que registra el hogar (`goal_contributions`); un retiro es un aporte negativo y no puede dejar la meta por debajo de cero. La plata sigue en las cuentas.
- Con fecha, el servidor calcula los meses que quedan (contando el mes empezado, al menos 1) y el **aporte mensual necesario**, redondeado hacia arriba. La misma regla está en Dart (`goal_planning.dart`) con los mismos casos.
- La meta queda alcanzada al llegar al objetivo y deja de estarlo si un retiro o un objetivo más alto la dejan por debajo.
- Para el fondo de emergencias la app sugiere seis meses del gasto del mes pasado.

## Consecuencias

- Los aportes no descuentan del saldo: en la fase 5 se convertirán en reservas que sí restan del dinero disponible, y la distribución de un ingreso podrá proponer aportes que el hogar aprueba.
- Las notificaciones de «meta alcanzada» llegan en la fase 7.
