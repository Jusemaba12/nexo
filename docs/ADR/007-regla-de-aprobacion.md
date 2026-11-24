# ADR-007: Quién aprueba lo que prepara NEXO

- **Estado:** aceptada (el hogar la confirmó el 23 de noviembre de 2026)
- **Fecha:** 5 de noviembre de 2026

## Contexto

NEXO prepara y el hogar aprueba: distribuciones de ingresos, presupuestos, ajustes y recomendaciones nunca se aplican sin aprobación explícita. Falta decidir si basta con que apruebe una de las dos personas o si se necesitan las dos.

- Exigir a los dos da más control, pero una propuesta puede quedar días esperando y la app pierde utilidad.
- Que baste uno es ágil, pero el otro puede enterarse tarde de una decisión que lo afecta.

## Decisión

- **Basta con un miembro** para aprobar o rechazar cualquier propuesta.
- El otro miembro ve en Inicio quién aprobó qué y cuándo (desde `audit_logs` y `recommendation_decisions`).
- Lo aprobado se puede **revertir** creando la decisión contraria, que también queda registrada. Nada se borra.
- Más adelante se podrá marcar algunos tipos de decisión como «de los dos» (p. ej. cambiar el presupuesto aprobado del mes) si el hogar lo pide.

## Consecuencias

- El modelo de datos debe guardar quién decidió (`decided_by`) y cuándo en cada decisión.
- Si el hogar elige exigir a los dos, cada propuesta necesita un estado intermedio «aprobada por uno», y cambian las pantallas de Inteligencia.
