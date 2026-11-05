import 'package:nexo/shared/domain/result.dart';

/// Acceso por correo con código de un solo uso (Supabase Auth).
abstract interface class AuthRepository {
  bool get isSignedIn;

  /// Correo de la sesión, o nulo sin sesión o en modo local.
  String? get email;

  /// Identificador de la cuenta con sesión, o nulo sin sesión.
  String? get userId;

  /// Emite cada vez que se entra o se sale.
  Stream<bool> get signedInChanges;

  Future<Result<void>> sendCode(String email);

  Future<Result<void>> verifyCode({
    required String email,
    required String code,
  });

  Future<Result<void>> signOut();
}
