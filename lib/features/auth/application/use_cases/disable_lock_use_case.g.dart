// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'disable_lock_use_case.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(disableLockUseCase)
final disableLockUseCaseProvider = DisableLockUseCaseProvider._();

final class DisableLockUseCaseProvider
    extends
        $FunctionalProvider<
          DisableLockUseCase,
          DisableLockUseCase,
          DisableLockUseCase
        >
    with $Provider<DisableLockUseCase> {
  DisableLockUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'disableLockUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$disableLockUseCaseHash();

  @$internal
  @override
  $ProviderElement<DisableLockUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  DisableLockUseCase create(Ref ref) {
    return disableLockUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DisableLockUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DisableLockUseCase>(value),
    );
  }
}

String _$disableLockUseCaseHash() =>
    r'6726d03127aa18d722aed95307cfe8f6b761c683';
