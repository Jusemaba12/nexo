import 'package:feather_icons/feather_icons.dart';
import 'package:flutter/material.dart';
import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/presentation/helpers/bank_identity.dart';
import 'package:nexo/features/transactions/presentation/helpers/finance_helpers.dart';
import 'package:nexo/features/transactions/presentation/widgets/bank_mark.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/widgets/nexo_card.dart';

/// Elegir una cuenta del hogar, con la marca de su banco.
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

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    return DropdownButtonFormField<String>(
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: <DropdownMenuItem<String>>[
        for (final FinancialAccount a in accounts)
          DropdownMenuItem<String>(
            value: a.id,
            child: Row(
              children: <Widget>[
                BankMark(
                  identity: accountIdentity(account: a, colors: context.colors),
                  size: NexoSizes.blockGap + NexoSizes.tight,
                ),
                const SizedBox(width: NexoSizes.gap),
                Expanded(
                  child: Text(
                    a.institution.isEmpty
                        ? a.name
                        : '${a.name} · ${a.institution}',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
      ],
      validator: (String? v) => v == null ? l10n.loanErrorPickAccount : null,
      onChanged: enabled
          ? (String? id) {
              if (id != null) onChanged(id);
            }
          : null,
    );
  }
}

/// Fila para elegir una fecha (con «Quitar» si es opcional).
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
    final DateTime? date = value;
    return NexoCard(
      padding: EdgeInsets.zero,
      child: ListTile(
        leading: const Icon(FeatherIcons.calendar),
        title: Text(label),
        subtitle: Text(
          date == null
              ? (emptyText ?? '')
              : dayLabel(l10n, day: date, today: today),
        ),
        trailing: date != null && onClear != null
            ? IconButton(
                icon: const Icon(FeatherIcons.x),
                tooltip: l10n.loanDueClear,
                onPressed: onClear,
              )
            : const Icon(FeatherIcons.chevronRight),
        onTap: onTap,
      ),
    );
  }
}
