import 'package:flutter/material.dart';
import 'package:nexo/features/planning/presentation/widgets/home_distribution_card.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/navigation/nexo_drawer.dart';
import 'package:nexo/shared/presentation/navigation/routes.dart';
import 'package:nexo/shared/presentation/widgets/nexo_action_row.dart';
import 'package:nexo/shared/presentation/widgets/nexo_scaffold.dart';
import 'package:nexo/shared/presentation/widgets/nexo_screen_header.dart';

/// Inteligencia (§5): el reparto pendiente, la proyección y el simulador de
/// compras. El chat financiero llega en la fase 6.
class IntelligenceScreen extends StatelessWidget {
  const IntelligenceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    return NexoScaffold(
      header: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const NexoMenuButton(),
          Expanded(
            // Centra el título con el botón del menú (48 de alto).
            child: Padding(
              padding: const EdgeInsets.only(top: NexoSizes.gap),
              child: NexoScreenHeader(
                title: l10n.tabIntelligence,
                subtitle: l10n.intelligenceSubtitle,
              ),
            ),
          ),
        ],
      ),
      children: <Widget>[
        const HomeDistributionCard(),
        NexoActionRow(
          icon: Icons.show_chart_rounded,
          title: l10n.projectionTitle,
          subtitle: l10n.projectionEntry,
          onTap: () => const ProjectionRoute().push<void>(context),
        ),
        NexoActionRow(
          icon: Icons.calculate_outlined,
          title: l10n.simulatorTitle,
          subtitle: l10n.simulatorEntry,
          onTap: () => const SimulatorRoute().push<void>(context),
        ),
        Text(
          l10n.intelligenceChatSoon,
          style: NexoTypography.label.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
      ],
    );
  }
}
