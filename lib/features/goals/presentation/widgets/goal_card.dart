import 'package:feather_icons/feather_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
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
import 'package:nexo/shared/presentation/widgets/nexo_card.dart';

/// Una meta con su avance, lo que falta y el aporte mensual para llegar a
/// tiempo. [compact] es la versión de Inicio (sin botones).
class GoalCard extends ConsumerWidget {
  const GoalCard({
    super.key,
    required this.goal,
    this.onTap,
    this.compact = false,
  });

  final Goal goal;
  final VoidCallback? onTap;
  final bool compact;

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
    final Widget content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Icon(goalKindIcon(goal.kind), color: colors.textSecondary),
            const SizedBox(width: NexoSizes.gap),
            Expanded(
              child: Text(
                goal.name,
                style: NexoTypography.listRow.copyWith(
                  color: colors.textPrimary,
                ),
              ),
            ),
            Text(
              l10n.budgetSpentOf(money(goal.saved), money(goal.target)),
              style: NexoTypography.label.copyWith(color: colors.textSecondary),
            ),
          ],
        ),
        const SizedBox(height: NexoSizes.gap / 2),
        Semantics(
          label: l10n.goalProgress((goal.progress * 100).round()),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(NexoSizes.radiusBar),
            child: LinearProgressIndicator(
              value: goal.progress,
              minHeight: 8,
              color: colors.success,
              backgroundColor: colors.surfaceElevated,
            ),
          ),
        ),
        const SizedBox(height: NexoSizes.gap / 2),
        Text(
          detail,
          style: NexoTypography.label.copyWith(
            color: goal.isAchieved ? colors.success : colors.textSecondary,
          ),
        ),
        if (monthly != null && !goal.isAchieved)
          Text(
            l10n.goalMonthly(money(monthly)),
            style: NexoTypography.label.copyWith(color: colors.textPrimary),
          ),
        if (!compact)
          Wrap(
            spacing: NexoSizes.gap,
            children: <Widget>[
              TextButton.icon(
                onPressed: () => _move(context, ref, withdraw: false),
                icon: const Icon(FeatherIcons.plus, size: 18),
                label: Text(l10n.goalContribute),
              ),
              if (goal.saved.isPositive)
                TextButton(
                  onPressed: () => _move(context, ref, withdraw: true),
                  child: Text(l10n.goalWithdraw),
                ),
            ],
          ),
      ],
    );
    return compact
        ? InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: NexoSizes.gap),
              child: content,
            ),
          )
        : NexoCard(onTap: onTap, child: content);
  }
}
