/// Bancos y billeteras que NEXO reconoce por el nombre de la entidad de una
/// cuenta. Su identidad visual está en `bank_identity.dart`; una entidad
/// que no está aquí usa una identidad genérica y funciona igual.
///
/// Para añadir uno: un valor aquí con su nombre y sus formas de escribirlo,
/// y su color en `bank_identity.dart`.
enum Bank {
  bancolombia(
    displayName: 'Bancolombia',
    aliases: <List<String>>[
      <String>['bancolombia'],
    ],
  ),
  nu(
    displayName: 'Nu',
    aliases: <List<String>>[
      <String>['nu'],
      <String>['nubank'],
    ],
  ),
  nequi(
    displayName: 'Nequi',
    aliases: <List<String>>[
      <String>['nequi'],
    ],
  ),
  davivienda(
    displayName: 'Davivienda',
    aliases: <List<String>>[
      <String>['davivienda'],
    ],
  ),
  daviplata(
    displayName: 'DaviPlata',
    aliases: <List<String>>[
      <String>['daviplata'],
    ],
  ),
  bbva(
    displayName: 'BBVA',
    aliases: <List<String>>[
      <String>['bbva'],
    ],
  ),
  bogota(
    displayName: 'Banco de Bogotá',
    aliases: <List<String>>[
      <String>['bogota'],
    ],
  ),
  colpatria(
    displayName: 'Scotiabank Colpatria',
    aliases: <List<String>>[
      <String>['colpatria'],
      <String>['scotiabank'],
    ],
  ),
  itau(
    displayName: 'Itaú',
    aliases: <List<String>>[
      <String>['itau'],
    ],
  ),
  occidente(
    displayName: 'Banco de Occidente',
    aliases: <List<String>>[
      <String>['occidente'],
    ],
  ),
  lulo(
    displayName: 'Lulo Bank',
    aliases: <List<String>>[
      <String>['lulo'],
    ],
  ),
  falabella(
    displayName: 'Banco Falabella',
    aliases: <List<String>>[
      <String>['falabella'],
    ],
  );

  const Bank({required this.displayName, required this._aliases});

  /// Nombre con el que se muestra y se guarda al elegirlo.
  final String displayName;

  /// Palabras seguidas que lo identifican, ya normalizadas.
  final List<List<String>> _aliases;

  bool _matches(List<String> words) {
    for (final List<String> alias in _aliases) {
      for (int i = 0; i + alias.length <= words.length; i++) {
        bool all = true;
        for (int j = 0; j < alias.length; j++) {
          if (words[i + j] != alias[j]) {
            all = false;
            break;
          }
        }
        if (all) return true;
      }
    }
    return false;
  }
}

const Map<String, String> _accents = <String, String>{
  'á': 'a',
  'é': 'e',
  'í': 'i',
  'ó': 'o',
  'ú': 'u',
  'ü': 'u',
  'ñ': 'n',
};

/// Palabras en minúsculas, sin tildes ni signos.
List<String> _words(String text) {
  final StringBuffer buffer = StringBuffer();
  for (final String char in text.toLowerCase().split('')) {
    buffer.write(_accents[char] ?? char);
  }
  return buffer
      .toString()
      .split(RegExp('[^a-z0-9]+'))
      .where((String w) => w.isNotEmpty)
      .toList();
}

/// El banco de una entidad escrita a mano («Bancolombia», «nu colombia»,
/// «Banco de Bogotá»), o nulo si no se reconoce. Compara palabras
/// completas: «Nu» no se confunde con una palabra que solo la contenga.
Bank? bankFromInstitution(String institution) {
  final List<String> words = _words(institution);
  if (words.isEmpty) return null;
  for (final Bank bank in Bank.values) {
    if (bank._matches(words)) return bank;
  }
  return null;
}
