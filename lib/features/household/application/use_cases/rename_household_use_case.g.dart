// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rename_household_use_case.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(renameHouseholdUseCase)
final renameHouseholdUseCaseProvider = RenameHouseholdUseCaseProvider._();

final class RenameHouseholdUseCaseProvider
    extends
        $FunctionalProvider<
          RenameHouseholdUseCase,
          RenameHouseholdUseCase,
          RenameHouseholdUseCase
        >
    with $Provider<RenameHouseholdUseCase> {
  RenameHouseholdUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'renameHouseholdUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$renameHouseholdUseCaseHash();

  @$internal
  @override
  $ProviderElement<RenameHouseholdUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  RenameHouseholdUseCase create(Ref ref) {
    return renameHouseholdUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RenameHouseholdUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RenameHouseholdUseCase>(value),
    );
  }
}

String _$renameHouseholdUseCaseHash() =>
    r'0ff224f88ecedda18f486f9ab2acedc77592f286';
