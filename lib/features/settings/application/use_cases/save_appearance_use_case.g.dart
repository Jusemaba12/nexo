// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'save_appearance_use_case.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(saveAppearanceUseCase)
final saveAppearanceUseCaseProvider = SaveAppearanceUseCaseProvider._();

final class SaveAppearanceUseCaseProvider
    extends
        $FunctionalProvider<
          SaveAppearanceUseCase,
          SaveAppearanceUseCase,
          SaveAppearanceUseCase
        >
    with $Provider<SaveAppearanceUseCase> {
  SaveAppearanceUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'saveAppearanceUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$saveAppearanceUseCaseHash();

  @$internal
  @override
  $ProviderElement<SaveAppearanceUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SaveAppearanceUseCase create(Ref ref) {
    return saveAppearanceUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SaveAppearanceUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SaveAppearanceUseCase>(value),
    );
  }
}

String _$saveAppearanceUseCaseHash() =>
    r'b02fae6f78749a1a19bd6d6ef21b55788082c0f3';
