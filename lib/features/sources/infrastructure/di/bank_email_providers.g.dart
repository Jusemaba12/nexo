// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bank_email_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(bankEmailRepository)
final bankEmailRepositoryProvider = BankEmailRepositoryProvider._();

final class BankEmailRepositoryProvider
    extends
        $FunctionalProvider<
          BankEmailRepository,
          BankEmailRepository,
          BankEmailRepository
        >
    with $Provider<BankEmailRepository> {
  BankEmailRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'bankEmailRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$bankEmailRepositoryHash();

  @$internal
  @override
  $ProviderElement<BankEmailRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  BankEmailRepository create(Ref ref) {
    return bankEmailRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BankEmailRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BankEmailRepository>(value),
    );
  }
}

String _$bankEmailRepositoryHash() =>
    r'1cb25a17ad58ec076b3bb493fe56eba9def5b930';

/// Dirección de la función `bank-ingest` a la que escribe el script.

@ProviderFor(bankIngestEndpoint)
final bankIngestEndpointProvider = BankIngestEndpointProvider._();

/// Dirección de la función `bank-ingest` a la que escribe el script.

final class BankIngestEndpointProvider
    extends $FunctionalProvider<String, String, String>
    with $Provider<String> {
  /// Dirección de la función `bank-ingest` a la que escribe el script.
  BankIngestEndpointProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'bankIngestEndpointProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$bankIngestEndpointHash();

  @$internal
  @override
  $ProviderElement<String> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  String create(Ref ref) {
    return bankIngestEndpoint(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$bankIngestEndpointHash() =>
    r'ddfa8bbb7544a5c89d4855bc258384af367e266b';
