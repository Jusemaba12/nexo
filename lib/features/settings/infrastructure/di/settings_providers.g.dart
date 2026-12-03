// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settings_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(appearanceRepository)
final appearanceRepositoryProvider = AppearanceRepositoryProvider._();

final class AppearanceRepositoryProvider
    extends
        $FunctionalProvider<
          AppearanceRepository,
          AppearanceRepository,
          AppearanceRepository
        >
    with $Provider<AppearanceRepository> {
  AppearanceRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appearanceRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appearanceRepositoryHash();

  @$internal
  @override
  $ProviderElement<AppearanceRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AppearanceRepository create(Ref ref) {
    return appearanceRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppearanceRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppearanceRepository>(value),
    );
  }
}

String _$appearanceRepositoryHash() =>
    r'8278343dadace0cd8e1dabae77a1be43e09c625f';

@ProviderFor(amountPrivacyRepository)
final amountPrivacyRepositoryProvider = AmountPrivacyRepositoryProvider._();

final class AmountPrivacyRepositoryProvider
    extends
        $FunctionalProvider<
          AmountPrivacyRepository,
          AmountPrivacyRepository,
          AmountPrivacyRepository
        >
    with $Provider<AmountPrivacyRepository> {
  AmountPrivacyRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'amountPrivacyRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$amountPrivacyRepositoryHash();

  @$internal
  @override
  $ProviderElement<AmountPrivacyRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AmountPrivacyRepository create(Ref ref) {
    return amountPrivacyRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AmountPrivacyRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AmountPrivacyRepository>(value),
    );
  }
}

String _$amountPrivacyRepositoryHash() =>
    r'2f4377a1a461b9f1469f124b715a2c508a5a1dac';
