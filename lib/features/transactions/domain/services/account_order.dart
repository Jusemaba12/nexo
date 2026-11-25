import 'package:nexo/features/transactions/domain/entities/financial_account.dart';

/// Posición de cada categoría en las listas: primero el presupuesto
/// mensual, luego los ahorros y al final lo demás.
int accountCategoryRank(AccountCategory category) => switch (category) {
  AccountCategory.monthlyBudget => 0,
  AccountCategory.savings => 1,
  AccountCategory.other => 2,
};

/// Las cuentas ordenadas por categoría. Dentro de cada categoría se
/// conserva el orden en que llegan (el servidor las envía por fecha de
/// creación), así que el orden es estable y predecible.
List<FinancialAccount> sortAccounts(List<FinancialAccount> accounts) {
  final List<(int, FinancialAccount)> indexed = <(int, FinancialAccount)>[
    for (int i = 0; i < accounts.length; i++) (i, accounts[i]),
  ];
  indexed.sort(((int, FinancialAccount) a, (int, FinancialAccount) b) {
    final int byCategory = accountCategoryRank(a.$2.category)
        .compareTo(accountCategoryRank(b.$2.category));
    return byCategory != 0 ? byCategory : a.$1.compareTo(b.$1);
  });
  return List<FinancialAccount>.unmodifiable(<FinancialAccount>[
    for (final (int, FinancialAccount) entry in indexed) entry.$2,
  ]);
}
