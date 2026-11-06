import 'dart:math';

import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'unique_key.g.dart';

final Random _random = Random.secure();

/// Clave aleatoria de 32 caracteres hexadecimales, p. ej. para que el
/// servidor no duplique una operación si se envía dos veces. Se sustituye en
/// los tests.
@Riverpod(keepAlive: true)
String Function() uniqueKey(Ref ref) =>
    () => <String>[
      for (int i = 0; i < 16; i++)
        _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ].join();
