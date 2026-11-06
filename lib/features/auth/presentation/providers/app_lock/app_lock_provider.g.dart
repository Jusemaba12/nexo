// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_lock_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Bloqueo de la app. El PIN es obligatorio: el router lleva a crearlo
/// (`PinSetupScreen`) si falta. Con PIN, la app empieza bloqueada y
/// `AppLockGate` la vuelve a bloquear tras un rato en segundo plano o al
/// cerrar sesión ([lock]).

@ProviderFor(AppLockController)
final appLockControllerProvider = AppLockControllerProvider._();

/// Bloqueo de la app. El PIN es obligatorio: el router lleva a crearlo
/// (`PinSetupScreen`) si falta. Con PIN, la app empieza bloqueada y
/// `AppLockGate` la vuelve a bloquear tras un rato en segundo plano o al
/// cerrar sesión ([lock]).
final class AppLockControllerProvider
    extends $AsyncNotifierProvider<AppLockController, AppLockState> {
  /// Bloqueo de la app. El PIN es obligatorio: el router lleva a crearlo
  /// (`PinSetupScreen`) si falta. Con PIN, la app empieza bloqueada y
  /// `AppLockGate` la vuelve a bloquear tras un rato en segundo plano o al
  /// cerrar sesión ([lock]).
  AppLockControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appLockControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appLockControllerHash();

  @$internal
  @override
  AppLockController create() => AppLockController();
}

String _$appLockControllerHash() => r'bcbd12266407b013cdf962fe687e36e21c6bc581';

/// Bloqueo de la app. El PIN es obligatorio: el router lleva a crearlo
/// (`PinSetupScreen`) si falta. Con PIN, la app empieza bloqueada y
/// `AppLockGate` la vuelve a bloquear tras un rato en segundo plano o al
/// cerrar sesión ([lock]).

abstract class _$AppLockController extends $AsyncNotifier<AppLockState> {
  FutureOr<AppLockState> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<AppLockState>, AppLockState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<AppLockState>, AppLockState>,
              AsyncValue<AppLockState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
