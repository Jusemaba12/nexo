/// Categorías de los movimientos (especificación §6.3). La [key] es la que
/// se guarda en la base de datos; el nombre lo pone la app según el idioma.
enum TransactionCategory {
  housing('housing'),
  food('food'),
  transport('transport'),
  utilities('utilities'),
  health('health'),
  education('education'),
  entertainment('entertainment'),
  shopping('shopping'),
  restaurants('restaurants'),
  subscriptions('subscriptions'),
  debt('debt'),
  savings('savings'),
  investments('investments'),
  otherExpense('other_expense'),
  salary('salary', isIncome: true),
  otherIncome('other_income', isIncome: true);

  const TransactionCategory(this.key, {this.isIncome = false});

  final String key;

  /// De ingreso (si no, de gasto).
  final bool isIncome;

  static TransactionCategory? fromKey(String? key) =>
      values.where((TransactionCategory c) => c.key == key).firstOrNull;

  /// Las de ingreso o las de gasto, en el orden en que se muestran.
  static List<TransactionCategory> forIncome({required bool income}) =>
      <TransactionCategory>[
        for (final TransactionCategory c in values)
          if (c.isIncome == income) c,
      ];
}
