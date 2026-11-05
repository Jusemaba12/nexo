// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'read_lock_settings_use_case.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(readLockSettingsUseCase)
final readLockSettingsUseCaseProvider = ReadLockSettingsUseCaseProvider._();

final class ReadLockSettingsUseCaseProvider
    extends
        $FunctionalProvider<
          ReadLockSettingsUseCase,
          ReadLockSettingsUseCase,
          ReadLockSettingsUseCase
        >
    with $Provider<ReadLockSettingsUseCase> {
  ReadLockSettingsUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'readLockSettingsUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$readLockSettingsUseCaseHash();

  @$internal
  @override
  $ProviderElement<ReadLockSettingsUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ReadLockSettingsUseCase create(Ref ref) {
    return readLockSettingsUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReadLockSettingsUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReadLockSettingsUseCase>(value),
    );
  }
}

String _$readLockSettingsUseCaseHash() =>
    r'fb3927385445a3f1389d74f744990b67b2c25592';
