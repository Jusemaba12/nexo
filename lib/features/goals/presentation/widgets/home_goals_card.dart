import 'package:feather_icons/feather_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nexo/features/goals/domain/entities/goal.dart';
import 'package:nexo/features/goals/presentation/providers/goals/goals_provider.dart';
import 'package:nexo/features/goals/presentation/widgets/goal_card.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/navigation/routes.dart';
import 'package:nexo/shared/presentation/widgets/nexo_card.dart';

/// Inicio, «Metas» (§6.1): el avance de las dos que vencen antes.
class HomeGoalsCard extends ConsumerWidget {
  const HomeGoalsCard({super.key});

  static const int _shown = 2;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    final List<Goal> goals = <Goal>[
      for (final Goal g in ref.watch(goalsControllerProvider).value ?? <Goal>[])
        if (!g.isAchieved) g,
    ];
    if (goals.isEmpty) return const SizedBox.shrink();
    return NexoCard(
      onTap: () => const GoalsRoute().go(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  l10n.tabGoals,
                  style: NexoTypography.cardTitle.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
              ),
              Icon(FeatherIcons.chevronRight, color: colors.textSecondary),
            ],
          ),
          for (final Goal g in goals.take(_shown))
            GoalCard(goal: g, compact: true),
        ],
      ),
    );
  }
}
