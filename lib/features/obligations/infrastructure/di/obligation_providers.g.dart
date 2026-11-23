// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'obligation_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(obligationRepository)
final obligationRepositoryProvider = ObligationRepositoryProvider._();

final class ObligationRepositoryProvider
    extends
        $FunctionalProvider<
          ObligationRepository,
          ObligationRepository,
          ObligationRepository
        >
    with $Provider<ObligationRepository> {
  ObligationRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'obligationRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$obligationRepositoryHash();

  @$internal
  @override
  $ProviderElement<ObligationRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ObligationRepository create(Ref ref) {
    return obligationRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ObligationRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ObligationRepository>(value),
    );
  }
}

String _$obligationRepositoryHash() =>
    r'a6eecf2e66a99ed4e7d85f4ea14d075a6e3ff702';
