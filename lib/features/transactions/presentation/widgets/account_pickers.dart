import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/domain/services/bank_catalog.dart';
import 'package:nexo/features/transactions/presentation/helpers/bank_identity.dart';
import 'package:nexo/features/transactions/presentation/helpers/finance_helpers.dart';
import 'package:nexo/features/transactions/presentation/widgets/bank_mark.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/widgets/nexo_input.dart';

/// Bancos del catálogo para elegir con un toque; el que coincide con lo
/// escrito queda marcado. Una entidad que no está se escribe a mano y usa
/// la identidad genérica.
class BankPicker extends StatelessWidget {
  const BankPicker({
    super.key,
    required this.institution,
    required this.onPicked,
    this.enabled = true,
  });

  /// Lo escrito en el campo de la entidad.
  final String institution;
  final ValueChanged<String> onPicked;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final Bank? current = bankFromInstitution(institution);
    // Una sola fila que se desplaza: los bancos no empujan el resto del
    // formulario hacia abajo.
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: <Widget>[
          for (final Bank bank in Bank.values)
            Padding(
              padding: const EdgeInsetsDirectional.only(
                end: NexoSizes.gap * 0.8,
              ),
              child: ChoiceChip(
                avatar: BankMark(identity: bankIdentityOf(bank), size: 22),
                label: Text(bank.displayName),
                selected: bank == current,
                showCheckmark: false,
                onSelected: enabled ? (_) => onPicked(bank.displayName) : null,
              ),
            ),
        ],
      ),
    );
  }
}

/// Categoría de la cuenta (ordena las listas) y, en «otra», un nombre
/// propio opcional.
class AccountCategoryPicker extends StatelessWidget {
  const AccountCategoryPicker({
    super.key,
    required this.category,
    required this.labelController,
    required this.onChanged,
    this.enabled = true,
  });

  final AccountCategory category;
  final TextEditingController labelController;
  final ValueChanged<AccountCategory> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          l10n.accountCategoryLabel,
          style: NexoTypography.label.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: NexoSizes.gap * 0.8),
        Wrap(
          spacing: NexoSizes.gap * 0.8,
          runSpacing: NexoSizes.gap * 0.8,
          children: <Widget>[
            for (final AccountCategory value in AccountCategory.values)
              ChoiceChip(
                label: Text(accountCategoryName(l10n, value)),
                selected: value == category,
                onSelected: enabled ? (_) => onChanged(value) : null,
              ),
          ],
        ),
        const SizedBox(height: NexoSizes.gap * 0.8),
        Text(
          l10n.accountCategoryHelp,
          style: NexoTypography.label.copyWith(color: colors.textSecondary),
        ),
        if (category == AccountCategory.other) ...<Widget>[
          const SizedBox(height: NexoSizes.gap * 1.5),
          NexoInput(
            label: l10n.accountCategoryNameLabel,
            hint: l10n.accountCategoryNameHint,
            controller: labelController,
            enabled: enabled,
            textInputAction: TextInputAction.next,
            inputFormatters: <TextInputFormatter>[
              LengthLimitingTextInputFormatter(accountCategoryLabelMaxLength),
            ],
          ),
        ],
      ],
    );
  }
}
