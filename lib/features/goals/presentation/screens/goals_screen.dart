import 'package:feather_icons/feather_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nexo/features/goals/domain/entities/goal.dart';
import 'package:nexo/features/goals/presentation/providers/goals/goals_provider.dart';
import 'package:nexo/features/goals/presentation/widgets/goal_card.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/navigation/nexo_tab_header.dart';
import 'package:nexo/shared/presentation/navigation/routes.dart';
import 'package:nexo/shared/presentation/widgets/nexo_app_bar.dart';
import 'package:nexo/shared/presentation/widgets/nexo_button.dart';
import 'package:nexo/shared/presentation/widgets/nexo_empty_state.dart';
import 'package:nexo/shared/presentation/widgets/nexo_scaffold.dart';
import 'package:nexo/shared/presentation/widgets/nexo_status_views.dart';

/// Pestaña Metas: avance de cada meta, aportar o retirar y crear otras.
class GoalsScreen extends ConsumerWidget {
  const GoalsScreen({super.key, this.header});

  /// Encabezado de la pestaña Plan; sin él, el de la pestaña Metas.
  final Widget? header;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final AsyncValue<List<Goal>> state = ref.watch(goalsControllerProvider);
    final Widget top =
        header ??
        NexoTabHeader(
          title: l10n.tabGoals,
          action: NexoHeaderButton(
            icon: FeatherIcons.plus,
            tooltip: l10n.goalAdd,
            onPressed: () => const GoalNewRoute().push<void>(context),
          ),
        );
    Future<void> refresh() =>
        ref.read(goalsControllerProvider.notifier).refresh();
    return switch (state) {
      AsyncValue<List<Goal>>(:final List<Goal> value?) when value.isEmpty =>
        NexoScaffold(
          onRefresh: refresh,
          header: top,
          fill: NexoEmptyState(
            icon: FeatherIcons.target,
            title: l10n.goalsEmptyTitle,
            message: l10n.goalsEmptyMessage,
            action: NexoPrimaryButton(
              label: l10n.goalAdd,
              icon: FeatherIcons.plus,
              onPressed: () => const GoalNewRoute().push<void>(context),
            ),
          ),
        ),
      AsyncValue<List<Goal>>(:final List<Goal> value?) => NexoScaffold(
        onRefresh: refresh,
        header: top,
        children: <Widget>[
          for (final Goal g in value)
            GoalCard(
              goal: g,
              onTap: () => GoalEditRoute(id: g.id).push<void>(context),
            ),
        ],
      ),
      AsyncError<List<Goal>>() => NexoScaffold(
        header: top,
        fill: NexoErrorView(onRetry: refresh),
      ),
      _ => NexoScaffold(header: top, fill: const NexoLoadingView()),
    };
  }
}
