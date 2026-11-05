// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'read_household_use_case.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(readHouseholdUseCase)
final readHouseholdUseCaseProvider = ReadHouseholdUseCaseProvider._();

final class ReadHouseholdUseCaseProvider
    extends
        $FunctionalProvider<
          ReadHouseholdUseCase,
          ReadHouseholdUseCase,
          ReadHouseholdUseCase
        >
    with $Provider<ReadHouseholdUseCase> {
  ReadHouseholdUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'readHouseholdUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$readHouseholdUseCaseHash();

  @$internal
  @override
  $ProviderElement<ReadHouseholdUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ReadHouseholdUseCase create(Ref ref) {
    return readHouseholdUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReadHouseholdUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReadHouseholdUseCase>(value),
    );
  }
}

String _$readHouseholdUseCaseHash() =>
    r'd18561b4ac8370cff63920ef9370a400b627a1f5';
