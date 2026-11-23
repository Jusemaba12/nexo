// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'obligations_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Obligaciones activas. Se vuelven a leer con las finanzas: un movimiento
/// nuevo puede ser el pago de alguna.

@ProviderFor(ObligationsController)
final obligationsControllerProvider = ObligationsControllerProvider._();

/// Obligaciones activas. Se vuelven a leer con las finanzas: un movimiento
/// nuevo puede ser el pago de alguna.
final class ObligationsControllerProvider
    extends $AsyncNotifierProvider<ObligationsController, List<Obligation>> {
  /// Obligaciones activas. Se vuelven a leer con las finanzas: un movimiento
  /// nuevo puede ser el pago de alguna.
  ObligationsControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'obligationsControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$obligationsControllerHash();

  @$internal
  @override
  ObligationsController create() => ObligationsController();
}

String _$obligationsControllerHash() =>
    r'0b451367e762c9b086fa0fc0e847e1645c912138';

/// Obligaciones activas. Se vuelven a leer con las finanzas: un movimiento
/// nuevo puede ser el pago de alguna.

abstract class _$ObligationsController
    extends $AsyncNotifier<List<Obligation>> {
  FutureOr<List<Obligation>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<List<Obligation>>, List<Obligation>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<Obligation>>, List<Obligation>>,
              AsyncValue<List<Obligation>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
