// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_lock_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Bloqueo de la app: al abrirla con PIN empieza bloqueada, y `AppLockGate`
/// la vuelve a bloquear tras un rato en segundo plano.

@ProviderFor(AppLockController)
final appLockControllerProvider = AppLockControllerProvider._();

/// Bloqueo de la app: al abrirla con PIN empieza bloqueada, y `AppLockGate`
/// la vuelve a bloquear tras un rato en segundo plano.
final class AppLockControllerProvider
    extends $AsyncNotifierProvider<AppLockController, AppLockState> {
  /// Bloqueo de la app: al abrirla con PIN empieza bloqueada, y `AppLockGate`
  /// la vuelve a bloquear tras un rato en segundo plano.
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

String _$appLockControllerHash() => r'99cb3f51b8cc6becf28f76bdc79db234378490df';

/// Bloqueo de la app: al abrirla con PIN empieza bloqueada, y `AppLockGate`
/// la vuelve a bloquear tras un rato en segundo plano.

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
