// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'planning_use_case.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(planningUseCase)
final planningUseCaseProvider = PlanningUseCaseProvider._();

final class PlanningUseCaseProvider
    extends
        $FunctionalProvider<PlanningUseCase, PlanningUseCase, PlanningUseCase>
    with $Provider<PlanningUseCase> {
  PlanningUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'planningUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$planningUseCaseHash();

  @$internal
  @override
  $ProviderElement<PlanningUseCase> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PlanningUseCase create(Ref ref) {
    return planningUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PlanningUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PlanningUseCase>(value),
    );
  }
}

String _$planningUseCaseHash() => r'0021fabf3850b805c3b6063f1ae9ed16ee1297fa';
