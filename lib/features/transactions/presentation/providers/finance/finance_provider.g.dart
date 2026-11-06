// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'finance_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Finanzas del hogar con sesión. Cada cambio vuelve a leer el resumen y los
/// movimientos del servidor, que es quien calcula las cifras.

@ProviderFor(FinanceController)
final financeControllerProvider = FinanceControllerProvider._();

/// Finanzas del hogar con sesión. Cada cambio vuelve a leer el resumen y los
/// movimientos del servidor, que es quien calcula las cifras.
final class FinanceControllerProvider
    extends $AsyncNotifierProvider<FinanceController, FinanceState> {
  /// Finanzas del hogar con sesión. Cada cambio vuelve a leer el resumen y los
  /// movimientos del servidor, que es quien calcula las cifras.
  FinanceControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'financeControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$financeControllerHash();

  @$internal
  @override
  FinanceController create() => FinanceController();
}

String _$financeControllerHash() => r'ba21cef2786bf1bd9eda7d4624ec3b5deb9c9425';

/// Finanzas del hogar con sesión. Cada cambio vuelve a leer el resumen y los
/// movimientos del servidor, que es quien calcula las cifras.

abstract class _$FinanceController extends $AsyncNotifier<FinanceState> {
  FutureOr<FinanceState> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<FinanceState>, FinanceState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<FinanceState>, FinanceState>,
              AsyncValue<FinanceState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
