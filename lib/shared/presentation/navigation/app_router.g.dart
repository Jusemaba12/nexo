// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_router.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Router de la app. Lleva a entrar, al aviso de privacidad, a crear el PIN
/// o a crear el hogar según haga falta (`entryRedirect`). Pedir el PIN al
/// abrir no pasa por el router: lo pone `AppLockGate` encima de todo.

@ProviderFor(appRouter)
final appRouterProvider = AppRouterProvider._();

/// Router de la app. Lleva a entrar, al aviso de privacidad, a crear el PIN
/// o a crear el hogar según haga falta (`entryRedirect`). Pedir el PIN al
/// abrir no pasa por el router: lo pone `AppLockGate` encima de todo.

final class AppRouterProvider
    extends $FunctionalProvider<GoRouter, GoRouter, GoRouter>
    with $Provider<GoRouter> {
  /// Router de la app. Lleva a entrar, al aviso de privacidad, a crear el PIN
  /// o a crear el hogar según haga falta (`entryRedirect`). Pedir el PIN al
  /// abrir no pasa por el router: lo pone `AppLockGate` encima de todo.
  AppRouterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appRouterProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appRouterHash();

  @$internal
  @override
  $ProviderElement<GoRouter> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GoRouter create(Ref ref) {
    return appRouter(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GoRouter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GoRouter>(value),
    );
  }
}

String _$appRouterHash() => r'38f798b5a84a3cdc6b325fe750edee52a3869176';
