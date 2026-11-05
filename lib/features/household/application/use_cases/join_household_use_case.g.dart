// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'join_household_use_case.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(joinHouseholdUseCase)
final joinHouseholdUseCaseProvider = JoinHouseholdUseCaseProvider._();

final class JoinHouseholdUseCaseProvider
    extends
        $FunctionalProvider<
          JoinHouseholdUseCase,
          JoinHouseholdUseCase,
          JoinHouseholdUseCase
        >
    with $Provider<JoinHouseholdUseCase> {
  JoinHouseholdUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'joinHouseholdUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$joinHouseholdUseCaseHash();

  @$internal
  @override
  $ProviderElement<JoinHouseholdUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  JoinHouseholdUseCase create(Ref ref) {
    return joinHouseholdUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(JoinHouseholdUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<JoinHouseholdUseCase>(value),
    );
  }
}

String _$joinHouseholdUseCaseHash() =>
    r'3c01866a63365c8a54a4e11ef4308a9640e07635';
