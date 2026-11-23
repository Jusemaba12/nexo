// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'manage_sync_key_use_case.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(manageSyncKeyUseCase)
final manageSyncKeyUseCaseProvider = ManageSyncKeyUseCaseProvider._();

final class ManageSyncKeyUseCaseProvider
    extends
        $FunctionalProvider<
          ManageSyncKeyUseCase,
          ManageSyncKeyUseCase,
          ManageSyncKeyUseCase
        >
    with $Provider<ManageSyncKeyUseCase> {
  ManageSyncKeyUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'manageSyncKeyUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$manageSyncKeyUseCaseHash();

  @$internal
  @override
  $ProviderElement<ManageSyncKeyUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ManageSyncKeyUseCase create(Ref ref) {
    return manageSyncKeyUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ManageSyncKeyUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ManageSyncKeyUseCase>(value),
    );
  }
}

String _$manageSyncKeyUseCaseHash() =>
    r'62cf92c24fc445b1f22c33524c7f5ac033baf7d6';
