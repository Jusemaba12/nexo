/// Nombre con el que el resto del hogar ve a cada persona: entre 1 y
/// [displayNameMaxLength] caracteres sin contar los espacios de los
/// extremos, como la columna `profiles.display_name`.
library;

const int displayNameMaxLength = 60;

bool isValidDisplayName(String name) {
  final String trimmed = name.trim();
  return trimmed.isNotEmpty && trimmed.length <= displayNameMaxLength;
}
