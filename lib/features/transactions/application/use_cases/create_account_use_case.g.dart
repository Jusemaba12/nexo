// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_account_use_case.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(createAccountUseCase)
final createAccountUseCaseProvider = CreateAccountUseCaseProvider._();

final class CreateAccountUseCaseProvider
    extends
        $FunctionalProvider<
          CreateAccountUseCase,
          CreateAccountUseCase,
          CreateAccountUseCase
        >
    with $Provider<CreateAccountUseCase> {
  CreateAccountUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'createAccountUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$createAccountUseCaseHash();

  @$internal
  @override
  $ProviderElement<CreateAccountUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  CreateAccountUseCase create(Ref ref) {
    return createAccountUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CreateAccountUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CreateAccountUseCase>(value),
    );
  }
}

String _$createAccountUseCaseHash() =>
    r'2f07290e8e69fd1dcbb5057aff7a82dc6c224e9d';
