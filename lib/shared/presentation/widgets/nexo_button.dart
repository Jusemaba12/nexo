import 'package:flutter/material.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';

/// Acción principal de una pantalla. Con [loading] se desactiva y muestra
/// un indicador, para no enviar dos veces.
class NexoPrimaryButton extends StatelessWidget {
  const NexoPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: loading ? null : onPressed,
    child: _ButtonContent(label: label, icon: icon, loading: loading),
  );
}

/// Acción secundaria: superficie destacada, sin borde.
class NexoSecondaryButton extends StatelessWidget {
  const NexoSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;

  @override
  Widget build(BuildContext context) => OutlinedButton(
    onPressed: loading ? null : onPressed,
    child: _ButtonContent(label: label, icon: icon, loading: loading),
  );
}

/// Enlace (NEXO 3): texto en el acento, sin fondo. Para acciones ligeras
/// junto a un título, como «Ver todos» o «Más detalles».
class NexoLinkButton extends StatelessWidget {
  const NexoLinkButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;

  /// Icono después del texto (por ejemplo, la flecha de «Más detalles»).
  final IconData? icon;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onPressed,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
        if (icon case final IconData icon?) ...<Widget>[
          const SizedBox(width: 6),
          Icon(icon, size: NexoSizes.iconSmall),
        ],
      ],
    ),
  );
}

/// Acción que borra o deshace algo (NEXO 3): texto rojo, sin fondo, para
/// que no compita con la acción principal.
class NexoDestructiveButton extends StatelessWidget {
  const NexoDestructiveButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;

  static const double _height = 40;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: loading ? null : onPressed,
    style: TextButton.styleFrom(
      foregroundColor: context.colors.error,
      disabledForegroundColor: context.colors.textSecondary,
      minimumSize: const Size(48, _height),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(NexoSizes.radiusAvatar),
      ),
    ),
    child: _ButtonContent(label: label, icon: null, loading: loading),
  );
}

class _ButtonContent extends StatelessWidget {
  const _ButtonContent({
    required this.label,
    required this.icon,
    required this.loading,
  });

  final String label;
  final IconData? icon;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return Semantics(
        label: label,
        child: const SizedBox.square(
          dimension: 22,
          child: CircularProgressIndicator(strokeWidth: 2.5),
        ),
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (icon case final IconData icon?) ...<Widget>[
          Icon(icon, size: 22),
          const SizedBox(width: NexoSizes.small),
        ],
        Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
      ],
    );
  }
}
