import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nexo/features/household/domain/entities/household.dart';
import 'package:nexo/features/household/presentation/providers/household/household_provider.dart';
import 'package:nexo/features/household/presentation/widgets/household_avatars.dart';
import 'package:nexo/features/settings/presentation/providers/amount_privacy/amount_privacy_provider.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/navigation/routes.dart';

/// Encabezado de Inicio (NEXO 3): los avatares del hogar (su foto en
/// lavanda y, si ya se unió, la inicial de su pareja en coral) abren
/// Ajustes; al lado, el saludo y el nombre del hogar, y a la derecha el ojo
/// que oculta las cifras.
class HomeHeader extends ConsumerWidget {
  const HomeHeader({super.key, required this.greeting});

  final String greeting;

  static const double _eye = 44;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    final Household? household = ref.watch(householdControllerProvider).value;
    final bool hidden = ref.watch(amountPrivacyControllerProvider);
    final String householdName = household?.name ?? '';
    return Row(
      children: <Widget>[
        Semantics(
          button: true,
          label: l10n.homeAvatarsLabel,
          excludeSemantics: true,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => const SettingsRoute().go(context),
            child: HouseholdAvatars(ringColor: colors.background),
          ),
        ),
        const SizedBox(width: NexoSizes.gap),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                greeting,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: NexoTypography.helper.copyWith(
                  color: colors.textSecondary,
                ),
              ),
              if (householdName.isNotEmpty)
                Text(
                  householdName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: NexoTypography.cardTitle.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: NexoSizes.small),
        SizedBox.square(
          dimension: _eye,
          child: IconButton(
            tooltip: hidden ? l10n.homeShowAmounts : l10n.homeHideAmounts,
            onPressed: () =>
                ref.read(amountPrivacyControllerProvider.notifier).toggle(),
            style: IconButton.styleFrom(
              backgroundColor: colors.surface,
              foregroundColor: colors.textPrimary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(NexoSizes.radiusList),
              ),
            ),
            icon: Icon(hidden ? LucideIcons.eyeOff : LucideIcons.eye, size: 20),
          ),
        ),
      ],
    );
  }
}
