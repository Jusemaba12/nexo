import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/presentation/helpers/bank_identity.dart';
import 'package:nexo/features/transactions/presentation/helpers/finance_helpers.dart';
import 'package:nexo/features/transactions/presentation/widgets/bank_mark.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/widgets/nexo_form.dart';

/// Fila de formulario (NEXO 3) para elegir una cuenta del hogar, con la
/// marca de su banco; tocarla abre la lista de cuentas.
class LoanAccountField extends StatelessWidget {
  const LoanAccountField({
    super.key,
    required this.label,
    required this.accounts,
    required this.value,
    required this.onChanged,
    this.enabled = true,
  });

  final String label;
  final List<FinancialAccount> accounts;
  final String? value;
  final ValueChanged<String> onChanged;
  final bool enabled;

  static const double _mark = 22;

  Future<void> _pick(BuildContext context) async {
    final ({String value})? picked = await showNexoPicker<String>(
      context,
      title: label,
      selected: value ?? '',
      options: <NexoPickerOption<String>>[
        for (final FinancialAccount a in accounts)
          (
            value: a.id,
            label: a.name,
            subtitle: a.institution.isEmpty ? null : a.institution,
            icon: accountIcon(a.kind),
          ),
      ],
    );
    if (picked != null) onChanged(picked.value);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    final FinancialAccount? account = accounts
        .where((FinancialAccount a) => a.id == value)
        .firstOrNull;
    return NexoFormValueRow(
      label: label,
      leading: account == null
          ? null
          : BankMark(
              identity: accountIdentity(account: account, colors: colors),
              size: _mark,
            ),
      value: account?.name ?? l10n.loanErrorPickAccount,
      placeholder: account == null,
      onTap: enabled ? () => _pick(context) : null,
    );
  }
}

/// Fila de formulario (NEXO 3) para elegir una fecha, con una x para
/// quitarla si es opcional ([onClear]).
class LoanDateTile extends StatelessWidget {
  const LoanDateTile({
    super.key,
    required this.label,
    required this.value,
    required this.today,
    required this.onTap,
    this.onClear,
    this.emptyText,
  });

  final String label;
  final DateTime? value;
  final DateTime today;
  final VoidCallback? onTap;
  final VoidCallback? onClear;
  final String? emptyText;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    final DateTime? date = value;
    return NexoFormValueRow(
      label: label,
      value: date == null
          ? (emptyText ?? '')
          : dayLabel(l10n, day: date, today: today),
      placeholder: date == null,
      onTap: onTap,
      trailing: date != null && onClear != null
          ? IconButton(
              icon: Icon(
                LucideIcons.x,
                size: NexoSizes.iconSmall,
                color: colors.textSecondary,
              ),
              tooltip: l10n.loanDueClear,
              onPressed: onClear,
            )
          : null,
    );
  }
}
