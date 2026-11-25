import 'package:feather_icons/feather_icons.dart';
import 'package:flutter/material.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/widgets/nexo_button.dart';

/// Mientras se cargan los datos.
class NexoLoadingView extends StatelessWidget {
  const NexoLoadingView({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: Semantics(
      label: context.l10n.loading,
      child: const CircularProgressIndicator(),
    ),
  );
}

/// No se pudieron cargar los datos. [message] explica qué pasó (por
/// defecto, un error genérico) y [onRetry] vuelve a intentarlo.
class NexoErrorView extends StatelessWidget {
  const NexoErrorView({super.key, this.message, this.onRetry});

  final String? message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(FeatherIcons.alertCircle, size: 40, color: colors.error),
        const SizedBox(height: NexoSizes.gap),
        Text(
          message ?? context.l10n.genericError,
          textAlign: TextAlign.center,
          style: NexoTypography.text.copyWith(color: colors.textPrimary),
        ),
        if (onRetry case final VoidCallback onRetry?) ...<Widget>[
          const SizedBox(height: NexoSizes.blockGap),
          NexoSecondaryButton(
            label: context.l10n.retry,
            icon: FeatherIcons.refreshCw,
            onPressed: onRetry,
          ),
        ],
      ],
    );
  }
}
