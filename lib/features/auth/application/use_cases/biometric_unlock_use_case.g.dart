// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'biometric_unlock_use_case.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(biometricUnlockUseCase)
final biometricUnlockUseCaseProvider = BiometricUnlockUseCaseProvider._();

final class BiometricUnlockUseCaseProvider
    extends
        $FunctionalProvider<
          BiometricUnlockUseCase,
          BiometricUnlockUseCase,
          BiometricUnlockUseCase
        >
    with $Provider<BiometricUnlockUseCase> {
  BiometricUnlockUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'biometricUnlockUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$biometricUnlockUseCaseHash();

  @$internal
  @override
  $ProviderElement<BiometricUnlockUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  BiometricUnlockUseCase create(Ref ref) {
    return biometricUnlockUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BiometricUnlockUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BiometricUnlockUseCase>(value),
    );
  }
}

String _$biometricUnlockUseCaseHash() =>
    r'c54089f60e35cde5d60a29a147a5561209e3d9df';
