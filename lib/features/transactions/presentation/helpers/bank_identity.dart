import 'package:flutter/material.dart';
import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/domain/services/bank_catalog.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';

/// Identidad visual de un banco: su color de marca, el color del texto
/// encima (con contraste de al menos 4,5:1, lo comprueba
/// `bank_identity_test.dart`) y la marca corta que va en el círculo.
@immutable
class BankIdentity {
  const BankIdentity({
    required this.name,
    required this.color,
    required this.onColor,
    required this.mark,
  });

  /// Nombre de la entidad tal como se muestra (también para lectores de
  /// pantalla: la cuenta nunca se reconoce solo por el color).
  final String name;
  final Color color;
  final Color onColor;
  final String mark;
}

/// Colores de marca de cada banco del catálogo. Aproximados a los públicos
/// de cada entidad; un banco nuevo se añade aquí y en `bank_catalog.dart`.
const Map<Bank, ({Color color, Color onColor, String mark})>
_brands = <Bank, ({Color color, Color onColor, String mark})>{
  Bank.bancolombia: (
    color: Color(0xFFFDDA24),
    onColor: Color(0xFF2C2A29),
    mark: 'B',
  ),
  Bank.nu: (color: Color(0xFF820AD1), onColor: Colors.white, mark: 'nu'),
  Bank.nequi: (color: Color(0xFF200020), onColor: Colors.white, mark: 'N'),
  Bank.davivienda: (color: Color(0xFFE31B23), onColor: Colors.white, mark: 'D'),
  Bank.daviplata: (color: Color(0xFFD71920), onColor: Colors.white, mark: 'DP'),
  Bank.bbva: (color: Color(0xFF001391), onColor: Colors.white, mark: 'BB'),
  Bank.bogota: (color: Color(0xFF003DA5), onColor: Colors.white, mark: 'BdB'),
  Bank.colpatria: (color: Color(0xFFD8101A), onColor: Colors.white, mark: 'S'),
  Bank.itau: (color: Color(0xFFEC7000), onColor: Color(0xFF14143C), mark: 'it'),
  Bank.occidente: (color: Color(0xFF00539B), onColor: Colors.white, mark: 'O'),
  Bank.lulo: (color: Color(0xFFCCFF00), onColor: Colors.black, mark: 'L'),
  Bank.falabella: (color: Color(0xFF007937), onColor: Colors.white, mark: 'F'),
};

/// Identidad de un banco del catálogo.
BankIdentity bankIdentityOf(Bank bank) {
  final ({Color color, Color onColor, String mark}) brand = _brands[bank]!;
  return BankIdentity(
    name: bank.displayName,
    color: brand.color,
    onColor: brand.onColor,
    mark: brand.mark,
  );
}

/// Identidad de una cuenta según su entidad. Si la entidad no está en el
/// catálogo (o está vacía, como el efectivo) se usa la genérica de NEXO
/// con las iniciales de la entidad o, sin entidad, del nombre.
BankIdentity accountIdentity({
  required FinancialAccount account,
  required NexoColors colors,
}) {
  final Bank? bank = bankFromInstitution(account.institution);
  if (bank != null) return bankIdentityOf(bank);
  final String source = account.institution.trim().isEmpty
      ? account.name
      : account.institution;
  return BankIdentity(
    name: account.institution.trim(),
    color: colors.avatarBackground,
    onColor: colors.onAvatar,
    mark: _initials(source),
  );
}

String _initials(String text) {
  final List<String> words = text
      .trim()
      .split(RegExp(r'\s+'))
      .where((String w) => w.isNotEmpty && w.runes.isNotEmpty)
      .toList();
  if (words.isEmpty) return '·';
  final String first = String.fromCharCode(words.first.runes.first);
  if (words.length == 1) return first.toUpperCase();
  return (first + String.fromCharCode(words[1].runes.first)).toUpperCase();
}

/// Chip dorado de las tarjetas de cuenta (`account_card.dart`), igual en
/// todos los bancos.
const Color cardChipColor = Color(0xFFF7C653);

/// Líneas de contacto del chip.
const Color cardChipLineColor = Color(0xFFE2A93B);

/// Brillo de las tarjetas de cuenta: aclara el degradado y dibuja las ondas.
const Color cardHighlightColor = Color(0xFFFFFFFF);
