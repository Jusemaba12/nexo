import 'package:feather_icons/feather_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nexo/features/planning/presentation/providers/planning/planning_provider.dart';
import 'package:nexo/features/planning/presentation/widgets/home_distribution_card.dart';
import 'package:nexo/features/planning/presentation/widgets/projection_summary_card.dart';
import 'package:nexo/features/transactions/presentation/providers/finance/finance_provider.dart';
import 'package:nexo/features/transactions/presentation/providers/finance/finance_state.dart';
import 'package:nexo/features/transactions/presentation/widgets/home_finance.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/navigation/nexo_tab_header.dart';
import 'package:nexo/shared/presentation/navigation/routes.dart';
import 'package:nexo/shared/presentation/widgets/nexo_action_row.dart';
import 'package:nexo/shared/presentation/widgets/nexo_card.dart';
import 'package:nexo/shared/presentation/widgets/nexo_scaffold.dart';

/// Análisis (NEXO 2.0, antes Inteligencia): la entrada al chat con NEXO
/// (llega en la fase 6), el reparto pendiente, la proyección a 30 días con
/// su gráfica, cómo va el mes frente al anterior y en qué se gasta más, y
/// el simulador de compras.
class IntelligenceScreen extends ConsumerWidget {
  const IntelligenceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final FinanceState? finance = ref.watch(financeControllerProvider).value;
    // Sin reparto pendiente la tarjeta no ocupa nada: se deja fuera para no
    // sumar un hueco doble entre bloques.
    final bool distribution =
        ref.watch(planningControllerProvider).value?.pendingDistribution !=
        null;
    return NexoScaffold(
      onRefresh: () => ref.read(financeControllerProvider.notifier).refresh(),
      header: NexoTabHeader(
        title: l10n.tabIntelligence,
        subtitle: l10n.intelligenceSubtitle,
      ),
      children: <Widget>[
        const _AskNexo(),
        if (distribution) const HomeDistributionCard(),
        const ProjectionSummaryCard(),
        if (finance != null && finance.snapshot.hasAccounts)
          HomeMonthCard(snapshot: finance.snapshot),
        NexoActionRow(
          icon: FeatherIcons.sliders,
          title: l10n.simulatorTitle,
          subtitle: l10n.simulatorEntry,
          onTap: () => const SimulatorRoute().push<void>(context),
        ),
      ],
    );
  }
}

/// Entrada al chat con NEXO. Todavía no responde: lo dice con «Pronto».
class _AskNexo extends StatelessWidget {
  const _AskNexo();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    return Semantics(
      container: true,
      label: '${l10n.analysisAskTitle}. ${l10n.intelligenceChatSoon}',
      excludeSemantics: true,
      child: NexoCard(
        padding: const EdgeInsets.symmetric(
          horizontal: NexoSizes.cardPadding,
          vertical: NexoSizes.cardPadding * 0.8,
        ),
        child: Row(
          children: <Widget>[
            // Mismo patrón que las filas de acción: icono en su caja.
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: colors.surfaceElevated,
                borderRadius: BorderRadius.circular(NexoSizes.radiusAvatar),
              ),
              child: Icon(
                FeatherIcons.messageCircle,
                size: NexoSizes.iconSmall + 4,
                color: colors.secondary,
              ),
            ),
            const SizedBox(width: NexoSizes.gap),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    l10n.analysisAskTitle,
                    style: NexoTypography.text.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                  Text(
                    l10n.intelligenceChatSoon,
                    style: NexoTypography.listRow.copyWith(
                      color: colors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: NexoSizes.gap),
            DecoratedBox(
              decoration: BoxDecoration(
                color: colors.avatarBackground,
                borderRadius: BorderRadius.circular(NexoSizes.radiusList),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                child: Text(
                  l10n.analysisSoon,
                  style: NexoTypography.label.copyWith(color: colors.onAvatar),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
