// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'set_up_pin_use_case.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(setUpPinUseCase)
final setUpPinUseCaseProvider = SetUpPinUseCaseProvider._();

final class SetUpPinUseCaseProvider
    extends
        $FunctionalProvider<SetUpPinUseCase, SetUpPinUseCase, SetUpPinUseCase>
    with $Provider<SetUpPinUseCase> {
  SetUpPinUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'setUpPinUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$setUpPinUseCaseHash();

  @$internal
  @override
  $ProviderElement<SetUpPinUseCase> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SetUpPinUseCase create(Ref ref) {
    return setUpPinUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SetUpPinUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SetUpPinUseCase>(value),
    );
  }
}

String _$setUpPinUseCaseHash() => r'd8ae15e63148c00fd9b8e413d9595f8bac14d23c';
