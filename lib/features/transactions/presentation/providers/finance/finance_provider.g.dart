// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'finance_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Finanzas del hogar con sesión. Cada cambio vuelve a leer el resumen y los
/// movimientos del servidor, que es quien calcula las cifras. Al volver a la
/// app también, porque los correos del banco llegan mientras está cerrada.

@ProviderFor(FinanceController)
final financeControllerProvider = FinanceControllerProvider._();

/// Finanzas del hogar con sesión. Cada cambio vuelve a leer el resumen y los
/// movimientos del servidor, que es quien calcula las cifras. Al volver a la
/// app también, porque los correos del banco llegan mientras está cerrada.
final class FinanceControllerProvider
    extends $AsyncNotifierProvider<FinanceController, FinanceState> {
  /// Finanzas del hogar con sesión. Cada cambio vuelve a leer el resumen y los
  /// movimientos del servidor, que es quien calcula las cifras. Al volver a la
  /// app también, porque los correos del banco llegan mientras está cerrada.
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

String _$financeControllerHash() => r'444e40fbad991f22bd8dd3098179bb8de7414d26';

/// Finanzas del hogar con sesión. Cada cambio vuelve a leer el resumen y los
/// movimientos del servidor, que es quien calcula las cifras. Al volver a la
/// app también, porque los correos del banco llegan mientras está cerrada.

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
