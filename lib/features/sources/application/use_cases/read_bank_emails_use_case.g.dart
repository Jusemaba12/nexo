// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'read_bank_emails_use_case.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(readBankEmailsUseCase)
final readBankEmailsUseCaseProvider = ReadBankEmailsUseCaseProvider._();

final class ReadBankEmailsUseCaseProvider
    extends
        $FunctionalProvider<
          ReadBankEmailsUseCase,
          ReadBankEmailsUseCase,
          ReadBankEmailsUseCase
        >
    with $Provider<ReadBankEmailsUseCase> {
  ReadBankEmailsUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'readBankEmailsUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$readBankEmailsUseCaseHash();

  @$internal
  @override
  $ProviderElement<ReadBankEmailsUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ReadBankEmailsUseCase create(Ref ref) {
    return readBankEmailsUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReadBankEmailsUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReadBankEmailsUseCase>(value),
    );
  }
}

String _$readBankEmailsUseCaseHash() =>
    r'47bae599ebd00cd83b71d99d1b6eb98c4bc53e85';
