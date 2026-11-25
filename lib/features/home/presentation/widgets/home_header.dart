import 'package:flutter/material.dart';
import 'package:nexo/features/account/presentation/widgets/profile_photo.dart';
import 'package:nexo/features/sources/presentation/widgets/bank_email_widgets.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/presentation/navigation/nexo_drawer.dart';
import 'package:nexo/shared/presentation/navigation/routes.dart';

/// Encabezado de Inicio (NEXO 2.0): la foto abre el perfil, al lado el
/// saludo y el resumen del mes, y a la derecha la bandeja del banco y el
/// menú.
class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key, required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  static const double _photo = 46;

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    final String? sub = subtitle;
    return Row(
      children: <Widget>[
        ProfilePhoto(
          size: _photo,
          onTap: () => const ProfileRoute().push<void>(context),
        ),
        const SizedBox(width: NexoSizes.gap * 1.2),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: NexoTypography.cardTitle.copyWith(
                  color: colors.textPrimary,
                ),
              ),
              if (sub != null)
                Text(
                  sub,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: NexoTypography.label.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
            ],
          ),
        ),
        const BankInboxButton(),
        const NexoMenuButton(),
      ],
    );
  }
}
