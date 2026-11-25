import 'package:feather_icons/feather_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nexo/features/sources/domain/entities/email_sync_status.dart';
import 'package:nexo/features/sources/presentation/providers/bank_email/bank_email_provider.dart';
import 'package:nexo/shared/application/services/clock.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/navigation/routes.dart';
import 'package:nexo/shared/presentation/widgets/nexo_card.dart';
import 'package:nexo/shared/presentation/widgets/nexo_figma_icon.dart';

EmailSyncStatus _status(WidgetRef ref) =>
    ref.watch(bankEmailControllerProvider).value?.status ??
    EmailSyncStatus.none;

/// Ajustes → Fuentes de datos: acceso al correo del banco con su estado.
class BankEmailSettings extends ConsumerWidget {
  const BankEmailSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final EmailSyncStatus status = _status(ref);
    return NexoCard(
      padding: EdgeInsets.zero,
      child: ListTile(
        contentPadding: NexoSizes.tilePadding,
        leading: const Icon(FeatherIcons.mail),
        title: Text(l10n.bankEmailTitle),
        subtitle: Text(
          status.hasKey ? l10n.bankEmailConnected : l10n.bankEmailNotConnected,
        ),
        trailing: const Icon(FeatherIcons.chevronRight),
        onTap: () => const BankEmailRoute().push(context),
      ),
    );
  }
}

/// Actividad: correos del banco por revisar.
class BankReviewBanner extends ConsumerWidget {
  const BankReviewBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final int pending = _status(ref).pending;
    if (pending == 0) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: NexoSizes.gap),
      child: _Notice(
        icon: FeatherIcons.inbox,
        text: context.l10n.bankReviewBanner(pending),
        onTap: () => const BankReviewRoute().push(context),
      ),
    );
  }
}

/// Inicio: hace días que no llegan correos del banco (§6, frescura).
class BankFreshnessNotice extends ConsumerWidget {
  const BankFreshnessNotice({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final EmailSyncStatus status = _status(ref);
    final DateTime now = ref.watch(clockProvider)();
    if (!status.isStale(now: now)) return const SizedBox.shrink();
    return _Notice(
      icon: FeatherIcons.clock,
      text: context.l10n.bankEmailStale(
        now.difference(status.lastEmailAt!).inDays,
      ),
      onTap: () => const BankEmailRoute().push(context),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.icon, required this.text, required this.onTap});

  final IconData icon;
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    return NexoCard(
      onTap: onTap,
      child: Row(
        children: <Widget>[
          Icon(icon, color: colors.warning),
          const SizedBox(width: NexoSizes.gap * 1.5),
          Expanded(
            child: Text(
              text,
              style: NexoTypography.listRow.copyWith(color: colors.textPrimary),
            ),
          ),
          Icon(FeatherIcons.chevronRight, color: colors.textSecondary),
        ],
      ),
    );
  }
}

/// Encabezado de Inicio: la bandeja (avión de papel del Figma) lleva a los
/// correos del banco por revisar; el punto rojo solo sale si hay alguno.
class BankInboxButton extends ConsumerWidget {
  const BankInboxButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final int pending = _status(ref).pending;
    return IconButton(
      tooltip: pending == 0
          ? l10n.bankReviewTitle
          : l10n.bankReviewBanner(pending),
      onPressed: () => const BankReviewRoute().push<void>(context),
      icon: NexoFigmaIconView(
        icon: NexoFigmaIcon.sendMessage,
        size: NexoSizes.icon,
        badge: pending > 0,
      ),
    );
  }
}
