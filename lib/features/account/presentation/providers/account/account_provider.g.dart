// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'account_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Perfil de la cuenta con sesión; nulo sin sesión. Se vuelve a leer al
/// entrar o salir.

@ProviderFor(AccountController)
final accountControllerProvider = AccountControllerProvider._();

/// Perfil de la cuenta con sesión; nulo sin sesión. Se vuelve a leer al
/// entrar o salir.
final class AccountControllerProvider
    extends $AsyncNotifierProvider<AccountController, AccountProfile?> {
  /// Perfil de la cuenta con sesión; nulo sin sesión. Se vuelve a leer al
  /// entrar o salir.
  AccountControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'accountControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$accountControllerHash();

  @$internal
  @override
  AccountController create() => AccountController();
}

String _$accountControllerHash() => r'3f80e4c70187810b08875275b0176b52d7ac5aaf';

/// Perfil de la cuenta con sesión; nulo sin sesión. Se vuelve a leer al
/// entrar o salir.

abstract class _$AccountController extends $AsyncNotifier<AccountProfile?> {
  FutureOr<AccountProfile?> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<AccountProfile?>, AccountProfile?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<AccountProfile?>, AccountProfile?>,
              AsyncValue<AccountProfile?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
