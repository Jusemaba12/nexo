// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'change_pin_use_case.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(changePinUseCase)
final changePinUseCaseProvider = ChangePinUseCaseProvider._();

final class ChangePinUseCaseProvider
    extends
        $FunctionalProvider<
          ChangePinUseCase,
          ChangePinUseCase,
          ChangePinUseCase
        >
    with $Provider<ChangePinUseCase> {
  ChangePinUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'changePinUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$changePinUseCaseHash();

  @$internal
  @override
  $ProviderElement<ChangePinUseCase> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ChangePinUseCase create(Ref ref) {
    return changePinUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ChangePinUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ChangePinUseCase>(value),
    );
  }
}

String _$changePinUseCaseHash() => r'e920111ec6a5ff38c9219c18922cd0324ed97bd7';
