import 'package:feather_icons/feather_icons.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nexo/features/household/domain/failures/household_failures.dart';
import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/domain/entities/transaction.dart';
import 'package:nexo/features/transactions/domain/entities/transaction_category.dart';
import 'package:nexo/features/transactions/domain/failures/finance_failures.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/domain/failures/failure.dart';
import 'package:nexo/shared/presentation/helpers/failure_message.dart';

String categoryLabel(AppLocalizations l10n, TransactionCategory category) =>
    switch (category) {
      TransactionCategory.housing => l10n.categoryHousing,
      TransactionCategory.food => l10n.categoryFood,
      TransactionCategory.transport => l10n.categoryTransport,
      TransactionCategory.utilities => l10n.categoryUtilities,
      TransactionCategory.health => l10n.categoryHealth,
      TransactionCategory.education => l10n.categoryEducation,
      TransactionCategory.entertainment => l10n.categoryEntertainment,
      TransactionCategory.shopping => l10n.categoryShopping,
      TransactionCategory.restaurants => l10n.categoryRestaurants,
      TransactionCategory.subscriptions => l10n.categorySubscriptions,
      TransactionCategory.debt => l10n.categoryDebt,
      TransactionCategory.savings => l10n.categorySavings,
      TransactionCategory.investments => l10n.categoryInvestments,
      TransactionCategory.otherExpense => l10n.categoryOtherExpense,
      TransactionCategory.salary => l10n.categorySalary,
      TransactionCategory.otherIncome => l10n.categoryOtherIncome,
    };

IconData categoryIcon(TransactionCategory? category) => switch (category) {
  TransactionCategory.housing => FeatherIcons.home,
  TransactionCategory.food => FeatherIcons.shoppingCart,
  TransactionCategory.transport => FeatherIcons.truck,
  TransactionCategory.utilities => FeatherIcons.zap,
  TransactionCategory.health => FeatherIcons.heart,
  TransactionCategory.education => FeatherIcons.bookOpen,
  TransactionCategory.entertainment => FeatherIcons.film,
  TransactionCategory.shopping => FeatherIcons.shoppingBag,
  TransactionCategory.restaurants => FeatherIcons.coffee,
  TransactionCategory.subscriptions => FeatherIcons.tv,
  TransactionCategory.debt => FeatherIcons.creditCard,
  TransactionCategory.savings => FeatherIcons.target,
  TransactionCategory.investments => FeatherIcons.trendingUp,
  TransactionCategory.otherExpense => FeatherIcons.moreHorizontal,
  TransactionCategory.salary => FeatherIcons.briefcase,
  TransactionCategory.otherIncome => FeatherIcons.creditCard,
  null => FeatherIcons.helpCircle,
};

String accountKindLabel(AppLocalizations l10n, AccountKind kind) =>
    switch (kind) {
      AccountKind.savings => l10n.accountKindSavings,
      AccountKind.checking => l10n.accountKindChecking,
      AccountKind.cash => l10n.accountKindCash,
      AccountKind.creditCard => l10n.accountKindCreditCard,
      AccountKind.other => l10n.accountKindOther,
    };

/// Las cuentas por id, para encontrar la de cada movimiento.
Map<String, FinancialAccount> accountsById(List<FinancialAccount> accounts) =>
    <String, FinancialAccount>{
      for (final FinancialAccount a in accounts) a.id: a,
    };

/// Nombre de una categoría de cuenta.
String accountCategoryName(AppLocalizations l10n, AccountCategory category) =>
    switch (category) {
      AccountCategory.monthlyBudget => l10n.accountCategoryMonthlyBudget,
      AccountCategory.savings => l10n.accountCategorySavings,
      AccountCategory.other => l10n.accountCategoryOther,
    };

/// La categoría de una cuenta como se muestra: el nombre propio si es
/// «otra» y lo tiene.
String accountCategoryLabel(
  AppLocalizations l10n, {
  required FinancialAccount account,
}) =>
    account.category == AccountCategory.other &&
        account.categoryLabel.isNotEmpty
    ? account.categoryLabel
    : accountCategoryName(l10n, account.category);

IconData accountIcon(AccountKind kind) => switch (kind) {
  AccountKind.creditCard => FeatherIcons.creditCard,
  AccountKind.cash => FeatherIcons.dollarSign,
  _ => FeatherIcons.pocket,
};

String sourceLabel(AppLocalizations l10n, TransactionSource source) =>
    switch (source) {
      TransactionSource.manual => l10n.sourceManual,
      TransactionSource.statementImport => l10n.sourceStatement,
      TransactionSource.emailAlert => l10n.sourceEmail,
      TransactionSource.notification => l10n.sourceNotification,
      TransactionSource.openFinance => l10n.sourceOpenFinance,
    };

/// «Hoy», «Ayer» o la fecha completa.
String dayLabel(
  AppLocalizations l10n, {
  required DateTime day,
  required DateTime today,
}) {
  final DateTime d = DateTime(day.year, day.month, day.day);
  final DateTime t = DateTime(today.year, today.month, today.day);
  final int days = t.difference(d).inDays;
  if (days == 0) return l10n.dayToday;
  if (days == 1) return l10n.dayYesterday;
  final String format = d.year == t.year ? 'd MMMM' : 'd MMMM y';
  return DateFormat(format, l10n.localeName).format(d);
}

/// Mensaje para los fallos de finanzas y, si no, los comunes.
String financeFailureMessage(
  AppLocalizations l10n, {
  required Failure failure,
}) => switch (failure) {
  InvalidAmountFailure() => l10n.financeErrorAmount,
  InvalidDateFailure() => l10n.financeErrorDate,
  InvalidCategoryFailure() => l10n.financeErrorCategory,
  InvalidAccountNameFailure() => l10n.financeErrorAccountName,
  InvalidAccountCategoryFailure() => l10n.financeErrorAccountCategory,
  SameAccountFailure() => l10n.financeErrorSameAccount,
  InvalidDigitsFailure() => l10n.financeErrorDigits,
  DigitsInUseFailure() => l10n.financeErrorDigitsInUse,
  NotConvertibleFailure() => l10n.financeErrorNotConvertible,
  AccountNotFoundFailure() => l10n.financeErrorAccount,
  TransactionNotFoundFailure() => l10n.financeErrorTransaction,
  NotReversibleFailure() => l10n.financeErrorNotReversible,
  NotHouseholdMemberFailure() => l10n.householdErrorNotMember,
  _ => failureMessage(l10n: l10n, failure: failure, fallback: l10n.saveError),
};
