// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'avatar_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// La foto de perfil, la misma en Inicio, el menú y el perfil; nula si no
/// hay. Se vuelve a leer al entrar o salir de la cuenta.

@ProviderFor(AvatarController)
final avatarControllerProvider = AvatarControllerProvider._();

/// La foto de perfil, la misma en Inicio, el menú y el perfil; nula si no
/// hay. Se vuelve a leer al entrar o salir de la cuenta.
final class AvatarControllerProvider
    extends $AsyncNotifierProvider<AvatarController, Uint8List?> {
  /// La foto de perfil, la misma en Inicio, el menú y el perfil; nula si no
  /// hay. Se vuelve a leer al entrar o salir de la cuenta.
  AvatarControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'avatarControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$avatarControllerHash();

  @$internal
  @override
  AvatarController create() => AvatarController();
}

String _$avatarControllerHash() => r'3703bebe7e0554515fb49edcef6203b64bd7ac93';

/// La foto de perfil, la misma en Inicio, el menú y el perfil; nula si no
/// hay. Se vuelve a leer al entrar o salir de la cuenta.

abstract class _$AvatarController extends $AsyncNotifier<Uint8List?> {
  FutureOr<Uint8List?> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<Uint8List?>, Uint8List?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<Uint8List?>, Uint8List?>,
              AsyncValue<Uint8List?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
