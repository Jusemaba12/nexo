import 'package:flutter/material.dart';
import 'package:nexo/features/transactions/presentation/helpers/bank_identity.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';

/// Círculo con el color y la marca corta del banco de una cuenta. Lleva el
/// nombre de la entidad para los lectores de pantalla.
class BankMark extends StatelessWidget {
  const BankMark({super.key, required this.identity, this.size = 40});

  final BankIdentity identity;
  final double size;

  @override
  Widget build(BuildContext context) {
    final double fontSize = switch (identity.mark.length) {
      1 => size * 0.45,
      2 => size * 0.36,
      _ => size * 0.28,
    };
    return Semantics(
      label: identity.name.isEmpty ? null : identity.name,
      excludeSemantics: true,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: identity.color,
          shape: BoxShape.circle,
        ),
        child: Text(
          identity.mark,
          maxLines: 1,
          style: NexoTypography.button.copyWith(
            color: identity.onColor,
            fontSize: fontSize,
            height: 1,
          ),
        ),
      ),
    );
  }
}
