// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'read_appearance_use_case.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(readAppearanceUseCase)
final readAppearanceUseCaseProvider = ReadAppearanceUseCaseProvider._();

final class ReadAppearanceUseCaseProvider
    extends
        $FunctionalProvider<
          ReadAppearanceUseCase,
          ReadAppearanceUseCase,
          ReadAppearanceUseCase
        >
    with $Provider<ReadAppearanceUseCase> {
  ReadAppearanceUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'readAppearanceUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$readAppearanceUseCaseHash();

  @$internal
  @override
  $ProviderElement<ReadAppearanceUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ReadAppearanceUseCase create(Ref ref) {
    return readAppearanceUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReadAppearanceUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReadAppearanceUseCase>(value),
    );
  }
}

String _$readAppearanceUseCaseHash() =>
    r'4fda9607443ecfc236f9e87e690d1dbcfd642cec';
