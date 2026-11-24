// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'projection_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Proyección del saldo; nula sin servidor. Se vuelve a pedir cuando cambia
/// el disponible (movimientos, pagos fijos, metas, ingresos, repartos).

@ProviderFor(ProjectionController)
final projectionControllerProvider = ProjectionControllerProvider._();

/// Proyección del saldo; nula sin servidor. Se vuelve a pedir cuando cambia
/// el disponible (movimientos, pagos fijos, metas, ingresos, repartos).
final class ProjectionControllerProvider
    extends $AsyncNotifierProvider<ProjectionController, Projection?> {
  /// Proyección del saldo; nula sin servidor. Se vuelve a pedir cuando cambia
  /// el disponible (movimientos, pagos fijos, metas, ingresos, repartos).
  ProjectionControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'projectionControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$projectionControllerHash();

  @$internal
  @override
  ProjectionController create() => ProjectionController();
}

String _$projectionControllerHash() =>
    r'c182299566ca6d42a26788fe988a0ca74f2c6d06';

/// Proyección del saldo; nula sin servidor. Se vuelve a pedir cuando cambia
/// el disponible (movimientos, pagos fijos, metas, ingresos, repartos).

abstract class _$ProjectionController extends $AsyncNotifier<Projection?> {
  FutureOr<Projection?> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<Projection?>, Projection?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<Projection?>, Projection?>,
              AsyncValue<Projection?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
