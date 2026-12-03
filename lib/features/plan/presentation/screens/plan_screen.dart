import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:nexo/features/budgets/presentation/screens/budgets_screen.dart';
import 'package:nexo/features/goals/presentation/screens/goals_screen.dart';
import 'package:nexo/features/loans/presentation/screens/loans_screen.dart';
import 'package:nexo/features/obligations/presentation/screens/obligations_screen.dart';
import 'package:nexo/shared/application/services/clock.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/navigation/nexo_tab_header.dart';
import 'package:nexo/shared/presentation/widgets/nexo_segmented.dart';

/// Secciones de la pestaña Plan.
enum PlanSection { budgets, obligations, goals, loans }

/// Pestaña Plan (NEXO 3): presupuestos, pagos fijos, metas y préstamos en
/// una sola pestaña, con un control segmentado para cambiar de sección.
/// Todas siguen el mismo esqueleto: un resumen, la lista agrupada y
/// «Añadir…» como última fila. La sección elegida se conserva al ir y
/// volver de otras pestañas.
class PlanScreen extends StatefulWidget {
  const PlanScreen({super.key});

  @override
  State<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends State<PlanScreen> {
  PlanSection _section = PlanSection.budgets;

  @override
  Widget build(BuildContext context) {
    final Widget header = _PlanHeader(
      section: _section,
      onSelected: (PlanSection section) => setState(() => _section = section),
    );
    return switch (_section) {
      PlanSection.budgets => BudgetsScreen(header: header),
      PlanSection.obligations => ObligationsScreen(header: header),
      PlanSection.goals => GoalsScreen(header: header),
      PlanSection.loans => LoansScreen(header: header),
    };
  }
}

/// Título «Plan» con el mes y los días que le quedan, y el segmentado.
class _PlanHeader extends ConsumerWidget {
  const _PlanHeader({required this.section, required this.onSelected});

  final PlanSection section;
  final ValueChanged<PlanSection> onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    final DateTime today = ref.watch(clockProvider)();
    final int left =
        DateUtils.getDaysInMonth(today.year, today.month) - today.day;
    final String month = toBeginningOfSentenceCase(
      DateFormat('MMMM', l10n.localeName).format(today),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        NexoTabHeader(
          title: l10n.tabPlan,
          action: Text(
            l10n.planMonthLeft(month, left),
            style: NexoTypography.helper.copyWith(color: colors.textSecondary),
          ),
        ),
        const SizedBox(height: NexoSizes.gap + 6),
        NexoSegmented<PlanSection>(
          dense: true,
          segments: <NexoSegment<PlanSection>>[
            NexoSegment<PlanSection>(
              value: PlanSection.budgets,
              label: l10n.budgetsTitle,
            ),
            NexoSegment<PlanSection>(
              value: PlanSection.obligations,
              label: l10n.planTabPayments,
            ),
            NexoSegment<PlanSection>(
              value: PlanSection.goals,
              label: l10n.tabGoals,
            ),
            NexoSegment<PlanSection>(
              value: PlanSection.loans,
              label: l10n.loansTitle,
            ),
          ],
          selected: section,
          onChanged: onSelected,
        ),
      ],
    );
  }
}
