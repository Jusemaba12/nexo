// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'appearance_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Apariencia actual de la app. Cambia en cuanto se guarda.

@ProviderFor(AppearanceController)
final appearanceControllerProvider = AppearanceControllerProvider._();

/// Apariencia actual de la app. Cambia en cuanto se guarda.
final class AppearanceControllerProvider
    extends $NotifierProvider<AppearanceController, Appearance> {
  /// Apariencia actual de la app. Cambia en cuanto se guarda.
  AppearanceControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appearanceControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appearanceControllerHash();

  @$internal
  @override
  AppearanceController create() => AppearanceController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Appearance value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Appearance>(value),
    );
  }
}

String _$appearanceControllerHash() =>
    r'b3ea60f1e79f9d38b6b061acdaa6aafb97415301';

/// Apariencia actual de la app. Cambia en cuanto se guarda.

abstract class _$AppearanceController extends $Notifier<Appearance> {
  Appearance build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Appearance, Appearance>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Appearance, Appearance>,
              Appearance,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
