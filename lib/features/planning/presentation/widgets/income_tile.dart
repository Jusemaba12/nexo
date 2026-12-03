import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nexo/features/obligations/domain/entities/obligation.dart';
import 'package:nexo/features/obligations/presentation/helpers/obligation_helpers.dart';
import 'package:nexo/features/planning/domain/entities/expected_income.dart';
import 'package:nexo/features/planning/presentation/helpers/planning_helpers.dart';
import 'package:nexo/features/planning/presentation/providers/planning/planning_provider.dart';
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

/// Un ingreso esperado con su próxima fecha. Si llegó un movimiento que se
/// parece, pregunta si es ese; si ya pasó la fecha, permite confirmarlo.
class IncomeTile extends ConsumerWidget {
  const IncomeTile({super.key, required this.income, this.onTap});

  final ExpectedIncome income;
  final VoidCallback? onTap;

  Future<void> _receive(
    BuildContext context,
    WidgetRef ref, {
    String? transactionId,
  }) async {
    final AppLocalizations l10n = context.l10n;
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final Result<void> result = await ref
        .read(planningControllerProvider.notifier)
        .receiveIncome(income: income, transactionId: transactionId);
    messenger.showSnackBar(
      SnackBar(
        content: Text(switch (result) {
          Ok<void>() => l10n.incomeReceived,
          Err<void>(:final Failure failure) => planningFailureMessage(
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
    final DateTime now = ref.watch(clockProvider)();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final ObligationSuggestion? suggestion = income.suggestion;
    String money(Money m) =>
        formatMoney(money: m, locale: l10n.localeName, showDecimals: false);
    final bool due = !income.nextDate.isAfter(today);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(NexoSizes.radiusList),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: NexoSizes.gap),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(LucideIcons.arrowDownLeft, color: colors.success),
                const SizedBox(width: NexoSizes.gap * 1.5),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        income.name,
                        style: NexoTypography.listRow.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                      Text(
                        <String>[
                          l10n.incomeNext(
                            DateFormat(
                              'd MMM y',
                              l10n.localeName,
                            ).format(income.nextDate),
                          ),
                          frequencyLabel(l10n, income.frequency),
                        ].join(' · '),
                        style: NexoTypography.label.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                NexoAmount(
                  money: income.amount,
                  size: NexoAmountSize.list,
                  showDecimals: false,
                ),
              ],
            ),
            if (suggestion != null) ...<Widget>[
              const SizedBox(height: NexoSizes.gap),
              Text(
                l10n.incomeSuggestion(
                  suggestion.description,
                  money(suggestion.amount),
                  DateFormat(
                    'd MMM',
                    l10n.localeName,
                  ).format(suggestion.occurredOn),
                ),
                style: NexoTypography.label.copyWith(
                  color: colors.textSecondary,
                ),
              ),
              TextButton.icon(
                onPressed: () => _receive(
                  context,
                  ref,
                  transactionId: suggestion.transactionId,
                ),
                icon: const Icon(LucideIcons.check, size: 18),
                label: Text(l10n.incomeConfirmSuggestion),
              ),
            ] else if (due)
              TextButton.icon(
                onPressed: () => _receive(context, ref),
                icon: const Icon(LucideIcons.check, size: 18),
                label: Text(l10n.incomeMarkReceived),
              ),
          ],
        ),
      ),
    );
  }
}
