import 'package:feather_icons/feather_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nexo/features/loans/domain/entities/loan.dart';
import 'package:nexo/features/loans/presentation/providers/loans/loans_provider.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/navigation/routes.dart';
import 'package:nexo/shared/presentation/widgets/nexo_amount.dart';
import 'package:nexo/shared/presentation/widgets/nexo_card.dart';

/// Inicio → lo que falta por recuperar de los préstamos activos. No se
/// muestra si no hay ninguno.
class HomeLoansCard extends ConsumerWidget {
  const HomeLoansCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    final LoansSummary? summary = ref
        .watch(loansControllerProvider)
        .value
        ?.summary;
    if (summary == null || summary.activeCount == 0) {
      return const SizedBox.shrink();
    }
    return NexoCard(
      onTap: () => const LoansRoute().push<void>(context),
      child: Row(
        children: <Widget>[
          Icon(FeatherIcons.users, color: colors.textPrimary),
          const SizedBox(width: NexoSizes.gap * 1.5),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  l10n.homeLoansTitle,
                  style: NexoTypography.cardTitle.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: NexoSizes.hairline),
                Text(
                  <String>[
                    l10n.homeLoansMessage(summary.activeCount),
                    if (summary.overdueCount > 0)
                      l10n.loansOverdueCount(summary.overdueCount),
                  ].join(' · '),
                  style: NexoTypography.label.copyWith(
                    color: summary.overdueCount > 0
                        ? colors.error
                        : colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: NexoSizes.gap),
          NexoAmount(
            money: summary.pending,
            size: NexoAmountSize.list,
            showDecimals: false,
          ),
        ],
      ),
    );
  }
}
