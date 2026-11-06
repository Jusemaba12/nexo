// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'set_credit_limit_use_case.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(setCreditLimitUseCase)
final setCreditLimitUseCaseProvider = SetCreditLimitUseCaseProvider._();

final class SetCreditLimitUseCaseProvider
    extends
        $FunctionalProvider<
          SetCreditLimitUseCase,
          SetCreditLimitUseCase,
          SetCreditLimitUseCase
        >
    with $Provider<SetCreditLimitUseCase> {
  SetCreditLimitUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'setCreditLimitUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$setCreditLimitUseCaseHash();

  @$internal
  @override
  $ProviderElement<SetCreditLimitUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SetCreditLimitUseCase create(Ref ref) {
    return setCreditLimitUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SetCreditLimitUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SetCreditLimitUseCase>(value),
    );
  }
}

String _$setCreditLimitUseCaseHash() =>
    r'd05d62d1aa107fe1cbe940151cb70e7eaca0bfe2';
