// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_manual_transaction_use_case.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(createManualTransactionUseCase)
final createManualTransactionUseCaseProvider =
    CreateManualTransactionUseCaseProvider._();

final class CreateManualTransactionUseCaseProvider
    extends
        $FunctionalProvider<
          CreateManualTransactionUseCase,
          CreateManualTransactionUseCase,
          CreateManualTransactionUseCase
        >
    with $Provider<CreateManualTransactionUseCase> {
  CreateManualTransactionUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'createManualTransactionUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$createManualTransactionUseCaseHash();

  @$internal
  @override
  $ProviderElement<CreateManualTransactionUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  CreateManualTransactionUseCase create(Ref ref) {
    return createManualTransactionUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CreateManualTransactionUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CreateManualTransactionUseCase>(
        value,
      ),
    );
  }
}

String _$createManualTransactionUseCaseHash() =>
    r'd67984c6bc4a8626ab69481cdaa07d1ee5e3d8a8';
