import 'package:feather_icons/feather_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nexo/features/obligations/domain/entities/obligation.dart';
import 'package:nexo/features/obligations/presentation/providers/obligations/obligations_provider.dart';
import 'package:nexo/features/planning/domain/entities/distribution.dart';
import 'package:nexo/features/planning/presentation/providers/planning/planning_provider.dart';
import 'package:nexo/features/sources/domain/entities/email_sync_status.dart';
import 'package:nexo/features/sources/presentation/providers/bank_email/bank_email_provider.dart';
import 'package:nexo/shared/application/services/clock.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/helpers/money_format.dart';
import 'package:nexo/shared/presentation/navigation/routes.dart';
import 'package:nexo/shared/presentation/widgets/nexo_card.dart';

/// Inicio, «Para hoy» (NEXO 2.0): todo lo que pide una acción, junto. Los
/// pagos fijos vencidos o que vencen hoy o mañana, los correos del banco
/// por revisar (o el aviso de que no llegan) y el reparto pendiente. Sin
/// nada pendiente, lo dice en una línea.
class HomeTodayCard extends ConsumerWidget {
  const HomeTodayCard({super.key});

  /// Días antes del vencimiento en que un pago fijo entra en «Para hoy».
  static const int _dueSoonDays = 1;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    final DateTime now = ref.watch(clockProvider)();
    final List<Obligation> obligations =
        ref.watch(obligationsControllerProvider).value ?? <Obligation>[];
    final EmailSyncStatus status =
        ref.watch(bankEmailControllerProvider).value?.status ??
        EmailSyncStatus.none;
    final Distribution? distribution = ref
        .watch(planningControllerProvider)
        .value
        ?.pendingDistribution;
    String money(Money value) =>
        formatMoney(money: value, locale: l10n.localeName, showDecimals: false);

    final List<_TodayItem> items = <_TodayItem>[
      for (final Obligation o in obligations)
        if (o.daysUntilDue(today: now) <= _dueSoonDays)
          _TodayItem(
            icon: FeatherIcons.calendar,
            iconColor: o.daysUntilDue(today: now) < 0
                ? colors.error
                : colors.warning,
            title: o.name,
            subtitle:
                '${_dueLabel(l10n, days: o.daysUntilDue(today: now))}'
                ' · ${money(o.amount)}',
            onTap: () => const ObligationsRoute().push<void>(context),
          ),
      if (status.pending > 0)
        _TodayItem(
          icon: FeatherIcons.mail,
          iconColor: colors.textPrimary,
          title: l10n.bankReviewBanner(status.pending),
          subtitle: l10n.homeTodayBankHint,
          onTap: () => const BankReviewRoute().push<void>(context),
        ),
      if (status.isStale(now: now))
        _TodayItem(
          icon: FeatherIcons.clock,
          iconColor: colors.warning,
          title: l10n.bankEmailStale(
            now.difference(status.lastEmailAt!).inDays,
          ),
          onTap: () => const BankEmailRoute().push<void>(context),
        ),
      if (distribution case final Distribution d)
        _TodayItem(
          icon: FeatherIcons.zap,
          iconColor: colors.textPrimary,
          title: l10n.distributionHomeTitle,
          subtitle: l10n.distributionHomeMessage(
            d.description,
            money(d.income),
          ),
          onTap: () => DistributionRoute(id: d.id).push<void>(context),
        ),
    ];

    return NexoCard(
      padding: const EdgeInsets.fromLTRB(
        NexoSizes.cardPadding,
        NexoSizes.cardPadding * 0.8,
        NexoSizes.cardPadding * 0.6,
        NexoSizes.cardPadding * 0.6,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  l10n.homeTodayTitle,
                  style: NexoTypography.cardTitle.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
              ),
              if (items.isNotEmpty)
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    end: NexoSizes.gap * 0.4,
                  ),
                  child: _CountPill(label: l10n.homeTodayCount(items.length)),
                ),
            ],
          ),
          const SizedBox(height: NexoSizes.tight),
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: NexoSizes.gap),
              child: Row(
                children: <Widget>[
                  Icon(
                    FeatherIcons.checkCircle,
                    size: NexoSizes.iconSmall + 2,
                    color: colors.success,
                  ),
                  const SizedBox(width: NexoSizes.gap),
                  Expanded(
                    child: Text(
                      l10n.homeTodayEmpty,
                      style: NexoTypography.listRow.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            for (final _TodayItem item in items) _TodayRow(item: item),
        ],
      ),
    );
  }

  static String _dueLabel(AppLocalizations l10n, {required int days}) {
    if (days < 0) return l10n.obligationOverdue(-days);
    if (days == 0) return l10n.obligationDueToday;
    return l10n.obligationDueIn(days);
  }
}

/// Un pendiente de «Para hoy».
class _TodayItem {
  const _TodayItem({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.onTap,
    this.subtitle,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
}

class _TodayRow extends StatelessWidget {
  const _TodayRow({required this.item});

  final _TodayItem item;

  static const double _tile = 40;

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    final String? subtitle = item.subtitle;
    return InkWell(
      onTap: item.onTap,
      borderRadius: BorderRadius.circular(NexoSizes.radiusList),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 58),
        child: Row(
          children: <Widget>[
            Container(
              width: _tile,
              height: _tile,
              decoration: BoxDecoration(
                color: colors.surfaceElevated,
                borderRadius: BorderRadius.circular(NexoSizes.radiusAvatar),
              ),
              child: Icon(
                item.icon,
                size: NexoSizes.iconSmall + 2,
                color: item.iconColor,
              ),
            ),
            const SizedBox(width: NexoSizes.gap * 1.2),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: NexoSizes.gap),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      item.title,
                      style: NexoTypography.listRow.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: NexoTypography.label.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Icon(
              FeatherIcons.chevronRight,
              size: NexoSizes.iconSmall + 2,
              color: colors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

/// Número de pendientes, en píldora lavanda.
class _CountPill extends StatelessWidget {
  const _CountPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.avatarBackground,
        borderRadius: BorderRadius.circular(NexoSizes.radiusList),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Text(
          label,
          style: NexoTypography.label.copyWith(color: colors.onAvatar),
        ),
      ),
    );
  }
}
