// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_display_name_use_case.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(updateDisplayNameUseCase)
final updateDisplayNameUseCaseProvider = UpdateDisplayNameUseCaseProvider._();

final class UpdateDisplayNameUseCaseProvider
    extends
        $FunctionalProvider<
          UpdateDisplayNameUseCase,
          UpdateDisplayNameUseCase,
          UpdateDisplayNameUseCase
        >
    with $Provider<UpdateDisplayNameUseCase> {
  UpdateDisplayNameUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'updateDisplayNameUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$updateDisplayNameUseCaseHash();

  @$internal
  @override
  $ProviderElement<UpdateDisplayNameUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  UpdateDisplayNameUseCase create(Ref ref) {
    return updateDisplayNameUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(UpdateDisplayNameUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<UpdateDisplayNameUseCase>(value),
    );
  }
}

String _$updateDisplayNameUseCaseHash() =>
    r'c562ccd8240f65512c9fd27460a5cfe97b1628d9';
