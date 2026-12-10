// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'delete_transaction_use_case.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(deleteTransactionUseCase)
final deleteTransactionUseCaseProvider = DeleteTransactionUseCaseProvider._();

final class DeleteTransactionUseCaseProvider
    extends
        $FunctionalProvider<
          DeleteTransactionUseCase,
          DeleteTransactionUseCase,
          DeleteTransactionUseCase
        >
    with $Provider<DeleteTransactionUseCase> {
  DeleteTransactionUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'deleteTransactionUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$deleteTransactionUseCaseHash();

  @$internal
  @override
  $ProviderElement<DeleteTransactionUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  DeleteTransactionUseCase create(Ref ref) {
    return deleteTransactionUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DeleteTransactionUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DeleteTransactionUseCase>(value),
    );
  }
}

String _$deleteTransactionUseCaseHash() =>
    r'5380ed4d4eca10ecc15c1bc1a26bc7f34a01e301';
