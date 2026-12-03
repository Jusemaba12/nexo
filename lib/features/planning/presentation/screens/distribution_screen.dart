import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nexo/features/planning/domain/entities/distribution.dart';
import 'package:nexo/features/planning/presentation/helpers/planning_helpers.dart';
import 'package:nexo/features/planning/presentation/providers/planning/planning_provider.dart';
import 'package:nexo/features/transactions/presentation/widgets/money_sheet.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/domain/failures/failure.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/helpers/money_format.dart';
import 'package:nexo/shared/presentation/widgets/nexo_amount.dart';
import 'package:nexo/shared/presentation/widgets/nexo_app_bar.dart';
import 'package:nexo/shared/presentation/widgets/nexo_button.dart';
import 'package:nexo/shared/presentation/widgets/nexo_card.dart';
import 'package:nexo/shared/presentation/widgets/nexo_screen_header.dart';
import 'package:nexo/shared/presentation/widgets/nexo_status_views.dart';

/// La propuesta de reparto de un ingreso (§6.6): cada partida con su razón,
/// editable antes de aprobar. Basta con que uno apruebe (ADR-007).
class DistributionScreen extends ConsumerStatefulWidget {
  const DistributionScreen({super.key, required this.distributionId});

  final String distributionId;

  @override
  ConsumerState<DistributionScreen> createState() => _DistributionScreenState();
}

class _DistributionScreenState extends ConsumerState<DistributionScreen> {
  /// Valores editados (id de partida → valor); los demás, como vienen.
  final Map<String, Money> _edits = <String, Money>{};
  bool _busy = false;
  String? _error;

  Distribution _withEdits(Distribution d) => Distribution(
    id: d.id,
    transactionId: d.transactionId,
    income: d.income,
    status: d.status,
    description: d.description,
    occurredOn: d.occurredOn,
    decidedAt: d.decidedAt,
    decidedByName: d.decidedByName,
    lines: <DistributionLine>[
      for (final DistributionLine l in d.lines)
        _edits.containsKey(l.id) ? l.withAmount(_edits[l.id]!) : l,
    ],
  );

  Future<void> _edit(DistributionLine line) async {
    final AppLocalizations l10n = context.l10n;
    await showMoneySheet(
      context: context,
      title: distributionTitle(l10n, line),
      message: l10n.distributionEditMessage,
      label: l10n.goalAmountLabel,
      initial: line.amount,
      onSave: (Money amount) async {
        setState(() => _edits[line.id] = amount);
        return null;
      },
    );
  }

  Future<void> _decide(Distribution d, {required bool approve}) async {
    final AppLocalizations l10n = context.l10n;
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    final PlanningController planning = ref.read(
      planningControllerProvider.notifier,
    );
    final Result<void> result = approve
        ? await planning.approveDistribution(d)
        : await planning.rejectDistribution(d);
    if (!mounted) return;
    switch (result) {
      case Ok<void>():
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              approve ? l10n.distributionApproved : l10n.distributionRejected,
            ),
          ),
        );
        context.pop();
      case Err<void>(:final Failure failure):
        setState(() {
          _busy = false;
          _error = planningFailureMessage(l10n, failure: failure);
        });
    }
  }

  String _reason(AppLocalizations l10n, DistributionLine line) {
    String money(Money m) =>
        formatMoney(money: m, locale: l10n.localeName, showDecimals: false);
    final Money? basis = line.basis;
    final DateTime? date = line.basisDate;
    return switch (line.kind) {
      DistributionKind.obligations when basis != null && date != null =>
        l10n.distributionWhyObligations(
          money(basis),
          DateFormat('d MMM', l10n.localeName).format(date),
        ),
      DistributionKind.obligations => l10n.distributionObligations,
      DistributionKind.variable when basis != null =>
        l10n.distributionWhyVariable(money(basis)),
      DistributionKind.variable => l10n.distributionVariable,
      DistributionKind.goal when basis != null =>
        l10n.distributionWhyGoalMonthly(money(basis)),
      DistributionKind.goal => l10n.distributionWhyGoalEmergency,
      DistributionKind.personal => l10n.distributionWhyPersonal,
      DistributionKind.flexible => l10n.distributionWhyFlexible,
    };
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    final Distribution? original = ref
        .watch(planningControllerProvider)
        .value
        ?.distributionById(widget.distributionId);
    String money(Money m) =>
        formatMoney(money: m, locale: l10n.localeName, showDecimals: false);
    final Widget body;
    if (original == null) {
      body = const NexoLoadingView();
    } else {
      final Distribution d = _withEdits(original);
      final bool over = d.unassigned.isNegative;
      body = ListView(
        padding: const EdgeInsets.symmetric(vertical: NexoSizes.blockGap),
        children: <Widget>[
          NexoScreenHeader(
            title: l10n.distributionTitle,
            subtitle: l10n.distributionSubtitle(
              d.description,
              DateFormat('d MMM', l10n.localeName).format(d.occurredOn),
            ),
          ),
          const SizedBox(height: NexoSizes.gap),
          NexoAmount(money: d.income, showDecimals: false),
          const SizedBox(height: NexoSizes.blockGap),
          NexoCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: <Widget>[
                for (final DistributionLine l in d.lines)
                  ListTile(
                    leading: Icon(distributionIcon(l.kind)),
                    title: Text(distributionTitle(l10n, l)),
                    subtitle: Text(
                      <String>[
                        _reason(l10n, l),
                        if (!l.kind.reserves) l10n.distributionInformative,
                      ].join(' · '),
                    ),
                    trailing: NexoAmount(
                      money: l.amount,
                      size: NexoAmountSize.list,
                      showDecimals: false,
                    ),
                    onTap: d.isPending && !_busy ? () => _edit(l) : null,
                  ),
              ],
            ),
          ),
          const SizedBox(height: NexoSizes.gap),
          Text(
            over
                ? l10n.distributionOver(money(-d.unassigned))
                : l10n.distributionAssigned(money(d.assigned), money(d.income)),
            style: NexoTypography.listRow.copyWith(
              color: over ? colors.error : colors.textPrimary,
            ),
          ),
          const SizedBox(height: NexoSizes.gap),
          Text(
            d.isPending
                ? l10n.distributionHelp
                : (d.status == DistributionStatus.approved
                      ? l10n.distributionWasApproved(d.decidedByName ?? '')
                      : l10n.distributionWasRejected),
            style: NexoTypography.label.copyWith(color: colors.textSecondary),
          ),
          if (_error case final String error?) ...<Widget>[
            const SizedBox(height: NexoSizes.gap * 1.5),
            Semantics(
              liveRegion: true,
              child: Text(
                error,
                style: NexoTypography.listRow.copyWith(color: colors.error),
              ),
            ),
          ],
          if (d.isPending) ...<Widget>[
            const SizedBox(height: NexoSizes.blockGap),
            NexoPrimaryButton(
              label: l10n.distributionApprove,
              icon: LucideIcons.check,
              loading: _busy,
              onPressed: over ? null : () => _decide(d, approve: true),
            ),
            const SizedBox(height: NexoSizes.gap * 1.5),
            NexoSecondaryButton(
              label: l10n.distributionReject,
              onPressed: _busy ? null : () => _decide(d, approve: false),
            ),
          ],
        ],
      );
    }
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
