import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nexo/features/obligations/domain/entities/obligation.dart';
import 'package:nexo/features/obligations/presentation/helpers/obligation_helpers.dart';
import 'package:nexo/features/obligations/presentation/providers/obligations/obligations_provider.dart';
import 'package:nexo/features/transactions/presentation/helpers/finance_helpers.dart';
import 'package:nexo/shared/application/services/clock.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/domain/failures/failure.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/helpers/money_format.dart';
import 'package:nexo/shared/presentation/widgets/nexo_amount.dart';
import 'package:nexo/shared/presentation/widgets/nexo_grouped_list.dart';

/// Una obligación con su próximo vencimiento. Si NEXO encontró un
/// movimiento que parece el pago, pregunta; si no, permite confirmarlo a
/// mano. Nada queda pagado sin que el hogar lo diga (§6.5).
class ObligationTile extends ConsumerWidget implements NexoIconLeading {
  const ObligationTile({
    super.key,
    required this.obligation,
    this.onTap,
    this.showActions = true,
  });

  final Obligation obligation;
  final VoidCallback? onTap;
  final bool showActions;

  Future<void> _pay(
    BuildContext context,
    WidgetRef ref, {
    String? transactionId,
  }) async {
    final AppLocalizations l10n = context.l10n;
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    if (transactionId == null) {
      final bool? confirmed = await showDialog<bool>(
        context: context,
        builder: (BuildContext context) => AlertDialog(
          title: Text(l10n.obligationPayTitle(obligation.name)),
          content: Text(l10n.obligationPayMessage),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.obligationMarkPaid),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
    }
    final Result<void> result = await ref
        .read(obligationsControllerProvider.notifier)
        .pay(obligation: obligation, transactionId: transactionId);
    messenger.showSnackBar(
      SnackBar(
        content: Text(switch (result) {
          Ok<void>() => l10n.obligationPaid,
          Err<void>(:final Failure failure) => obligationFailureMessage(
            l10n,
            failure: failure,
          ),
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    final DateTime today = ref.watch(clockProvider)();
    final ObligationStatus status = obligation.status(today: today);
    final ObligationSuggestion? suggestion = obligation.suggestion;
    String money(Money m) =>
        formatMoney(money: m, locale: l10n.localeName, showDecimals: false);
    final Color tone = statusColor(colors, status: status);
    final bool alert = status != ObligationStatus.upcoming;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: NexoSizes.cardPadding,
          vertical: NexoSizes.gap,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                NexoIconBox(
                  icon: categoryIcon(obligation.category),
                  color: alert ? tone : null,
                  background: alert ? tone.withValues(alpha: 0.14) : null,
                ),
                const SizedBox(width: NexoSizes.gap),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        obligation.name,
                        style: NexoTypography.listRow.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colors.textPrimary,
                        ),
                      ),
                      Text(
                        <String>[
                          dueLabel(l10n, obligation: obligation, today: today),
                          frequencyLabel(l10n, obligation.frequency),
                        ].join(' · '),
                        style: NexoTypography.helper.copyWith(color: tone),
                      ),
                    ],
                  ),
                ),
                NexoAmount(
                  money: obligation.amount,
                  size: NexoAmountSize.list,
                  showDecimals: false,
                ),
              ],
            ),
            if (showActions && suggestion != null) ...<Widget>[
              const SizedBox(height: NexoSizes.small),
              Text(
                l10n.obligationSuggestion(
                  suggestion.description,
                  money(suggestion.amount),
                  DateFormat(
                    'd MMM',
                    l10n.localeName,
                  ).format(suggestion.occurredOn),
                ),
                style: NexoTypography.helper.copyWith(
                  color: colors.textSecondary,
                ),
              ),
              Wrap(
                spacing: NexoSizes.gap,
                children: <Widget>[
                  TextButton.icon(
                    onPressed: () => _pay(
                      context,
                      ref,
                      transactionId: suggestion.transactionId,
                    ),
                    icon: const Icon(LucideIcons.check, size: 18),
                    label: Text(l10n.obligationConfirmSuggestion),
                  ),
                  TextButton(
                    onPressed: () => _pay(context, ref),
                    child: Text(l10n.obligationMarkPaid),
                  ),
                ],
              ),
            ] else if (showActions && status != ObligationStatus.upcoming)
              TextButton.icon(
                onPressed: () => _pay(context, ref),
                icon: const Icon(LucideIcons.check, size: 18),
                label: Text(l10n.obligationMarkPaid),
              ),
          ],
        ),
      ),
    );
  }
}
