import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nexo/features/intelligence/presentation/helpers/month_analysis.dart';
import 'package:nexo/features/intelligence/presentation/widgets/analysis_accounts_card.dart';
import 'package:nexo/features/intelligence/presentation/widgets/analysis_month_card.dart';
import 'package:nexo/features/planning/presentation/providers/planning/planning_provider.dart';
import 'package:nexo/features/planning/presentation/widgets/home_distribution_card.dart';
import 'package:nexo/features/planning/presentation/widgets/projection_summary_card.dart';
import 'package:nexo/features/transactions/domain/services/transaction_filter.dart';
import 'package:nexo/features/transactions/presentation/helpers/finance_helpers.dart';
import 'package:nexo/features/transactions/presentation/providers/finance/finance_provider.dart';
import 'package:nexo/features/transactions/presentation/providers/finance/finance_state.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/navigation/nexo_tab_header.dart';
import 'package:nexo/shared/presentation/navigation/routes.dart';
import 'package:nexo/shared/presentation/widgets/nexo_grouped_list.dart';
import 'package:nexo/shared/presentation/widgets/nexo_month_picker.dart';
import 'package:nexo/shared/presentation/widgets/nexo_scaffold.dart';

/// Análisis (NEXO 3): el mes elegido con lo que entró, salió y quedó y en
/// qué se fue; el reparto pendiente si lo hay; los próximos 30 días con su
/// gráfica; y las herramientas: el simulador de compras y el chat con
/// NEXO, que todavía no llega.
class IntelligenceScreen extends ConsumerStatefulWidget {
  const IntelligenceScreen({super.key});

  @override
  ConsumerState<IntelligenceScreen> createState() => _IntelligenceState();
}

class _IntelligenceState extends ConsumerState<IntelligenceScreen> {
  /// Primer día del mes elegido; nulo, el mes en curso.
  DateTime? _month;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final FinanceState? finance = ref.watch(financeControllerProvider).value;
    // Sin reparto pendiente la tarjeta no ocupa nada: se deja fuera para no
    // sumar un hueco doble entre bloques.
    final bool distribution =
        ref.watch(planningControllerProvider).value?.pendingDistribution !=
        null;
    final bool hasMonth = finance != null && finance.snapshot.hasAccounts;
    final DateTime? today = finance?.snapshot.today;
    final DateTime? month =
        _month ?? (today == null ? null : DateTime(today.year, today.month));
    return NexoScaffold(
      onRefresh: () => ref.read(financeControllerProvider.notifier).refresh(),
      header: NexoTabHeader(
        title: l10n.tabIntelligence,
        action: hasMonth && month != null
            ? NexoMonthButton(
                month: month,
                onTap: () => _pickMonth(finance, selected: month),
              )
            : null,
      ),
      children: <Widget>[
        if (hasMonth && month != null)
          AnalysisMonthCard(
            analysis: monthAnalysis(finance, month: month),
            month: month,
          ),
        // Con una sola cuenta todo salió de ella: no hace falta.
        if (hasMonth && month != null && finance.snapshot.accounts.length > 1)
          AnalysisAccountsCard(
            spend: monthAccountSpend(finance.transactions, month: month),
            accounts: accountsById(finance.snapshot.accounts),
          ),
        if (distribution) const HomeDistributionCard(),
        const ProjectionSummaryCard(),
        NexoGroupedList(
          children: <Widget>[
            NexoListRow(
              icon: LucideIcons.slidersVertical,
              title: l10n.analysisSimulatorTitle,
              subtitle: l10n.analysisSimulatorEntry,
              onTap: () => const SimulatorRoute().push<void>(context),
            ),
            NexoListRow(
              icon: LucideIcons.messageCircle,
              iconColor: context.colors.secondary,
              title: l10n.analysisAskTitle,
              subtitle: l10n.analysisAskSoon,
              trailing: const _SoonBadge(),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _pickMonth(
    FinanceState finance, {
    required DateTime selected,
  }) async {
    final DateTime? picked = await showNexoMonthPicker(
      context,
      months: activeMonths(finance.transactions, today: finance.snapshot.today),
      selected: selected,
    );
    if (picked != null && mounted) setState(() => _month = picked);
  }
}

/// «Pronto»: lo que todavía no está disponible.
class _SoonBadge extends StatelessWidget {
  const _SoonBadge();

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.avatarBackground,
        borderRadius: BorderRadius.circular(NexoSizes.radiusList),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        child: Text(
          context.l10n.analysisSoon,
          style: NexoTypography.label.copyWith(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: colors.onAvatar,
          ),
        ),
      ),
    );
  }
}
