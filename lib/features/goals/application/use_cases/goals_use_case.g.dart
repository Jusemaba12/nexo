// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'goals_use_case.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(goalsUseCase)
final goalsUseCaseProvider = GoalsUseCaseProvider._();

final class GoalsUseCaseProvider
    extends $FunctionalProvider<GoalsUseCase, GoalsUseCase, GoalsUseCase>
    with $Provider<GoalsUseCase> {
  GoalsUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'goalsUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$goalsUseCaseHash();

  @$internal
  @override
  $ProviderElement<GoalsUseCase> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GoalsUseCase create(Ref ref) {
    return goalsUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GoalsUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GoalsUseCase>(value),
    );
  }
}

String _$goalsUseCaseHash() => r'0c243c6945fc86a53bd0c156de413d27050f3d8d';
