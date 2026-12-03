// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'edit_transaction_use_case.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(editTransactionUseCase)
final editTransactionUseCaseProvider = EditTransactionUseCaseProvider._();

final class EditTransactionUseCaseProvider
    extends
        $FunctionalProvider<
          EditTransactionUseCase,
          EditTransactionUseCase,
          EditTransactionUseCase
        >
    with $Provider<EditTransactionUseCase> {
  EditTransactionUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'editTransactionUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$editTransactionUseCaseHash();

  @$internal
  @override
  $ProviderElement<EditTransactionUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  EditTransactionUseCase create(Ref ref) {
    return editTransactionUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(EditTransactionUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<EditTransactionUseCase>(value),
    );
  }
}

String _$editTransactionUseCaseHash() =>
    r'add0631f410f7947de470baee6e8b1f67216fb90';
