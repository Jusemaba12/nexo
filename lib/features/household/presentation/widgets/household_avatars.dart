import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nexo/features/account/presentation/widgets/profile_photo.dart';
import 'package:nexo/features/auth/infrastructure/di/auth_providers.dart';
import 'package:nexo/features/household/domain/entities/household.dart';
import 'package:nexo/features/household/domain/entities/household_member.dart';
import 'package:nexo/features/household/presentation/providers/household/household_provider.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';

/// Los avatares del hogar (NEXO 3): su foto en lavanda y, si su pareja ya
/// se unió, su inicial en coral montada encima. El borde de la inicial
/// tiene el color de lo que hay detrás ([ringColor]) para separarlas.
class HouseholdAvatars extends ConsumerWidget {
  const HouseholdAvatars({
    super.key,
    required this.ringColor,
    this.size = 40,
    this.partnerSize = 36,
  });

  final Color ringColor;

  /// Lado de su foto.
  final double size;

  /// Lado de la inicial de su pareja, sin el borde.
  final double partnerSize;

  static const double _ring = 2;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Household? household = ref.watch(householdControllerProvider).value;
    final String? me = ref.watch(authRepositoryProvider).userId;
    final HouseholdMember? partner = household?.members
        .where((HouseholdMember m) => m.userId != me)
        .firstOrNull;
    final double overlap = size / 2;
    return SizedBox(
      width: partner == null ? size : overlap + partnerSize + _ring,
      height: size,
      child: Stack(
        children: <Widget>[
          ClipOval(child: ProfilePhoto(size: size)),
          if (partner != null)
            PositionedDirectional(
              start: overlap - _ring,
              top: (size - partnerSize) / 2 - _ring,
              child: _PartnerAvatar(
                initial: _initial(partner.displayName),
                size: partnerSize,
                ring: _ring,
                ringColor: ringColor,
              ),
            ),
        ],
      ),
    );
  }

  static String _initial(String name) {
    final String trimmed = name.trim();
    return trimmed.isEmpty ? '' : trimmed.characters.first.toUpperCase();
  }
}

/// Inicial de la pareja en un círculo coral.
class _PartnerAvatar extends StatelessWidget {
  const _PartnerAvatar({
    required this.initial,
    required this.size,
    required this.ring,
    required this.ringColor,
  });

  final String initial;
  final double size;
  final double ring;
  final Color ringColor;

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    return Container(
      width: size + ring * 2,
      height: size + ring * 2,
      decoration: BoxDecoration(
        color: colors.partner,
        shape: BoxShape.circle,
        border: Border.all(color: ringColor, width: ring),
      ),
      alignment: Alignment.center,
      child: initial.isEmpty
          ? Icon(LucideIcons.user, size: size / 2, color: colors.onAvatar)
          : Text(
              initial,
              style: NexoTypography.listRow.copyWith(
                fontSize: size * 0.4,
                fontWeight: FontWeight.w700,
                color: colors.onAvatar,
              ),
            ),
    );
  }
}
