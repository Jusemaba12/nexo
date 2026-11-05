import 'package:flutter/material.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';

/// Abre una hoja inferior con [title] y [child], con los márgenes del
/// diseño. Devuelve lo que pase `Navigator.pop`.
Future<T?> showNexoBottomSheet<T>({
  required BuildContext context,
  required String title,
  required Widget child,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  // Por encima de la barra flotante de las pestañas, que vive fuera del
  // navegador de cada pestaña.
  useRootNavigator: true,
  builder: (BuildContext context) =>
      NexoBottomSheet(title: title, child: child),
);

/// Contenido de una hoja inferior: título y cuerpo desplazable.
class NexoBottomSheet extends StatelessWidget {
  const NexoBottomSheet({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        NexoSizes.gutter,
        0,
        NexoSizes.gutter,
        NexoSizes.blockGap,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Semantics(
            header: true,
            child: Text(
              title,
              style: NexoTypography.cardTitle.copyWith(
                color: context.colors.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: NexoSizes.blockGap),
          child,
        ],
      ),
    ),
  );
}
