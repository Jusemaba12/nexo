// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'convert_to_transfer_use_case.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(convertToTransferUseCase)
final convertToTransferUseCaseProvider = ConvertToTransferUseCaseProvider._();

final class ConvertToTransferUseCaseProvider
    extends
        $FunctionalProvider<
          ConvertToTransferUseCase,
          ConvertToTransferUseCase,
          ConvertToTransferUseCase
        >
    with $Provider<ConvertToTransferUseCase> {
  ConvertToTransferUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'convertToTransferUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$convertToTransferUseCaseHash();

  @$internal
  @override
  $ProviderElement<ConvertToTransferUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ConvertToTransferUseCase create(Ref ref) {
    return convertToTransferUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ConvertToTransferUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ConvertToTransferUseCase>(value),
    );
  }
}

String _$convertToTransferUseCaseHash() =>
    r'a15c5be525ac5a295ded5f7c174b19980ca5cf17';
