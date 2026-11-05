// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'household_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// El hogar de la cuenta con sesión; nulo sin sesión o si aún no tiene. Se
/// vuelve a leer al entrar o salir.

@ProviderFor(HouseholdController)
final householdControllerProvider = HouseholdControllerProvider._();

/// El hogar de la cuenta con sesión; nulo sin sesión o si aún no tiene. Se
/// vuelve a leer al entrar o salir.
final class HouseholdControllerProvider
    extends $AsyncNotifierProvider<HouseholdController, Household?> {
  /// El hogar de la cuenta con sesión; nulo sin sesión o si aún no tiene. Se
  /// vuelve a leer al entrar o salir.
  HouseholdControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'householdControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$householdControllerHash();

  @$internal
  @override
  HouseholdController create() => HouseholdController();
}

String _$householdControllerHash() =>
    r'2dfbdffd85af4d728e5ed40b0bd024bc41f98e52';

/// El hogar de la cuenta con sesión; nulo sin sesión o si aún no tiene. Se
/// vuelve a leer al entrar o salir.

abstract class _$HouseholdController extends $AsyncNotifier<Household?> {
  FutureOr<Household?> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<Household?>, Household?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<Household?>, Household?>,
              AsyncValue<Household?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
