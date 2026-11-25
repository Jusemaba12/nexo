// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_version.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Versión instalada («0.1.0 (1)»), o nula si el sistema no la da (en los
/// tests no hay plataforma). Se muestra al pie del menú lateral.

@ProviderFor(appVersion)
final appVersionProvider = AppVersionProvider._();

/// Versión instalada («0.1.0 (1)»), o nula si el sistema no la da (en los
/// tests no hay plataforma). Se muestra al pie del menú lateral.

final class AppVersionProvider
    extends $FunctionalProvider<AsyncValue<String?>, String?, FutureOr<String?>>
    with $FutureModifier<String?>, $FutureProvider<String?> {
  /// Versión instalada («0.1.0 (1)»), o nula si el sistema no la da (en los
  /// tests no hay plataforma). Se muestra al pie del menú lateral.
  AppVersionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appVersionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appVersionHash();

  @$internal
  @override
  $FutureProviderElement<String?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<String?> create(Ref ref) {
    return appVersion(ref);
  }
}

String _$appVersionHash() => r'f49c927b81c6adf13e5ac95b016bd1b83eafc93f';
