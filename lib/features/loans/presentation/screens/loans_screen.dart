import 'package:feather_icons/feather_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nexo/features/loans/domain/entities/loan.dart';
import 'package:nexo/features/loans/domain/services/loan_rules.dart';
import 'package:nexo/features/loans/presentation/providers/loans/loans_provider.dart';
import 'package:nexo/features/loans/presentation/widgets/loan_card.dart';
import 'package:nexo/features/loans/presentation/widgets/loans_summary_card.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/navigation/routes.dart';
import 'package:nexo/shared/presentation/widgets/nexo_app_bar.dart';
import 'package:nexo/shared/presentation/widgets/nexo_button.dart';
import 'package:nexo/shared/presentation/widgets/nexo_empty_state.dart';
import 'package:nexo/shared/presentation/widgets/nexo_scaffold.dart';
import 'package:nexo/shared/presentation/widgets/nexo_screen_header.dart';
import 'package:nexo/shared/presentation/widgets/nexo_status_views.dart';

/// Préstamos: los totales y cada préstamo en su tarjeta, repartidos en
/// vencidos, activos y finalizados.
class LoansScreen extends ConsumerWidget {
  const LoansScreen({super.key, this.header});

  /// Encabezado de la pestaña Plan; sin él, vuelve atrás y lleva título.
  final Widget? header;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final AsyncValue<LoansOverview?> state = ref.watch(loansControllerProvider);
    final LoansOverview? data = state.value;
    Future<void> refresh() =>
        ref.read(loansControllerProvider.notifier).refresh();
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
          trailing: NexoHeaderButton(
            icon: FeatherIcons.plus,
            tooltip: l10n.loansAdd,
            onPressed: () => const LoanNewRoute().push<void>(context),
          ),
        );
    final List<Widget> title = <Widget>[
      if (embedded == null)
        NexoScreenHeader(title: l10n.loansTitle, subtitle: l10n.loansSubtitle),
    ];
    if (data == null) {
      return NexoScaffold(
        onRefresh: refresh,
        header: top,
        fill: state.hasError
            ? NexoErrorView(onRetry: refresh)
            : const NexoLoadingView(),
        children: title,
      );
    }
    if (data.loans.isEmpty) {
      return NexoScaffold(
        onRefresh: refresh,
        header: top,
        fill: NexoEmptyState(
          icon: FeatherIcons.users,
          title: l10n.loansEmptyTitle,
          message: l10n.loansEmptyMessage,
          action: NexoPrimaryButton(
            label: l10n.loansAdd,
            icon: FeatherIcons.plus,
            onPressed: () => const LoanNewRoute().push<void>(context),
          ),
        ),
        children: title,
      );
    }
    final LoanSections sections = loanSections(data.loans);
    List<Widget> section(String label, List<Loan> loans) => <Widget>[
      if (loans.isNotEmpty) ...<Widget>[
        _SectionTitle(text: label),
        for (final Loan loan in loans)
          LoanCard(
            loan: loan,
            today: data.today,
            onTap: () => LoanDetailRoute(id: loan.id).push<void>(context),
          ),
      ],
    ];
    return NexoScaffold(
      onRefresh: refresh,
      header: top,
      children: <Widget>[
        ...title,
        LoansSummaryCard(summary: data.summary),
        ...section(l10n.loansSectionOverdue, sections.overdue),
        ...section(l10n.loansSectionActive, sections.active),
        ...section(l10n.loansSectionFinished, sections.finished),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    return Padding(
      padding: const EdgeInsets.only(top: NexoSizes.small),
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: NexoTypography.cardTitle.copyWith(color: colors.textPrimary),
        ),
      ),
    );
  }
}
