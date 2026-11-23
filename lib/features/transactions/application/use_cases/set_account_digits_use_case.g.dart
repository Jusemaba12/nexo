// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'set_account_digits_use_case.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(setAccountDigitsUseCase)
final setAccountDigitsUseCaseProvider = SetAccountDigitsUseCaseProvider._();

final class SetAccountDigitsUseCaseProvider
    extends
        $FunctionalProvider<
          SetAccountDigitsUseCase,
          SetAccountDigitsUseCase,
          SetAccountDigitsUseCase
        >
    with $Provider<SetAccountDigitsUseCase> {
  SetAccountDigitsUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'setAccountDigitsUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$setAccountDigitsUseCaseHash();

  @$internal
  @override
  $ProviderElement<SetAccountDigitsUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SetAccountDigitsUseCase create(Ref ref) {
    return setAccountDigitsUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SetAccountDigitsUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SetAccountDigitsUseCase>(value),
    );
  }
}

String _$setAccountDigitsUseCaseHash() =>
    r'5272052a19d9ac76275f8e44e1a6b46937489098';
