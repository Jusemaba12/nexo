// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'verify_pin_use_case.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(verifyPinUseCase)
final verifyPinUseCaseProvider = VerifyPinUseCaseProvider._();

final class VerifyPinUseCaseProvider
    extends
        $FunctionalProvider<
          VerifyPinUseCase,
          VerifyPinUseCase,
          VerifyPinUseCase
        >
    with $Provider<VerifyPinUseCase> {
  VerifyPinUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'verifyPinUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$verifyPinUseCaseHash();

  @$internal
  @override
  $ProviderElement<VerifyPinUseCase> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  VerifyPinUseCase create(Ref ref) {
    return verifyPinUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(VerifyPinUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<VerifyPinUseCase>(value),
    );
  }
}

String _$verifyPinUseCaseHash() => r'e4f08b939ff1513ec470e336e1837cfd9744ed67';
