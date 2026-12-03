import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nexo/features/goals/domain/entities/goal.dart';
import 'package:nexo/features/goals/presentation/helpers/goal_helpers.dart';
import 'package:nexo/features/goals/presentation/providers/goals/goals_provider.dart';
import 'package:nexo/features/transactions/presentation/widgets/money_sheet.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/domain/failures/failure.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/helpers/money_format.dart';
import 'package:nexo/shared/presentation/widgets/nexo_button.dart';
import 'package:nexo/shared/presentation/widgets/nexo_grouped_list.dart';
import 'package:nexo/shared/presentation/widgets/nexo_summary_card.dart';

/// Una meta en la lista de Metas (NEXO 3): el icono en caja, lo que falta
/// y para cuándo, lo ahorrado de la meta, la barra, el aporte mensual para
/// llegar a tiempo y los enlaces para aportar o retirar.
class GoalCard extends ConsumerWidget implements NexoIconLeading {
  const GoalCard({super.key, required this.goal, this.onTap});

  final Goal goal;
  final VoidCallback? onTap;

  Future<void> _move(
    BuildContext context,
    WidgetRef ref, {
    required bool withdraw,
  }) async {
    final AppLocalizations l10n = context.l10n;
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final bool saved = await showMoneySheet(
      context: context,
      title: withdraw
          ? l10n.goalWithdrawTitle(goal.name)
          : l10n.goalContributeTitle(goal.name),
      message: withdraw ? l10n.goalWithdrawMessage : l10n.goalContributeMessage,
      label: l10n.goalAmountLabel,
      onSave: (Money amount) async {
        final Result<void> result = await ref
            .read(goalsControllerProvider.notifier)
            .contribute(goal: goal, amount: amount, withdraw: withdraw);
        return switch (result) {
          Ok<void>() => null,
          Err<void>(:final Failure failure) => goalFailureMessage(
            l10n,
            failure: failure,
          ),
        };
      },
    );
    if (saved) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(withdraw ? l10n.goalWithdrawn : l10n.goalContributed),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    String money(Money m) =>
        formatMoney(money: m, locale: l10n.localeName, showDecimals: false);
    final DateTime? date = goal.targetDate;
    final Money? monthly = goal.monthlyNeeded;
    final String detail = goal.isAchieved
        ? l10n.goalAchieved
        : <String>[
            l10n.goalMissing(money(goal.remaining)),
            if (date != null)
              l10n.goalBy(DateFormat('MMM y', l10n.localeName).format(date)),
          ].join(' · ');
    final TextStyle small = NexoTypography.helper.copyWith(
      color: colors.textSecondary,
    );
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          NexoSizes.cardPadding,
          NexoSizes.gap,
          NexoSizes.cardPadding,
          NexoSizes.small,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                NexoIconBox(
                  icon: goalKindIcon(goal.kind),
                  color: goal.isAchieved ? colors.success : null,
                  background: goal.isAchieved
                      ? colors.success.withValues(alpha: 0.14)
                      : null,
                ),
                const SizedBox(width: NexoSizes.gap),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        goal.name,
                        style: NexoTypography.listRow.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colors.textPrimary,
                        ),
                      ),
                      Text(
                        detail,
                        style: small.copyWith(
                          color: goal.isAchieved ? colors.success : null,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: NexoSizes.small),
                Text(
                  l10n.budgetSpentOf(money(goal.saved), money(goal.target)),
                  style: small,
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsetsDirectional.only(
                start: NexoIconBox.size + NexoSizes.gap,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const SizedBox(height: NexoSizes.small),
                  Semantics(
                    label: l10n.goalProgress((goal.progress * 100).round()),
                    child: NexoProgressBar(
                      value: goal.progress,
                      color: colors.success,
                      height: 4,
                    ),
                  ),
                  if (monthly != null && !goal.isAchieved) ...<Widget>[
                    const SizedBox(height: NexoSizes.small),
                    Text(
                      l10n.goalMonthly(money(monthly)),
                      style: small.copyWith(color: colors.textPrimary),
                    ),
                  ],
                  Wrap(
                    spacing: NexoSizes.tight,
                    children: <Widget>[
                      NexoLinkButton(
                        label: l10n.goalContribute,
                        icon: LucideIcons.plus,
                        onPressed: () => _move(context, ref, withdraw: false),
                      ),
                      if (goal.saved.isPositive)
                        NexoLinkButton(
                          label: l10n.goalWithdraw,
                          onPressed: () => _move(context, ref, withdraw: true),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
