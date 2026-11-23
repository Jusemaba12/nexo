// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'budgets_use_case.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(budgetsUseCase)
final budgetsUseCaseProvider = BudgetsUseCaseProvider._();

final class BudgetsUseCaseProvider
    extends $FunctionalProvider<BudgetsUseCase, BudgetsUseCase, BudgetsUseCase>
    with $Provider<BudgetsUseCase> {
  BudgetsUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'budgetsUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$budgetsUseCaseHash();

  @$internal
  @override
  $ProviderElement<BudgetsUseCase> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  BudgetsUseCase create(Ref ref) {
    return budgetsUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BudgetsUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BudgetsUseCase>(value),
    );
  }
}

String _$budgetsUseCaseHash() => r'0f1d8082fb3cabf031cae380173edf0e1c8ab3f4';
