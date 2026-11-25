import 'package:feather_icons/feather_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nexo/features/obligations/domain/entities/obligation.dart';
import 'package:nexo/features/obligations/presentation/providers/obligations/obligations_provider.dart';
import 'package:nexo/features/obligations/presentation/widgets/obligation_tile.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/helpers/money_format.dart';
import 'package:nexo/shared/presentation/navigation/routes.dart';
import 'package:nexo/shared/presentation/widgets/nexo_app_bar.dart';
import 'package:nexo/shared/presentation/widgets/nexo_button.dart';
import 'package:nexo/shared/presentation/widgets/nexo_card.dart';
import 'package:nexo/shared/presentation/widgets/nexo_scaffold.dart';
import 'package:nexo/shared/presentation/widgets/nexo_screen_header.dart';
import 'package:nexo/shared/presentation/widgets/nexo_status_views.dart';

/// Pagos fijos del hogar con su próximo vencimiento (§6.5). Con [header]
/// (la pestaña Plan) usa ese encabezado en vez de volver atrás y del título
/// propio.
class ObligationsScreen extends ConsumerWidget {
  const ObligationsScreen({super.key, this.header});

  final Widget? header;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    final AsyncValue<List<Obligation>> state = ref.watch(
      obligationsControllerProvider,
    );
    final Widget? embedded = header;
    final Widget top =
        embedded ??
        NexoAppBar(
          leading: NexoHeaderButton(
            icon: FeatherIcons.arrowLeft,
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            onPressed: () => context.pop(),
          ),
          center: const SizedBox.shrink(),
        );
    Future<void> refresh() async =>
        ref.invalidate(obligationsControllerProvider);
    return switch (state) {
      AsyncValue<List<Obligation>>(:final List<Obligation> value?) =>
        NexoScaffold(
          onRefresh: refresh,
          header: top,
          children: <Widget>[
            if (embedded == null)
              NexoScreenHeader(
                title: l10n.obligationsTitle,
                subtitle: l10n.obligationsSubtitle,
              ),
            if (value.isEmpty)
              Text(
                l10n.obligationsEmpty,
                style: NexoTypography.listRow.copyWith(
                  color: colors.textSecondary,
                ),
              )
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    l10n.obligationsMonthlyTotal(
                      formatMoney(
                        money: _monthlyTotal(value),
                        locale: l10n.localeName,
                        showDecimals: false,
                      ),
                    ),
                    style: NexoTypography.listRow.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: NexoSizes.gap),
                  NexoCard(
                    child: Column(
                      children: <Widget>[
                        for (final Obligation o in value)
                          ObligationTile(
                            obligation: o,
                            onTap: () =>
                                ObligationEditRoute(id: o.id)
                                    .push<void>(context),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            NexoPrimaryButton(
              label: l10n.obligationAdd,
              icon: FeatherIcons.plus,
              onPressed: () => const ObligationNewRoute().push<void>(context),
            ),
          ],
        ),
      AsyncError<List<Obligation>>() => NexoScaffold(
        header: top,
        fill: NexoErrorView(onRetry: refresh),
      ),
      _ => NexoScaffold(header: top, fill: const NexoLoadingView()),
    };
  }

  /// Lo que suman al mes las obligaciones que se repiten (las semanales por
  /// 52/12, las trimestrales entre 3, las anuales entre 12).
  Money _monthlyTotal(List<Obligation> obligations) {
    int cents = 0;
    for (final Obligation o in obligations) {
      cents += switch (o.frequency) {
        ObligationFrequency.once => 0,
        ObligationFrequency.weekly => (o.amount.minor * 52 / 12).round(),
        ObligationFrequency.biweekly => (o.amount.minor * 26 / 12).round(),
        ObligationFrequency.monthly => o.amount.minor,
        ObligationFrequency.quarterly => (o.amount.minor / 3).round(),
        ObligationFrequency.yearly => (o.amount.minor / 12).round(),
      };
    }
    return Money(minor: cents, currency: Currency.cop);
  }
}
