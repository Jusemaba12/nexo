import 'package:nexo/features/transactions/domain/entities/financial_account.dart';

/// Qué cuentas forman el presupuesto mensual (ADR-022). Es la misma regla
/// que `budget_scoped` e `in_budget` en SQL:
///
/// - Si el hogar tiene alguna cuenta de categoría «Presupuesto mensual»,
///   solo esas cuentan para los presupuestos y el disponible (varias se
///   suman).
/// - Si no tiene ninguna, cuentan todas, como antes de separar.
/// - Se usa la categoría de hoy: reclasificar una cuenta recalcula también
///   lo pasado.
class BudgetScope {
  BudgetScope(List<FinancialAccount> accounts)
    : scoped = accounts.any(
        (FinancialAccount a) => a.category == AccountCategory.monthlyBudget,
      ),
      _budgetIds = <String>{
        for (final FinancialAccount a in accounts)
          if (a.category == AccountCategory.monthlyBudget) a.id,
      };

  /// El hogar separa el presupuesto mensual del resto de cuentas.
  final bool scoped;
  final Set<String> _budgetIds;

  /// Lo de [accountId] cuenta para el presupuesto. Sin cuenta (un pago fijo
  /// sin cuenta elegida) también.
  bool includes(String? accountId) =>
      !scoped || accountId == null || _budgetIds.contains(accountId);
}

/// Cuenta de origen que se propone al registrar (ADR-022): la primera de
/// presupuesto mensual que no sea tarjeta; si no hay, la primera de la
/// lista (ya ordenada por `sortAccounts`). Nula si no hay cuentas.
FinancialAccount? defaultSourceAccount(List<FinancialAccount> accounts) =>
    accounts
        .where(
          (FinancialAccount a) =>
              a.category == AccountCategory.monthlyBudget && !a.isCreditCard,
        )
        .firstOrNull ??
    accounts.firstOrNull;
