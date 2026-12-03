import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nexo/features/planning/domain/entities/available_money.dart';
import 'package:nexo/features/planning/domain/entities/distribution.dart';
import 'package:nexo/features/planning/domain/entities/expected_income.dart';
import 'package:nexo/features/planning/presentation/providers/planning/planning_provider.dart';
import 'package:nexo/features/planning/presentation/providers/planning/planning_state.dart';
import 'package:nexo/features/planning/presentation/widgets/available_breakdown.dart';
import 'package:nexo/features/planning/presentation/widgets/income_tile.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/helpers/money_format.dart';
import 'package:nexo/shared/presentation/navigation/routes.dart';
import 'package:nexo/shared/presentation/widgets/nexo_amount.dart';
import 'package:nexo/shared/presentation/widgets/nexo_app_bar.dart';
import 'package:nexo/shared/presentation/widgets/nexo_button.dart';
import 'package:nexo/shared/presentation/widgets/nexo_card.dart';
import 'package:nexo/shared/presentation/widgets/nexo_status_views.dart';

/// Detalle del dinero disponible: de dónde sale, qué pagos fijos se cuentan
/// (con su 4x1000) y los ingresos esperados que marcan hasta cuándo.
class AvailableScreen extends ConsumerWidget {
  const AvailableScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    final AsyncValue<PlanningState?> state = ref.watch(
      planningControllerProvider,
    );
    final DateFormat day = DateFormat('d MMM', l10n.localeName);
    String money(Money m) =>
        formatMoney(money: m, locale: l10n.localeName, showDecimals: false);
    final Widget body = switch (state) {
      AsyncValue<PlanningState?>(value: final PlanningState value) => ListView(
        padding: const EdgeInsets.symmetric(vertical: NexoSizes.blockGap),
        children: <Widget>[
          NexoCard(
            elevated: true,
            child: AvailableBreakdown(available: value.available),
          ),
          const SizedBox(height: NexoSizes.blockGap),
          Text(
            l10n.availableCommittedTitle(
              day.format(value.available.horizonEnd),
            ),
            style: NexoTypography.cardTitle.copyWith(color: colors.textPrimary),
          ),
          const SizedBox(height: NexoSizes.gap),
          if (value.available.committedItems.isEmpty)
            Text(
              l10n.availableNoCommitted,
              style: NexoTypography.listRow.copyWith(
                color: colors.textSecondary,
              ),
            )
          else
            NexoCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: <Widget>[
                  for (final CommittedItem i in value.available.committedItems)
                    ListTile(
                      title: Text(i.name),
                      subtitle: Text(
                        i.gmf.isPositive
                            ? l10n.availableItemGmf(
                                day.format(i.dueDate),
                                money(i.gmf),
                              )
                            : day.format(i.dueDate),
                      ),
                      trailing: NexoAmount(
                        money: i.total,
                        size: NexoAmountSize.list,
                        showDecimals: false,
                      ),
                    ),
                ],
              ),
            ),
          if (value.reservations.isNotEmpty) ...<Widget>[
            const SizedBox(height: NexoSizes.blockGap),
            Text(
              l10n.reservationsTitle,
              style: NexoTypography.cardTitle.copyWith(
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: NexoSizes.gap),
            NexoCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: <Widget>[
                  for (final Reservation r in value.reservations)
                    ListTile(
                      leading: const Icon(LucideIcons.user),
                      title: Text(
                        l10n.distributionPersonal(
                          (r.memberName ?? '').isEmpty
                              ? l10n.distributionMember
                              : r.memberName!,
                        ),
                      ),
                      subtitle: Text(money(r.amount)),
                      trailing: TextButton(
                        onPressed: () => ref
                            .read(planningControllerProvider.notifier)
                            .releaseReservation(r),
                        child: Text(l10n.reservationRelease),
                      ),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: NexoSizes.blockGap),
          Text(
            l10n.incomesTitle,
            style: NexoTypography.cardTitle.copyWith(color: colors.textPrimary),
          ),
          const SizedBox(height: NexoSizes.gap),
          if (value.incomes.isEmpty)
            Text(
              l10n.incomesEmpty,
              style: NexoTypography.listRow.copyWith(
                color: colors.textSecondary,
              ),
            )
          else
            NexoCard(
              child: Column(
                children: <Widget>[
                  for (final ExpectedIncome i in value.incomes)
                    IncomeTile(
                      income: i,
                      onTap: () =>
                          IncomeEditRoute(id: i.id).push<void>(context),
                    ),
                ],
              ),
            ),
          const SizedBox(height: NexoSizes.blockGap),
          NexoPrimaryButton(
            label: l10n.incomeAdd,
            icon: LucideIcons.plus,
            onPressed: () => const IncomeNewRoute().push<void>(context),
          ),
          const SizedBox(height: NexoSizes.gap),
          Text(
            l10n.availableHelp,
            style: NexoTypography.label.copyWith(color: colors.textSecondary),
          ),
        ],
      ),
      AsyncError<PlanningState?>() => Center(
        child: NexoErrorView(
          onRetry: () => ref.invalidate(planningControllerProvider),
        ),
      ),
      _ => const NexoLoadingView(),
    };
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: NexoSizes.gutter),
          child: Column(
            children: <Widget>[
              const SizedBox(height: NexoSizes.gap),
              NexoAppBar(
                leading: NexoHeaderButton(
                  icon: LucideIcons.arrowLeft,
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  onPressed: () => context.pop(),
                ),
                center: const SizedBox.shrink(),
              ),
              Expanded(child: body),
            ],
          ),
        ),
      ),
    );
  }
}
