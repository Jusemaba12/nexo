import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nexo/features/planning/domain/entities/distribution.dart';
import 'package:nexo/features/planning/presentation/providers/planning/planning_provider.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/helpers/money_format.dart';
import 'package:nexo/shared/presentation/navigation/routes.dart';
import 'package:nexo/shared/presentation/widgets/nexo_card.dart';

/// Inicio, «Recomendación de NEXO» (§6.1): la propuesta de reparto
/// pendiente, si hay.
class HomeDistributionCard extends ConsumerWidget {
  const HomeDistributionCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    final Distribution? d = ref
        .watch(planningControllerProvider)
        .value
        ?.pendingDistribution;
    if (d == null) return const SizedBox.shrink();
    return NexoCard(
      elevated: true,
      onTap: () => DistributionRoute(id: d.id).push<void>(context),
      child: Row(
        children: <Widget>[
          Icon(LucideIcons.zap, color: colors.primary),
          const SizedBox(width: NexoSizes.gap * 1.5),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  l10n.distributionHomeTitle,
                  style: NexoTypography.cardTitle.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: NexoSizes.hairline),
                Text(
                  l10n.distributionHomeMessage(
                    d.description,
                    formatMoney(
                      money: d.income,
                      locale: l10n.localeName,
                      showDecimals: false,
                    ),
                  ),
                  style: NexoTypography.label.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Icon(LucideIcons.chevronRight, color: colors.textSecondary),
        ],
      ),
    );
  }
}
