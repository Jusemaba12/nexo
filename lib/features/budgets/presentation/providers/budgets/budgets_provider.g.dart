// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'budgets_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Presupuestos del mes. Se vuelven a leer con las finanzas: un movimiento
/// nuevo cambia lo gastado.

@ProviderFor(BudgetsController)
final budgetsControllerProvider = BudgetsControllerProvider._();

/// Presupuestos del mes. Se vuelven a leer con las finanzas: un movimiento
/// nuevo cambia lo gastado.
final class BudgetsControllerProvider
    extends $AsyncNotifierProvider<BudgetsController, BudgetOverview> {
  /// Presupuestos del mes. Se vuelven a leer con las finanzas: un movimiento
  /// nuevo cambia lo gastado.
  BudgetsControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'budgetsControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$budgetsControllerHash();

  @$internal
  @override
  BudgetsController create() => BudgetsController();
}

String _$budgetsControllerHash() => r'65744f93d4178f23b84d2fef8ab7eac95f34fecf';

/// Presupuestos del mes. Se vuelven a leer con las finanzas: un movimiento
/// nuevo cambia lo gastado.

abstract class _$BudgetsController extends $AsyncNotifier<BudgetOverview> {
  FutureOr<BudgetOverview> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<BudgetOverview>, BudgetOverview>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<BudgetOverview>, BudgetOverview>,
              AsyncValue<BudgetOverview>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
