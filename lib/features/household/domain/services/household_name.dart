/// Nombre del hogar: entre 1 y [householdNameMaxLength] caracteres sin
/// contar los espacios de los extremos, como en la tabla `households`.
library;

const int householdNameMaxLength = 60;

bool isValidHouseholdName(String name) {
  final String trimmed = name.trim();
  return trimmed.isNotEmpty && trimmed.length <= householdNameMaxLength;
}
