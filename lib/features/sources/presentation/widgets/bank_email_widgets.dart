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
        contentPadding: const EdgeInsets.symmetric(
          horizontal: NexoSizes.cardPadding,
          vertical: 4,
        ),
        leading: const Icon(Icons.mail_outline_rounded),
        title: Text(l10n.bankEmailTitle),
        subtitle: Text(
          status.hasKey ? l10n.bankEmailConnected : l10n.bankEmailNotConnected,
        ),
        trailing: const Icon(Icons.chevron_right_rounded),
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
        icon: Icons.mark_email_unread_outlined,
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
      icon: Icons.schedule_rounded,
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
          Icon(Icons.chevron_right_rounded, color: colors.textSecondary),
        ],
      ),
    );
  }
}
