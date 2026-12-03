// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'amount_privacy_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Si las cifras de Inicio están ocultas (el ojo del encabezado). Cambia
/// al momento y se guarda en el teléfono; si no se puede guardar, vale
/// hasta cerrar la app.

@ProviderFor(AmountPrivacyController)
final amountPrivacyControllerProvider = AmountPrivacyControllerProvider._();

/// Si las cifras de Inicio están ocultas (el ojo del encabezado). Cambia
/// al momento y se guarda en el teléfono; si no se puede guardar, vale
/// hasta cerrar la app.
final class AmountPrivacyControllerProvider
    extends $NotifierProvider<AmountPrivacyController, bool> {
  /// Si las cifras de Inicio están ocultas (el ojo del encabezado). Cambia
  /// al momento y se guarda en el teléfono; si no se puede guardar, vale
  /// hasta cerrar la app.
  AmountPrivacyControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'amountPrivacyControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$amountPrivacyControllerHash();

  @$internal
  @override
  AmountPrivacyController create() => AmountPrivacyController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$amountPrivacyControllerHash() =>
    r'0a6385fa338ce459c98b4669e5109a22d6afb0ec';

/// Si las cifras de Inicio están ocultas (el ojo del encabezado). Cambia
/// al momento y se guarda en el teléfono; si no se puede guardar, vale
/// hasta cerrar la app.

abstract class _$AmountPrivacyController extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
