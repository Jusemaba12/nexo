-- NEXO, préstamos (1 de 2): tipos de movimiento nuevos.
--
-- Va sola porque Postgres no deja usar un valor nuevo de un enum en la
-- misma transacción en que se añade. Aplicarla y después
-- 20261117100000_loans.sql.
--
-- loan_disbursement: dinero que sale de una cuenta para prestarlo.
-- loan_repayment: dinero que vuelve de un préstamo (abono o pago total).
-- Ninguno es gasto ni ingreso: mueven el saldo de la cuenta, pero los
-- totales del mes, los presupuestos y la proyección solo cuentan
-- income, expense y refund.

alter type public.transaction_type add value if not exists 'loan_disbursement';
alter type public.transaction_type add value if not exists 'loan_repayment';
