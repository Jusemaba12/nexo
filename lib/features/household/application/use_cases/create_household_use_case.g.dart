// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_household_use_case.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(createHouseholdUseCase)
final createHouseholdUseCaseProvider = CreateHouseholdUseCaseProvider._();

final class CreateHouseholdUseCaseProvider
    extends
        $FunctionalProvider<
          CreateHouseholdUseCase,
          CreateHouseholdUseCase,
          CreateHouseholdUseCase
        >
    with $Provider<CreateHouseholdUseCase> {
  CreateHouseholdUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'createHouseholdUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$createHouseholdUseCaseHash();

  @$internal
  @override
  $ProviderElement<CreateHouseholdUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  CreateHouseholdUseCase create(Ref ref) {
    return createHouseholdUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CreateHouseholdUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CreateHouseholdUseCase>(value),
    );
  }
}

String _$createHouseholdUseCaseHash() =>
    r'1b0ab379bbbd57cbe398abee44cb259b5d98e92e';
