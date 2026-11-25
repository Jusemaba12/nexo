import 'package:feather_icons/feather_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nexo/features/obligations/domain/entities/obligation.dart';
import 'package:nexo/features/obligations/presentation/providers/obligations/obligations_provider.dart';
import 'package:nexo/features/obligations/presentation/widgets/obligation_tile.dart';
import 'package:nexo/shared/application/services/clock.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/navigation/routes.dart';
import 'package:nexo/shared/presentation/widgets/nexo_card.dart';

/// Inicio, «Próximos pagos» (§6.1): lo vencido y lo que vence en 30 días.
class HomeObligationsCard extends ConsumerWidget {
  const HomeObligationsCard({super.key});

  static const int _shown = 3;
  static const int _horizonDays = 30;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    final List<Obligation>? all = ref
        .watch(obligationsControllerProvider)
        .value;
    if (all == null) return const SizedBox.shrink();
    final DateTime today = ref.watch(clockProvider)();
    final List<Obligation> upcoming = <Obligation>[
      for (final Obligation o in all)
        if (o.daysUntilDue(today: today) <= _horizonDays) o,
    ];
    return NexoCard(
      onTap: () => const ObligationsRoute().push<void>(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  l10n.obligationsUpcomingTitle,
                  style: NexoTypography.cardTitle.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
              ),
              Icon(FeatherIcons.chevronRight, color: colors.textSecondary),
            ],
          ),
          if (upcoming.isEmpty) ...<Widget>[
            const SizedBox(height: NexoSizes.gap),
            Text(
              all.isEmpty
                  ? l10n.obligationsEmptyHome
                  : l10n.obligationsNoneSoon,
              style: NexoTypography.listRow.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ] else
            for (final Obligation o in upcoming.take(_shown))
              ObligationTile(obligation: o, showActions: false),
        ],
      ),
    );
  }
}
