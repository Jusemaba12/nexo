// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_account_use_case.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(updateAccountUseCase)
final updateAccountUseCaseProvider = UpdateAccountUseCaseProvider._();

final class UpdateAccountUseCaseProvider
    extends
        $FunctionalProvider<
          UpdateAccountUseCase,
          UpdateAccountUseCase,
          UpdateAccountUseCase
        >
    with $Provider<UpdateAccountUseCase> {
  UpdateAccountUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'updateAccountUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$updateAccountUseCaseHash();

  @$internal
  @override
  $ProviderElement<UpdateAccountUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  UpdateAccountUseCase create(Ref ref) {
    return updateAccountUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(UpdateAccountUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<UpdateAccountUseCase>(value),
    );
  }
}

String _$updateAccountUseCaseHash() =>
    r'616b6fe664f0f27e7cb59c3c0268e0caf4675466';
