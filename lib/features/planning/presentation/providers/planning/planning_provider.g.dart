// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'planning_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Dinero disponible e ingresos esperados. Se recalcula cuando cambian las
/// finanzas, los pagos fijos o las metas.

@ProviderFor(PlanningController)
final planningControllerProvider = PlanningControllerProvider._();

/// Dinero disponible e ingresos esperados. Se recalcula cuando cambian las
/// finanzas, los pagos fijos o las metas.
final class PlanningControllerProvider
    extends $AsyncNotifierProvider<PlanningController, PlanningState?> {
  /// Dinero disponible e ingresos esperados. Se recalcula cuando cambian las
  /// finanzas, los pagos fijos o las metas.
  PlanningControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'planningControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$planningControllerHash();

  @$internal
  @override
  PlanningController create() => PlanningController();
}

String _$planningControllerHash() =>
    r'1c3431f15b45435c6c177708743511da44851523';

/// Dinero disponible e ingresos esperados. Se recalcula cuando cambian las
/// finanzas, los pagos fijos o las metas.

abstract class _$PlanningController extends $AsyncNotifier<PlanningState?> {
  FutureOr<PlanningState?> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<PlanningState?>, PlanningState?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<PlanningState?>, PlanningState?>,
              AsyncValue<PlanningState?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
