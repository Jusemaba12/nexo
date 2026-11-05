// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_router.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Router de la app. Lleva a entrar, al aviso de privacidad o a crear el
/// hogar según haga falta (`entryRedirect`). El bloqueo con PIN no pasa por
/// el router: lo pone `AppLockGate` encima de todo.

@ProviderFor(appRouter)
final appRouterProvider = AppRouterProvider._();

/// Router de la app. Lleva a entrar, al aviso de privacidad o a crear el
/// hogar según haga falta (`entryRedirect`). El bloqueo con PIN no pasa por
/// el router: lo pone `AppLockGate` encima de todo.

final class AppRouterProvider
    extends $FunctionalProvider<GoRouter, GoRouter, GoRouter>
    with $Provider<GoRouter> {
  /// Router de la app. Lleva a entrar, al aviso de privacidad o a crear el
  /// hogar según haga falta (`entryRedirect`). El bloqueo con PIN no pasa por
  /// el router: lo pone `AppLockGate` encima de todo.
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

String _$appRouterHash() => r'fbf3a0d604da0a3e471422f1ef049cc78e8c11a8';
