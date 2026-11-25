import 'package:feather_icons/feather_icons.dart';
import 'package:flutter/material.dart';
import 'package:nexo/features/budgets/presentation/screens/budgets_screen.dart';
import 'package:nexo/features/goals/presentation/screens/goals_screen.dart';
import 'package:nexo/features/loans/presentation/screens/loans_screen.dart';
import 'package:nexo/features/obligations/presentation/screens/obligations_screen.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/navigation/nexo_tab_header.dart';
import 'package:nexo/shared/presentation/navigation/routes.dart';
import 'package:nexo/shared/presentation/widgets/nexo_app_bar.dart';
import 'package:nexo/shared/presentation/widgets/nexo_choice_pill.dart';

/// Secciones de la pestaña Plan.
enum PlanSection { budgets, obligations, goals, loans }

/// Pestaña Plan (NEXO 2.0): presupuestos, pagos fijos, metas y préstamos
/// en una sola pestaña, con píldoras para cambiar de sección. Cada sección
/// es su pantalla de siempre con el encabezado de Plan; la sección elegida
/// se conserva al ir y volver de otras pestañas.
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

/// Título «Plan», la acción de añadir de la sección y las píldoras.
class _PlanHeader extends StatelessWidget {
  const _PlanHeader({required this.section, required this.onSelected});

  final PlanSection section;
  final ValueChanged<PlanSection> onSelected;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final Widget? action = switch (section) {
      // Presupuestos lleva su botón de añadir al final de la lista.
      PlanSection.budgets => null,
      PlanSection.obligations => NexoHeaderButton(
        icon: FeatherIcons.plus,
        tooltip: l10n.obligationAdd,
        onPressed: () => const ObligationNewRoute().push<void>(context),
      ),
      PlanSection.goals => NexoHeaderButton(
        icon: FeatherIcons.plus,
        tooltip: l10n.goalAdd,
        onPressed: () => const GoalNewRoute().push<void>(context),
      ),
      PlanSection.loans => NexoHeaderButton(
        icon: FeatherIcons.plus,
        tooltip: l10n.loansAdd,
        onPressed: () => const LoanNewRoute().push<void>(context),
      ),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        NexoTabHeader(title: l10n.tabPlan, action: action),
        const SizedBox(height: NexoSizes.gap * 1.5),
        NexoChoiceRow(
          children: <Widget>[
            for (final (PlanSection value, String label)
                in <(PlanSection, String)>[
                  (PlanSection.budgets, l10n.budgetsTitle),
                  (PlanSection.obligations, l10n.obligationsTitle),
                  (PlanSection.goals, l10n.tabGoals),
                  (PlanSection.loans, l10n.loansTitle),
                ])
              NexoChoicePill(
                label: label,
                selected: section == value,
                onTap: () => onSelected(value),
              ),
          ],
        ),
      ],
    );
  }
}
