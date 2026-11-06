// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_transfer_use_case.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(createTransferUseCase)
final createTransferUseCaseProvider = CreateTransferUseCaseProvider._();

final class CreateTransferUseCaseProvider
    extends
        $FunctionalProvider<
          CreateTransferUseCase,
          CreateTransferUseCase,
          CreateTransferUseCase
        >
    with $Provider<CreateTransferUseCase> {
  CreateTransferUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'createTransferUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$createTransferUseCaseHash();

  @$internal
  @override
  $ProviderElement<CreateTransferUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  CreateTransferUseCase create(Ref ref) {
    return createTransferUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CreateTransferUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CreateTransferUseCase>(value),
    );
  }
}

String _$createTransferUseCaseHash() =>
    r'97739762e11a33653b113326a537d1ee765baee7';
