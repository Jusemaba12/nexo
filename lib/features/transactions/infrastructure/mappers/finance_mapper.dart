import 'package:nexo/features/household/domain/failures/household_failures.dart';
import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/domain/entities/financial_snapshot.dart';
import 'package:nexo/features/transactions/domain/entities/transaction.dart';
import 'package:nexo/features/transactions/domain/entities/transaction_category.dart';
import 'package:nexo/features/transactions/domain/failures/finance_failures.dart';
import 'package:nexo/shared/domain/failures/failure.dart';
import 'package:nexo/shared/domain/money.dart';

Money _cop(Object? cents) =>
    Money(minor: (cents as num?)?.toInt() ?? 0, currency: Currency.cop);

DateTime _date(Object? value) => DateTime.parse(value! as String);

/// Fecha sin hora (`2026-11-06`) como día local.
DateTime _day(Object? value) {
  final DateTime parsed = DateTime.parse(value! as String);
  return DateTime(parsed.year, parsed.month, parsed.day);
}

const Map<String, AccountKind> _kinds = <String, AccountKind>{
  'savings': AccountKind.savings,
  'checking': AccountKind.checking,
  'cash': AccountKind.cash,
  'credit_card': AccountKind.creditCard,
  'other': AccountKind.other,
};

/// Clave de la base de datos para [kind].
String accountKindKey(AccountKind kind) => _kinds.entries
    .firstWhere((MapEntry<String, AccountKind> e) => e.value == kind)
    .key;

/// Respuesta de `financial_snapshot`.
FinancialSnapshot snapshotFromJson(Map<String, dynamic> json) =>
    FinancialSnapshot(
      today: _day(json['today']),
      monthStart: _day(json['month_start']),
      accounts: <FinancialAccount>[
        for (final Object? a in json['accounts'] as List<Object?>)
          _accountFromJson(a! as Map<String, dynamic>),
      ],
      total: _cop(json['total_cents']),
      available: _cop(json['available_cents'] ?? json['total_cents']),
      creditDebt: _cop(json['credit_debt_cents']),
      income: _cop(json['income_cents']),
      expense: _cop(json['expense_cents']),
      previousIncome: _cop(json['previous_income_cents']),
      previousExpense: _cop(json['previous_expense_cents']),
      expenseByCategory: <CategorySpend>[
        for (final Object? e in json['expense_by_category'] as List<Object?>)
          ?_categorySpend(e! as Map<String, dynamic>),
      ],
    );

CategorySpend? _categorySpend(Map<String, dynamic> json) {
  final TransactionCategory? category = TransactionCategory.fromKey(
    json['category'] as String?,
  );
  return category == null
      ? null
      : (category: category, amount: _cop(json['cents']));
}

FinancialAccount _accountFromJson(Map<String, dynamic> json) =>
    FinancialAccount(
      id: json['id'] as String,
      name: json['name'] as String,
      institution: json['institution'] as String? ?? '',
      kind: _kinds[json['kind']] ?? AccountKind.other,
      balance: _cop(json['balance_cents']),
      confirmedBalance: json['confirmed_cents'] == null
          ? null
          : _cop(json['confirmed_cents']),
      confirmedAt: json['confirmed_at'] == null
          ? null
          : _date(json['confirmed_at']),
      matchDigits: <String>[
        for (final Object? d
            in json['match_digits'] as List<Object?>? ?? const <Object?>[])
          d! as String,
      ],
      gmfExempt: json['gmf_exempt'] as bool? ?? false,
      category: AccountCategory.fromKey(json['category'] as String?),
      categoryLabel: json['category_label'] as String? ?? '',
      creditLimit: json['credit_limit_cents'] == null
          ? null
          : _cop(json['credit_limit_cents']),
    );

/// Fila de `household_transactions`.
Transaction transactionFromJson(Map<String, dynamic> json) => Transaction(
  id: json['id'] as String,
  accountId: json['account_id'] as String,
  source: switch (json['source']) {
    'statement_import' => TransactionSource.statementImport,
    'email_alert' => TransactionSource.emailAlert,
    'notification' => TransactionSource.notification,
    'open_finance' => TransactionSource.openFinance,
    _ => TransactionSource.manual,
  },
  description: json['description'] as String? ?? '',
  merchant: json['merchant'] as String? ?? '',
  amount: _cop(json['amount_cents']),
  type: switch (json['type']) {
    'income' => TransactionType.income,
    'transfer' => TransactionType.transfer,
    'refund' => TransactionType.refund,
    'adjustment' => TransactionType.adjustment,
    'loan_disbursement' => TransactionType.loanDisbursement,
    'loan_repayment' => TransactionType.loanRepayment,
    _ => TransactionType.expense,
  },
  direction: json['direction'] == 'in'
      ? TransactionDirection.incoming
      : TransactionDirection.outgoing,
  occurredOn: _day(json['occurred_on']),
  status: switch (json['status']) {
    'pending' => TransactionStatus.pending,
    'reversed' => TransactionStatus.reversed,
    'cancelled' => TransactionStatus.cancelled,
    _ => TransactionStatus.posted,
  },
  category: TransactionCategory.fromKey(json['category'] as String?),
  classification: switch (json['classification']) {
    'rule' => Classification.rule,
    'history' => Classification.history,
    'user' => Classification.user,
    'ai' => Classification.ai,
    _ => Classification.unclassified,
  },
  note: json['note'] as String? ?? '',
  createdAt: _date(json['created_at']),
  transferId: json['transfer_id'] as String?,
  occurredAt: json['occurred_at'] == null ? null : _date(json['occurred_at']),
  splitId: json['split_id'] as String?,
);

/// Las funciones financieras lanzan el motivo como mensaje; nulo si es otro
/// error.
Failure? financeFailureFromMessage(String message) => switch (message) {
  'invalid_amount' => const InvalidAmountFailure(),
  'invalid_date' => const InvalidDateFailure(),
  'invalid_category' => const InvalidCategoryFailure(),
  'invalid_name' => const InvalidAccountNameFailure(),
  'invalid_account_category' => const InvalidAccountCategoryFailure(),
  'account_not_found' => const AccountNotFoundFailure(),
  'loan_movement' => const LoanMovementFailure(),
  'has_distribution' => const HasDistributionFailure(),
  'has_later_payment' => const HasLaterPaymentFailure(),
  'not_splittable' => const NotSplittableFailure(),
  'amount_mismatch' => const SplitMismatchFailure(),
  'invalid_parts' => const InvalidPartsFailure(),
  'split_locked' => const SplitLockedFailure(),
  'transaction_not_found' => const TransactionNotFoundFailure(),
  'not_reversible' => const NotReversibleFailure(),
  'not_editable' => const NotEditableFailure(),
  'imported_locked' => const ImportedLockedFailure(),
  'linked_movement' => const LinkedMovementFailure(),
  'same_account' => const SameAccountFailure(),
  'invalid_digits' => const InvalidDigitsFailure(),
  'digits_in_use' => const DigitsInUseFailure(),
  'not_convertible' => const NotConvertibleFailure(),
  'not_a_member' => const NotHouseholdMemberFailure(),
  _ => null,
};

/// Fecha sin hora para la base de datos.
String dateKey(DateTime day) =>
    '${day.year.toString().padLeft(4, '0')}-'
    '${day.month.toString().padLeft(2, '0')}-'
    '${day.day.toString().padLeft(2, '0')}';
