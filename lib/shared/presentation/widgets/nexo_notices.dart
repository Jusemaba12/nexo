import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';

/// Error en línea (NEXO 3): una franja roja suave dentro de la pantalla,
/// sin quitar lo que ya se ve. [message] explica qué ven ahora (por
/// ejemplo, «Ven los datos de hace 5 minutos») y [onRetry] añade
/// «Reintentar».
class NexoInlineError extends StatelessWidget {
  const NexoInlineError({
    super.key,
    required this.title,
    this.message,
    this.icon = LucideIcons.circleAlert,
    this.onRetry,
  });

  final String title;
  final String? message;
  final IconData icon;
  final VoidCallback? onRetry;

  /// Opacidad del rojo de la franja: en claro, más suave para que el texto
  /// rojo llegue a AA sobre ella.
  static double tintFor(Brightness brightness) =>
      brightness == Brightness.dark ? 0.12 : 0.08;

  static const double _radius = 16;
  static const double _retryHeight = 34;

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    final String? detail = message;
    final VoidCallback? retry = onRetry;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: colors.error.withValues(
            alpha: tintFor(Theme.of(context).brightness),
          ),
          borderRadius: BorderRadius.circular(_radius),
        ),
        child: Row(
          children: <Widget>[
            Icon(icon, size: 18, color: colors.error),
            const SizedBox(width: NexoSizes.gap),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    title,
                    style: NexoTypography.listRow.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: colors.error,
                    ),
                  ),
                  if (detail != null)
                    Text(
                      detail,
                      style: NexoTypography.helper.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
            if (retry != null) ...<Widget>[
              const SizedBox(width: NexoSizes.gap),
              FilledButton(
                onPressed: retry,
                style: FilledButton.styleFrom(
                  backgroundColor: colors.surfaceElevated,
                  foregroundColor: colors.textPrimary,
                  minimumSize: const Size(0, _retryHeight),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  tapTargetSize: MaterialTapTargetSize.padded,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  textStyle: NexoTypography.label.copyWith(fontSize: 13),
                ),
                child: Text(context.l10n.retry),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Confirmación breve (NEXO 3): aviso flotante con un visto, como «Gasto
/// registrado», en vez de un diálogo. Con [actionLabel] y [onAction] añade
/// una acción en el acento.
void showNexoConfirmation(
  BuildContext context, {
  required String message,
  String? actionLabel,
  VoidCallback? onAction,
}) {
  final NexoColors colors = context.colors;
  final String? label = actionLabel;
  final VoidCallback? action = onAction;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Row(
          children: <Widget>[
            Icon(LucideIcons.check, size: 18, color: colors.background),
            const SizedBox(width: NexoSizes.small + 2),
            Expanded(child: Text(message)),
          ],
        ),
        action: label != null && action != null
            ? SnackBarAction(label: label, onPressed: action)
            : null,
      ),
    );
}
