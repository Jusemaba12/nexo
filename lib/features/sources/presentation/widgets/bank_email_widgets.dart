import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nexo/features/sources/domain/entities/email_sync_status.dart';
import 'package:nexo/features/sources/presentation/providers/bank_email/bank_email_provider.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/navigation/routes.dart';
import 'package:nexo/shared/presentation/widgets/nexo_grouped_list.dart';
import 'package:nexo/shared/presentation/widgets/nexo_notices.dart';

EmailSyncStatus _status(WidgetRef ref) =>
    ref.watch(bankEmailControllerProvider).value?.status ??
    EmailSyncStatus.none;

/// Ajustes → Dinero: «Correo del banco» con su estado (en verde si está
/// conectado).
class BankEmailSettings extends ConsumerWidget {
  const BankEmailSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final EmailSyncStatus status = _status(ref);
    final NexoColors colors = context.colors;
    return NexoGroupedList(
      children: <Widget>[
        NexoListRow(
          title: l10n.bankEmailRow,
          value: status.hasKey
              ? l10n.bankEmailConnected
              : l10n.bankEmailNotConnected,
          valueColor: status.hasKey ? colors.success : null,
          onTap: () => const BankEmailRoute().push<void>(context),
        ),
      ],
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
    return _Notice(
      icon: LucideIcons.inbox,
      text: context.l10n.bankReviewBanner(pending),
      onTap: () => const BankReviewRoute().push(context),
    );
  }
}

/// Franja de aviso en ámbar suave (NEXO 3): icono, texto y «Revisar».
class _Notice extends StatelessWidget {
  const _Notice({required this.icon, required this.text, required this.onTap});

  final IconData icon;
  final String text;
  final VoidCallback onTap;

  static const double _radius = 14;

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    final TextStyle style = NexoTypography.helper.copyWith(
      fontWeight: FontWeight.w600,
      color: colors.warning,
    );
    final BorderRadius radius = BorderRadius.circular(_radius);
    return Material(
      color: colors.warning.withValues(
        alpha: NexoInlineError.tintFor(Theme.of(context).brightness),
      ),
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: <Widget>[
              Icon(icon, size: 18, color: colors.warning),
              const SizedBox(width: NexoSizes.small + 2),
              Expanded(child: Text(text, style: style)),
              const SizedBox(width: NexoSizes.small),
              Text(context.l10n.bankReviewOpen, style: style),
            ],
          ),
        ),
      ),
    );
  }
}
