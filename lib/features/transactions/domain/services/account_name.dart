/// Nombre de una cuenta: entre 1 y [accountNameMaxLength] caracteres sin los
/// espacios de los extremos, como en `financial_accounts`.
library;

import 'package:nexo/features/transactions/domain/entities/financial_account.dart';

const int accountNameMaxLength = 60;

bool isValidAccountName(String name) {
  final String trimmed = name.trim();
  return trimmed.isNotEmpty && trimmed.length <= accountNameMaxLength;
}

/// Nombre propio de la categoría listo para guardar: sin espacios en los
/// extremos en «otra» y vacío en las demás. Nulo si pasa de
/// [accountCategoryLabelMaxLength] caracteres.
String? normalizedCategoryLabel({
  required AccountCategory category,
  required String label,
}) {
  if (category != AccountCategory.other) return '';
  final String trimmed = label.trim();
  return trimmed.length > accountCategoryLabelMaxLength ? null : trimmed;
}
