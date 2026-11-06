/// Nombre de una cuenta: entre 1 y [accountNameMaxLength] caracteres sin los
/// espacios de los extremos, como en `financial_accounts`.
library;

const int accountNameMaxLength = 60;

bool isValidAccountName(String name) {
  final String trimmed = name.trim();
  return trimmed.isNotEmpty && trimmed.length <= accountNameMaxLength;
}
