import 'package:flutter/material.dart';
import 'package:nexo/features/planning/presentation/widgets/home_distribution_card.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/navigation/routes.dart';
import 'package:nexo/shared/presentation/widgets/nexo_card.dart';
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
      header: NexoScreenHeader(
        title: l10n.tabIntelligence,
        subtitle: l10n.intelligenceSubtitle,
      ),
      children: <Widget>[
        const HomeDistributionCard(),
        _Entry(
          icon: Icons.show_chart_rounded,
          title: l10n.projectionTitle,
          message: l10n.projectionEntry,
          onTap: () => const ProjectionRoute().push<void>(context),
        ),
        _Entry(
          icon: Icons.calculate_outlined,
          title: l10n.simulatorTitle,
          message: l10n.simulatorEntry,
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

class _Entry extends StatelessWidget {
  const _Entry({
    required this.icon,
    required this.title,
    required this.message,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String message;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    return NexoCard(
      onTap: onTap,
      child: Row(
        children: <Widget>[
          Icon(icon, color: colors.primary),
          const SizedBox(width: NexoSizes.gap * 1.5),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: NexoTypography.cardTitle.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  message,
                  style: NexoTypography.label.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: colors.textSecondary),
        ],
      ),
    );
  }
}
