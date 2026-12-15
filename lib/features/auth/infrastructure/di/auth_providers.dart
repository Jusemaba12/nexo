import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:nexo/features/auth/domain/repositories/auth_repository.dart';
import 'package:nexo/features/auth/domain/repositories/biometric_authenticator.dart';
import 'package:nexo/features/auth/domain/repositories/lock_repository.dart';
import 'package:nexo/features/auth/infrastructure/repositories/in_memory_auth_repository.dart';
import 'package:nexo/features/auth/infrastructure/repositories/secure_lock_repository.dart';
import 'package:nexo/features/auth/infrastructure/repositories/supabase_auth_repository.dart';
import 'package:nexo/features/auth/infrastructure/services/in_memory_biometric_authenticator.dart';
import 'package:nexo/features/auth/infrastructure/services/local_auth_biometric_authenticator.dart';
import 'package:nexo/shared/configurations/environment/env.dart';
import 'package:nexo/shared/infrastructure/services/preferences.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'auth_providers.g.dart';

/// Sin servidor siempre hay sesión (modo local).
@Riverpod(keepAlive: true)
AuthRepository authRepository(Ref ref) => Env.hasBackend
    ? SupabaseAuthRepository(auth: Supabase.instance.client.auth)
    : InMemoryAuthRepository();

/// Emite cada vez que se entra o se sale. Los providers con datos de la
/// cuenta lo observan para volver a leer al cambiar de sesión.
@Riverpod(keepAlive: true)
Stream<bool> sessionChanges(Ref ref) =>
    ref.watch(authRepositoryProvider).signedInChanges;

/// El bloqueo vive en el teléfono también con servidor: no depende de
/// `Env.hasBackend`. En la web el PIN queda en el almacenamiento del
/// navegador, cifrado con WebCrypto.
@Riverpod(keepAlive: true)
LockRepository lockRepository(Ref ref) => SecureLockRepository(
  storage: const FlutterSecureStorage(),
  preferences: ref.watch(sharedPreferencesProvider),
);

/// En la web no hay Face ID ni huella: solo el PIN.
@Riverpod(keepAlive: true)
BiometricAuthenticator biometricAuthenticator(Ref ref) => kIsWeb
    ? InMemoryBiometricAuthenticator()
    : LocalAuthBiometricAuthenticator();
