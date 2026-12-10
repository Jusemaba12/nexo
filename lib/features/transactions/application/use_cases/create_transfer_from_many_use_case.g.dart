// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_transfer_from_many_use_case.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(createTransferFromManyUseCase)
final createTransferFromManyUseCaseProvider =
    CreateTransferFromManyUseCaseProvider._();

final class CreateTransferFromManyUseCaseProvider
    extends
        $FunctionalProvider<
          CreateTransferFromManyUseCase,
          CreateTransferFromManyUseCase,
          CreateTransferFromManyUseCase
        >
    with $Provider<CreateTransferFromManyUseCase> {
  CreateTransferFromManyUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'createTransferFromManyUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$createTransferFromManyUseCaseHash();

  @$internal
  @override
  $ProviderElement<CreateTransferFromManyUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  CreateTransferFromManyUseCase create(Ref ref) {
    return createTransferFromManyUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CreateTransferFromManyUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CreateTransferFromManyUseCase>(
        value,
      ),
    );
  }
}

String _$createTransferFromManyUseCaseHash() =>
    r'c110eefff5cfeb3cabd56359880f44b6559bb1e8';
