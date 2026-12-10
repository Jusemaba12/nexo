import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/domain/entities/transaction.dart';
import 'package:nexo/features/transactions/presentation/helpers/bank_identity.dart';
import 'package:nexo/features/transactions/presentation/helpers/finance_helpers.dart';
import 'package:nexo/features/transactions/presentation/widgets/bank_mark.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/widgets/nexo_amount.dart';
import 'package:nexo/shared/presentation/widgets/nexo_grouped_list.dart';

/// Fila de un movimiento en una lista agrupada (NEXO 3): el icono de la
/// categoría en caja (verde suave si es un ingreso), el comercio o la
/// descripción, la hora (si se sabe), la categoría con la cuenta y el
/// importe con signo. Los anulados se ven atenuados y lo dicen debajo. Un
/// movimiento dividido (ADR-026) muestra el [total] y en cuántas cuentas.
class TransactionRow extends StatelessWidget {
  const TransactionRow({
    super.key,
    required this.transaction,
    this.account,
    this.onTap,
    this.total,
    this.accounts = 1,
  });

  final Transaction transaction;

  /// Cuenta del movimiento; nula si no se encuentra.
  final FinancialAccount? account;
  final VoidCallback? onTap;

  /// Total de un movimiento dividido; nulo, el del movimiento.
  final Money? total;

  /// En cuántas cuentas se dividió.
  final int accounts;

  static const double _tint = 0.14;
  static const double _badge = 16;
  static const double _reversedOpacity = 0.55;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    final Transaction t = transaction;
    final bool reversed = t.isReversed;
    final String? loanKind = switch (t.type) {
      TransactionType.loanDisbursement => l10n.transactionKindLoanOut,
      TransactionType.loanRepayment => l10n.transactionKindLoanIn,
      _ => null,
    };
    final String kind =
        loanKind ??
        (t.isTransfer
            ? l10n.transactionKindTransfer
            : t.category == null
            ? l10n.categoryNone
            : categoryLabel(l10n, t.category!));
    final bool titled = t.description.isNotEmpty;
    final String title = titled
        ? t.description
        : (t.category == null && !t.isTransfer && loanKind == null
              ? l10n.transactionNoDescription
              : kind);
    final FinancialAccount? account = accounts > 1 ? null : this.account;
    final DateTime? time = t.time;
    // Sin descripción, el título ya es la categoría: debajo va solo la
    // cuenta.
    final List<String> parts = <String>[
      if (time != null) DateFormat.jm(l10n.localeName).format(time),
      if (reversed) l10n.transactionReversed else if (titled) kind,
      if (accounts > 1) l10n.splitAccounts(accounts) else ?account?.name,
    ];
    final Money amount = total ?? t.amount;
    final bool income =
        !t.isTransfer &&
        !t.isLoan &&
        t.direction == TransactionDirection.incoming;
    return Opacity(
      opacity: reversed ? _reversedOpacity : 1,
      child: NexoListRow(
        title: title,
        subtitle: parts.isEmpty ? null : parts.join(' · '),
        icon: t.isLoan
            ? LucideIcons.users
            : t.isTransfer
            ? LucideIcons.repeat
            : categoryIcon(t.category),
        iconColor: income ? colors.success : null,
        iconBackground: income ? colors.success.withValues(alpha: _tint) : null,
        // De qué cuenta salió (o a cuál entró) sin abrir el movimiento: la
        // marca de su banco sobre el icono; el nombre va en el subtítulo.
        iconBadge: account == null
            ? null
            : DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: colors.surface, width: 2),
                ),
                child: BankMark(
                  identity: accountIdentity(account: account, colors: colors),
                  size: _badge,
                ),
              ),
        onTap: onTap,
        trailing: NexoAmount(
          money: t.direction == TransactionDirection.incoming
              ? amount
              : -amount,
          size: NexoAmountSize.list,
          signed: true,
          // Una transferencia o un préstamo no es ingreso ni gasto: sin
          // color.
          colorBySign: !reversed && !t.isTransfer && !t.isLoan,
          showDecimals: false,
        ),
      ),
    );
  }
}
