import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nexo/features/goals/domain/entities/goal.dart';
import 'package:nexo/features/goals/presentation/providers/goals/goals_provider.dart';
import 'package:nexo/features/goals/presentation/widgets/goal_card.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/helpers/money_format.dart';
import 'package:nexo/shared/presentation/navigation/nexo_tab_header.dart';
import 'package:nexo/shared/presentation/navigation/routes.dart';
import 'package:nexo/shared/presentation/widgets/nexo_amount.dart';
import 'package:nexo/shared/presentation/widgets/nexo_app_bar.dart';
import 'package:nexo/shared/presentation/widgets/nexo_grouped_list.dart';
import 'package:nexo/shared/presentation/widgets/nexo_scaffold.dart';
import 'package:nexo/shared/presentation/widgets/nexo_status_views.dart';
import 'package:nexo/shared/presentation/widgets/nexo_summary_card.dart';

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
            icon: LucideIcons.plus,
            tooltip: l10n.goalAdd,
            onPressed: () => const GoalNewRoute().push<void>(context),
          ),
        );
    Future<void> refresh() =>
        ref.read(goalsControllerProvider.notifier).refresh();
    return switch (state) {
      AsyncValue<List<Goal>>(:final List<Goal> value?) => NexoScaffold(
        onRefresh: refresh,
        header: top,
        children: <Widget>[
          if (value.isNotEmpty) _GoalsSummary(goals: value),
          NexoGroupedList(
            children: <Widget>[
              if (value.isEmpty)
                NexoListRow(
                  title: l10n.goalsEmptyTitle,
                  subtitle: l10n.goalsEmptyMessage,
                  icon: LucideIcons.target,
                ),
              for (final Goal g in value)
                GoalCard(
                  goal: g,
                  onTap: () => GoalEditRoute(id: g.id).push<void>(context),
                ),
              NexoAddRow(
                label: l10n.goalAdd,
                onTap: () => const GoalNewRoute().push<void>(context),
              ),
            ],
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

/// Lo ahorrado en todas las metas frente a lo que suman, y lo que falta.
class _GoalsSummary extends StatelessWidget {
  const _GoalsSummary({required this.goals});

  final List<Goal> goals;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    Money sum(Iterable<Money> all) => all.fold(
      const Money.zero(currency: Currency.cop),
      (Money total, Money m) => total + m,
    );
    final Money saved = sum(goals.map((Goal g) => g.saved));
    final Money target = sum(goals.map((Goal g) => g.target));
    final Money missing = sum(goals.map((Goal g) => g.remaining));
    String money(Money m) =>
        formatMoney(money: m, locale: l10n.localeName, showDecimals: false);
    return NexoSummaryCard(
      label: l10n.planGoalsSaved,
      amount: NexoAmount(money: saved, showDecimals: false),
      suffix: l10n.planOf(money(target)),
      progress: target.isPositive ? saved.minor / target.minor : 0,
      progressColor: context.colors.success,
      helper: missing.isPositive
          ? l10n.goalMissing(money(missing))
          : l10n.goalAchieved,
    );
  }
}
