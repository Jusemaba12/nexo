// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'loans_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Sin servidor, los préstamos mueven el saldo del repositorio de finanzas
/// en memoria (tiene que ser ese mismo).

@ProviderFor(loansRepository)
final loansRepositoryProvider = LoansRepositoryProvider._();

/// Sin servidor, los préstamos mueven el saldo del repositorio de finanzas
/// en memoria (tiene que ser ese mismo).

final class LoansRepositoryProvider
    extends
        $FunctionalProvider<LoansRepository, LoansRepository, LoansRepository>
    with $Provider<LoansRepository> {
  /// Sin servidor, los préstamos mueven el saldo del repositorio de finanzas
  /// en memoria (tiene que ser ese mismo).
  LoansRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'loansRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$loansRepositoryHash();

  @$internal
  @override
  $ProviderElement<LoansRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  LoansRepository create(Ref ref) {
    return loansRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LoansRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LoansRepository>(value),
    );
  }
}

String _$loansRepositoryHash() => r'cb09fb1f72c1ef32d173a0a880362cbcbcdf5984';
