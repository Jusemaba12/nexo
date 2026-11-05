// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Sin servidor siempre hay sesión (modo local).

@ProviderFor(authRepository)
final authRepositoryProvider = AuthRepositoryProvider._();

/// Sin servidor siempre hay sesión (modo local).

final class AuthRepositoryProvider
    extends $FunctionalProvider<AuthRepository, AuthRepository, AuthRepository>
    with $Provider<AuthRepository> {
  /// Sin servidor siempre hay sesión (modo local).
  AuthRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'authRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$authRepositoryHash();

  @$internal
  @override
  $ProviderElement<AuthRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AuthRepository create(Ref ref) {
    return authRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AuthRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AuthRepository>(value),
    );
  }
}

String _$authRepositoryHash() => r'383352ba36fc476bf49b8dc5a645e667d4e408c8';

/// Emite cada vez que se entra o se sale. Los providers con datos de la
/// cuenta lo observan para volver a leer al cambiar de sesión.

@ProviderFor(sessionChanges)
final sessionChangesProvider = SessionChangesProvider._();

/// Emite cada vez que se entra o se sale. Los providers con datos de la
/// cuenta lo observan para volver a leer al cambiar de sesión.

final class SessionChangesProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, Stream<bool>>
    with $FutureModifier<bool>, $StreamProvider<bool> {
  /// Emite cada vez que se entra o se sale. Los providers con datos de la
  /// cuenta lo observan para volver a leer al cambiar de sesión.
  SessionChangesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sessionChangesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sessionChangesHash();

  @$internal
  @override
  $StreamProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<bool> create(Ref ref) {
    return sessionChanges(ref);
  }
}

String _$sessionChangesHash() => r'83b2898d1919b4d10b8fc3a200d7a7c4ff1a51c8';

/// El bloqueo vive en el teléfono también con servidor: no depende de
/// `Env.hasBackend`.

@ProviderFor(lockRepository)
final lockRepositoryProvider = LockRepositoryProvider._();

/// El bloqueo vive en el teléfono también con servidor: no depende de
/// `Env.hasBackend`.

final class LockRepositoryProvider
    extends $FunctionalProvider<LockRepository, LockRepository, LockRepository>
    with $Provider<LockRepository> {
  /// El bloqueo vive en el teléfono también con servidor: no depende de
  /// `Env.hasBackend`.
  LockRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'lockRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$lockRepositoryHash();

  @$internal
  @override
  $ProviderElement<LockRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  LockRepository create(Ref ref) {
    return lockRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LockRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LockRepository>(value),
    );
  }
}

String _$lockRepositoryHash() => r'0e5b6df67007aa37bda5bf4e398c2e7f594d8923';

@ProviderFor(biometricAuthenticator)
final biometricAuthenticatorProvider = BiometricAuthenticatorProvider._();

final class BiometricAuthenticatorProvider
    extends
        $FunctionalProvider<
          BiometricAuthenticator,
          BiometricAuthenticator,
          BiometricAuthenticator
        >
    with $Provider<BiometricAuthenticator> {
  BiometricAuthenticatorProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'biometricAuthenticatorProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$biometricAuthenticatorHash();

  @$internal
  @override
  $ProviderElement<BiometricAuthenticator> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  BiometricAuthenticator create(Ref ref) {
    return biometricAuthenticator(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BiometricAuthenticator value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BiometricAuthenticator>(value),
    );
  }
}

String _$biometricAuthenticatorHash() =>
    r'fe21f387ab5499d72f982b9181d9804ae8694623';
