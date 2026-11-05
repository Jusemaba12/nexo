/// Modo de color elegido en Ajustes. Oscuro por defecto (especificación
/// §4.3).
enum Appearance {
  dark,
  light,
  system;

  static const Appearance initial = Appearance.dark;
}
