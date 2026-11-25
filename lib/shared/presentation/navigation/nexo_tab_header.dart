import 'package:flutter/material.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/presentation/navigation/nexo_drawer.dart';
import 'package:nexo/shared/presentation/widgets/nexo_screen_header.dart';

/// Encabezado de una pestaña como en el Figma: arriba una fila con el botón
/// del menú y, si hay, la acción de la pantalla; debajo, el título y el
/// subtítulo alineados con el contenido.
class NexoTabHeader extends StatelessWidget {
  const NexoTabHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.action,
  });

  final String title;
  final String? subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      SizedBox(
        height: NexoSizes.avatar,
        child: Row(
          children: <Widget>[const NexoMenuButton(), const Spacer(), ?action],
        ),
      ),
      const SizedBox(height: NexoSizes.gap),
      NexoScreenHeader(title: title, subtitle: subtitle),
    ],
  );
}
