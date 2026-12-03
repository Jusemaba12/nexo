import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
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
import 'package:nexo/shared/presentation/widgets/hidden_amounts.dart';
import 'package:nexo/shared/presentation/widgets/nexo_grouped_list.dart';
import 'package:nexo/shared/presentation/widgets/nexo_section_header.dart';

/// Inicio, «Para hoy» (NEXO 3): todo lo que pide una acción, en una lista
/// agrupada. Los pagos fijos vencidos o que vencen hoy o mañana (icono en
/// rojo o ámbar), los correos del banco por revisar (o el aviso de que no
/// llegan) y el reparto pendiente. Sin nada pendiente, lo dice en una fila.
class HomeTodayCard extends ConsumerWidget {
  const HomeTodayCard({super.key});

  /// Días antes del vencimiento en que un pago fijo entra en «Para hoy».
  static const int _dueSoonDays = 1;

  /// Opacidad del fondo tintado de los iconos de aviso.
  static const double _tint = 0.14;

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
    String money(Money value) => shownMoney(
      context,
      formatted: formatMoney(
        money: value,
        locale: l10n.localeName,
        showDecimals: false,
      ),
    );

    final List<_TodayItem> items = <_TodayItem>[
      for (final Obligation o in obligations)
        if (o.daysUntilDue(today: now) <= _dueSoonDays)
          _TodayItem(
            icon: LucideIcons.calendar,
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
          icon: LucideIcons.mail,
          iconColor: colors.textPrimary,
          title: l10n.bankReviewBanner(status.pending),
          subtitle: l10n.homeTodayBankHint,
          onTap: () => const BankReviewRoute().push<void>(context),
        ),
      if (status.isStale(now: now))
        _TodayItem(
          icon: LucideIcons.clock,
          iconColor: colors.warning,
          title: l10n.bankEmailStale(
            now.difference(status.lastEmailAt!).inDays,
          ),
          onTap: () => const BankEmailRoute().push<void>(context),
        ),
      if (distribution case final Distribution d)
        _TodayItem(
          icon: LucideIcons.zap,
          iconColor: colors.textPrimary,
          title: l10n.distributionHomeTitle,
          subtitle: l10n.distributionHomeMessage(
            d.description,
            money(d.income),
          ),
          onTap: () => DistributionRoute(id: d.id).push<void>(context),
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        NexoSectionHeader(
          title: l10n.homeTodayTitle,
          trailing: items.isEmpty
              ? null
              : _CountPill(label: l10n.homeTodayCount(items.length)),
        ),
        const SizedBox(height: NexoSizes.small),
        NexoGroupedList(
          children: <Widget>[
            if (items.isEmpty)
              NexoListRow(
                title: l10n.homeTodayEmpty,
                icon: LucideIcons.circleCheck,
                iconColor: colors.success,
                iconBackground: colors.success.withValues(alpha: _tint),
              )
            else
              for (final _TodayItem item in items)
                NexoListRow(
                  title: item.title,
                  subtitle: item.subtitle,
                  icon: item.icon,
                  iconColor: item.iconColor,
                  iconBackground: item.iconColor == colors.textPrimary
                      ? null
                      : item.iconColor.withValues(alpha: _tint),
                  onTap: item.onTap,
                ),
          ],
        ),
      ],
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
