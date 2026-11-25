import 'package:flutter/material.dart';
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
