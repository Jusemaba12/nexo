// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'loans_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Préstamos del hogar; nulo sin hogar. Cada acción que mueve dinero vuelve
/// a leer los préstamos y las finanzas (cambian los saldos).

@ProviderFor(LoansController)
final loansControllerProvider = LoansControllerProvider._();

/// Préstamos del hogar; nulo sin hogar. Cada acción que mueve dinero vuelve
/// a leer los préstamos y las finanzas (cambian los saldos).
final class LoansControllerProvider
    extends $AsyncNotifierProvider<LoansController, LoansOverview?> {
  /// Préstamos del hogar; nulo sin hogar. Cada acción que mueve dinero vuelve
  /// a leer los préstamos y las finanzas (cambian los saldos).
  LoansControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'loansControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$loansControllerHash();

  @$internal
  @override
  LoansController create() => LoansController();
}

String _$loansControllerHash() => r'bdd18f822e972f77b59ec39d43eb189bd07022f0';

/// Préstamos del hogar; nulo sin hogar. Cada acción que mueve dinero vuelve
/// a leer los préstamos y las finanzas (cambian los saldos).

abstract class _$LoansController extends $AsyncNotifier<LoansOverview?> {
  FutureOr<LoansOverview?> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<LoansOverview?>, LoansOverview?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<LoansOverview?>, LoansOverview?>,
              AsyncValue<LoansOverview?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
