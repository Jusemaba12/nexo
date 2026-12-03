import 'package:flutter/widgets.dart';

/// Oculta el teclado al tocar fuera de un campo de texto, en cualquier
/// pantalla. Envuelve toda la app (`MaterialApp.builder`).
///
/// Los botones, campos y demás elementos que se pueden tocar ganan el gesto
/// (están más abajo en el árbol), así que siguen funcionando igual; solo
/// los toques en zonas sin acción quitan el foco.
class DismissKeyboard extends StatelessWidget {
  const DismissKeyboard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.translucent,
    // No es una acción: los lectores de pantalla no deben anunciar toda la
    // pantalla como un botón sin nombre.
    excludeFromSemantics: true,
    onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
    child: child,
  );
}
