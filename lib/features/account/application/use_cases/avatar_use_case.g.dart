// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'avatar_use_case.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(avatarUseCase)
final avatarUseCaseProvider = AvatarUseCaseProvider._();

final class AvatarUseCaseProvider
    extends $FunctionalProvider<AvatarUseCase, AvatarUseCase, AvatarUseCase>
    with $Provider<AvatarUseCase> {
  AvatarUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'avatarUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$avatarUseCaseHash();

  @$internal
  @override
  $ProviderElement<AvatarUseCase> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AvatarUseCase create(Ref ref) {
    return avatarUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AvatarUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AvatarUseCase>(value),
    );
  }
}

String _$avatarUseCaseHash() => r'26849291abb3c5eb62080ef21be7a6ea05b07b1b';
