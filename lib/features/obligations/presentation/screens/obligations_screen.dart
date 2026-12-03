import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nexo/features/obligations/domain/entities/obligation.dart';
import 'package:nexo/features/obligations/presentation/helpers/obligation_helpers.dart';
import 'package:nexo/features/obligations/presentation/providers/obligations/obligations_provider.dart';
import 'package:nexo/features/obligations/presentation/widgets/obligation_tile.dart';
import 'package:nexo/shared/application/services/clock.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/navigation/routes.dart';
import 'package:nexo/shared/presentation/widgets/nexo_amount.dart';
import 'package:nexo/shared/presentation/widgets/nexo_app_bar.dart';
import 'package:nexo/shared/presentation/widgets/nexo_grouped_list.dart';
import 'package:nexo/shared/presentation/widgets/nexo_scaffold.dart';
import 'package:nexo/shared/presentation/widgets/nexo_screen_header.dart';
import 'package:nexo/shared/presentation/widgets/nexo_status_views.dart';
import 'package:nexo/shared/presentation/widgets/nexo_summary_card.dart';

/// Pagos fijos del hogar con su próximo vencimiento (§6.5). Con [header]
/// (la pestaña Plan) usa ese encabezado en vez de volver atrás y del título
/// propio.
class ObligationsScreen extends ConsumerWidget {
  const ObligationsScreen({super.key, this.header});

  final Widget? header;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final AsyncValue<List<Obligation>> state = ref.watch(
      obligationsControllerProvider,
    );
    final DateTime today = ref.watch(clockProvider)();
    final Widget? embedded = header;
    final Widget top =
        embedded ??
        NexoAppBar(
          leading: NexoHeaderButton(
            icon: LucideIcons.arrowLeft,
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
            if (value.isNotEmpty)
              NexoSummaryCard(
                label: l10n.planPaymentsMonthly,
                amount: NexoAmount(
                  money: _monthlyTotal(value),
                  showDecimals: false,
                ),
                helper: _nextLine(l10n, obligations: value, today: today),
              ),
            NexoGroupedList(
              children: <Widget>[
                if (value.isEmpty) NexoListRow(title: l10n.obligationsEmpty),
                for (final Obligation o in value)
                  ObligationTile(
                    obligation: o,
                    onTap: () =>
                        ObligationEditRoute(id: o.id).push<void>(context),
                  ),
                NexoAddRow(
                  label: l10n.obligationAdd,
                  onTap: () => const ObligationNewRoute().push<void>(context),
                ),
              ],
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

  /// «Próximo: Arriendo, mañana» con el pago que vence antes.
  String? _nextLine(
    AppLocalizations l10n, {
    required List<Obligation> obligations,
    required DateTime today,
  }) {
    final Obligation? next = obligations.isEmpty
        ? null
        : obligations.reduce(
            (Obligation a, Obligation b) =>
                b.daysUntilDue(today: today) < a.daysUntilDue(today: today)
                ? b
                : a,
          );
    if (next == null) return null;
    return l10n.planNextPayment(
      next.name,
      dueLabel(l10n, obligation: next, today: today),
    );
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
