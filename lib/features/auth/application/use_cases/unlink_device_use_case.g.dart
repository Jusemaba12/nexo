// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'unlink_device_use_case.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(unlinkDeviceUseCase)
final unlinkDeviceUseCaseProvider = UnlinkDeviceUseCaseProvider._();

final class UnlinkDeviceUseCaseProvider
    extends
        $FunctionalProvider<
          UnlinkDeviceUseCase,
          UnlinkDeviceUseCase,
          UnlinkDeviceUseCase
        >
    with $Provider<UnlinkDeviceUseCase> {
  UnlinkDeviceUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'unlinkDeviceUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$unlinkDeviceUseCaseHash();

  @$internal
  @override
  $ProviderElement<UnlinkDeviceUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  UnlinkDeviceUseCase create(Ref ref) {
    return unlinkDeviceUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(UnlinkDeviceUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<UnlinkDeviceUseCase>(value),
    );
  }
}

String _$unlinkDeviceUseCaseHash() =>
    r'08f253b65c0700eb0510b3eb874a61e9586d80d4';
