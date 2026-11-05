// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'read_account_use_case.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(readAccountUseCase)
final readAccountUseCaseProvider = ReadAccountUseCaseProvider._();

final class ReadAccountUseCaseProvider
    extends
        $FunctionalProvider<
          ReadAccountUseCase,
          ReadAccountUseCase,
          ReadAccountUseCase
        >
    with $Provider<ReadAccountUseCase> {
  ReadAccountUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'readAccountUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$readAccountUseCaseHash();

  @$internal
  @override
  $ProviderElement<ReadAccountUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ReadAccountUseCase create(Ref ref) {
    return readAccountUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReadAccountUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReadAccountUseCase>(value),
    );
  }
}

String _$readAccountUseCaseHash() =>
    r'c07bc28b48379d46ec5ba1f79febfaee145aed6b';
