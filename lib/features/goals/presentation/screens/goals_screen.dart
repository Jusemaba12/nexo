import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nexo/features/goals/domain/entities/goal.dart';
import 'package:nexo/features/goals/presentation/providers/goals/goals_provider.dart';
import 'package:nexo/features/goals/presentation/widgets/goal_card.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/navigation/nexo_drawer.dart';
import 'package:nexo/shared/presentation/navigation/routes.dart';
import 'package:nexo/shared/presentation/widgets/nexo_app_bar.dart';
import 'package:nexo/shared/presentation/widgets/nexo_button.dart';
import 'package:nexo/shared/presentation/widgets/nexo_empty_state.dart';
import 'package:nexo/shared/presentation/widgets/nexo_scaffold.dart';
import 'package:nexo/shared/presentation/widgets/nexo_screen_header.dart';
import 'package:nexo/shared/presentation/widgets/nexo_status_views.dart';

/// Pestaña Metas: avance de cada meta, aportar o retirar y crear otras.
class GoalsScreen extends ConsumerWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final AsyncValue<List<Goal>> state = ref.watch(goalsControllerProvider);
    final Widget header = Row(
      children: <Widget>[
        const NexoMenuButton(),
        Expanded(child: NexoScreenHeader(title: l10n.tabGoals)),
        NexoHeaderButton(
          icon: Icons.add_rounded,
          tooltip: l10n.goalAdd,
          onPressed: () => const GoalNewRoute().push<void>(context),
        ),
      ],
    );
    Future<void> refresh() =>
        ref.read(goalsControllerProvider.notifier).refresh();
    return switch (state) {
      AsyncValue<List<Goal>>(:final List<Goal> value?) when value.isEmpty =>
        NexoScaffold(
          onRefresh: refresh,
          header: header,
          fill: NexoEmptyState(
            icon: Icons.flag_rounded,
            title: l10n.goalsEmptyTitle,
            message: l10n.goalsEmptyMessage,
            action: NexoPrimaryButton(
              label: l10n.goalAdd,
              icon: Icons.add_rounded,
              onPressed: () => const GoalNewRoute().push<void>(context),
            ),
          ),
        ),
      AsyncValue<List<Goal>>(:final List<Goal> value?) => NexoScaffold(
        onRefresh: refresh,
        header: header,
        children: <Widget>[
          for (final Goal g in value)
            GoalCard(
              goal: g,
              onTap: () => GoalEditRoute(id: g.id).push<void>(context),
            ),
        ],
      ),
      AsyncError<List<Goal>>() => NexoScaffold(
        header: header,
        fill: NexoErrorView(onRetry: refresh),
      ),
      _ => NexoScaffold(header: header, fill: const NexoLoadingView()),
    };
  }
}
