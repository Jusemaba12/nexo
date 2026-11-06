// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'unique_key.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Clave aleatoria de 32 caracteres hexadecimales, p. ej. para que el
/// servidor no duplique una operación si se envía dos veces. Se sustituye en
/// los tests.

@ProviderFor(uniqueKey)
final uniqueKeyProvider = UniqueKeyProvider._();

/// Clave aleatoria de 32 caracteres hexadecimales, p. ej. para que el
/// servidor no duplique una operación si se envía dos veces. Se sustituye en
/// los tests.

final class UniqueKeyProvider
    extends
        $FunctionalProvider<
          String Function(),
          String Function(),
          String Function()
        >
    with $Provider<String Function()> {
  /// Clave aleatoria de 32 caracteres hexadecimales, p. ej. para que el
  /// servidor no duplique una operación si se envía dos veces. Se sustituye en
  /// los tests.
  UniqueKeyProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'uniqueKeyProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$uniqueKeyHash();

  @$internal
  @override
  $ProviderElement<String Function()> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  String Function() create(Ref ref) {
    return uniqueKey(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String Function() value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String Function()>(value),
    );
  }
}

String _$uniqueKeyHash() => r'be2a831cfdbc7c3588d463d95a7b31d54fd080a7';
