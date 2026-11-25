// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'avatar_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(avatarRepository)
final avatarRepositoryProvider = AvatarRepositoryProvider._();

final class AvatarRepositoryProvider
    extends
        $FunctionalProvider<
          AvatarRepository,
          AvatarRepository,
          AvatarRepository
        >
    with $Provider<AvatarRepository> {
  AvatarRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'avatarRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$avatarRepositoryHash();

  @$internal
  @override
  $ProviderElement<AvatarRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AvatarRepository create(Ref ref) {
    return avatarRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AvatarRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AvatarRepository>(value),
    );
  }
}

String _$avatarRepositoryHash() => r'0c974891154aa2190f8b27119e8f1801862d86d1';

@ProviderFor(avatarImagePicker)
final avatarImagePickerProvider = AvatarImagePickerProvider._();

final class AvatarImagePickerProvider
    extends
        $FunctionalProvider<
          AvatarImagePicker,
          AvatarImagePicker,
          AvatarImagePicker
        >
    with $Provider<AvatarImagePicker> {
  AvatarImagePickerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'avatarImagePickerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$avatarImagePickerHash();

  @$internal
  @override
  $ProviderElement<AvatarImagePicker> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AvatarImagePicker create(Ref ref) {
    return avatarImagePicker(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AvatarImagePicker value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AvatarImagePicker>(value),
    );
  }
}

String _$avatarImagePickerHash() => r'9db94d115c4871832d5312f24f8e5331d2505f33';
