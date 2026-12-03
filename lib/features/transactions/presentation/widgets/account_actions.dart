import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/presentation/helpers/finance_helpers.dart';
import 'package:nexo/features/transactions/presentation/providers/finance/finance_provider.dart';
import 'package:nexo/features/transactions/presentation/widgets/home_finance.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/domain/failures/failure.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/navigation/routes.dart';
import 'package:nexo/shared/presentation/widgets/nexo_bottom_sheet.dart';
import 'package:nexo/shared/presentation/widgets/nexo_text_edit_sheet.dart';

/// Lo que se puede hacer con una cuenta, desde Inicio o desde Ajustes →
/// Cuentas: editar sus datos y su categoría, actualizar el saldo (o la
/// deuda), el cupo, los últimos 4 dígitos con los que la encuentran los
/// correos del banco, el 4x1000 y leer un extracto.
Future<void> showAccountActions(
  BuildContext context,
  WidgetRef ref, {
  required FinancialAccount account,
}) async {
  final AppLocalizations l10n = context.l10n;
  Widget option(_AccountOption value, IconData icon, String label) => Builder(
    builder: (BuildContext context) => ListTile(
      leading: Icon(icon),
      title: Text(label),
      onTap: () => Navigator.of(context).pop(value),
    ),
  );
  final _AccountOption? picked = await showNexoBottomSheet<_AccountOption>(
    context: context,
    title: account.name,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        option(_AccountOption.edit, LucideIcons.pencil, l10n.accountEdit),
        option(
          _AccountOption.balance,
          LucideIcons.refreshCw,
          account.isCreditCard ? l10n.debtUpdate : l10n.balanceUpdate,
        ),
        if (account.isCreditCard)
          option(
            _AccountOption.limit,
            LucideIcons.slidersVertical,
            l10n.creditLimitEdit,
          ),
        option(_AccountOption.digits, LucideIcons.hash, l10n.digitsEdit),
        if (!account.isCreditCard)
          option(
            _AccountOption.gmf,
            LucideIcons.percent,
            account.gmfExempt ? l10n.gmfUnmarkExempt : l10n.gmfMarkExempt,
          ),
        option(
          _AccountOption.statement,
          LucideIcons.upload,
          l10n.statementTitle,
        ),
      ],
    ),
  );
  if (picked == null || !context.mounted) return;
  switch (picked) {
    case _AccountOption.edit:
      await AccountEditRoute(id: account.id).push<void>(context);
    case _AccountOption.balance:
      await confirmAccountBalance(context, ref, account: account);
    case _AccountOption.limit:
      await editCreditLimit(context, ref, account: account);
    case _AccountOption.digits:
      await _editDigits(context, ref, account: account);
    case _AccountOption.statement:
      await StatementImportRoute(id: account.id).push<void>(context);
    case _AccountOption.gmf:
      final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
      final Result<void> result = await ref
          .read(financeControllerProvider.notifier)
          .setGmfExempt(accountId: account.id, exempt: !account.gmfExempt);
      messenger.showSnackBar(
        SnackBar(
          content: Text(switch (result) {
            Ok<void>() => account.gmfExempt ? l10n.gmfUnmarked : l10n.gmfMarked,
            Err<void>(:final Failure failure) => financeFailureMessage(
              l10n,
              failure: failure,
            ),
          }),
        ),
      );
  }
}

Future<void> _editDigits(
  BuildContext context,
  WidgetRef ref, {
  required FinancialAccount account,
}) async {
  final AppLocalizations l10n = context.l10n;
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  final bool saved = await showTextEditSheet(
    context: context,
    title: l10n.digitsTitle(account.name),
    label: l10n.digitsLabel,
    initialValue: account.matchDigits.join(', '),
    maxLength: 60,
    onSave: (String text) async {
      final Result<void> result = await ref
          .read(financeControllerProvider.notifier)
          .setAccountDigits(accountId: account.id, text: text);
      return switch (result) {
        Ok<void>() => null,
        Err<void>(:final Failure failure) => financeFailureMessage(
          l10n,
          failure: failure,
        ),
      };
    },
  );
  if (saved) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.digitsSaved)));
  }
}

enum _AccountOption { edit, balance, limit, digits, statement, gmf }
