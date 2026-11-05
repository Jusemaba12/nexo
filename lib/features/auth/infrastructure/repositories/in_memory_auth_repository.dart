import 'dart:async';

import 'package:nexo/features/auth/domain/repositories/auth_repository.dart';
import 'package:nexo/shared/domain/failures/failure.dart';
import 'package:nexo/shared/domain/result.dart';

/// Acceso en memoria: modo local (siempre con sesión y sin correo) y tests.
/// Cualquier código vale salvo [rejectedCode]. La cuenta es [userIdValue]
/// (la misma de `InMemoryHouseholdRepository`).
class InMemoryAuthRepository implements AuthRepository {
  InMemoryAuthRepository({
    this._signedIn = true,
    this._email,
    this.userIdValue = 'local',
  });

  final String userIdValue;

  /// Código que los tests usan para simular uno incorrecto.
  static const String rejectedCode = '000000';

  bool _signedIn;
  String? _email;
  String? _pendingEmail;
  final StreamController<bool> _changes = StreamController<bool>.broadcast();

  @override
  bool get isSignedIn => _signedIn;

  @override
  String? get email => _signedIn ? _email : null;

  @override
  String? get userId => _signedIn ? userIdValue : null;

  @override
  Stream<bool> get signedInChanges => _changes.stream;

  @override
  Future<Result<void>> sendCode(String email) async {
    _pendingEmail = email;
    return ok;
  }

  @override
  Future<Result<void>> verifyCode({
    required String email,
    required String code,
  }) async {
    if (email != _pendingEmail || code == rejectedCode) {
      return Err<void>(UnexpectedFailure('código incorrecto'));
    }
    _signedIn = true;
    _email = email;
    _changes.add(true);
    return ok;
  }

  @override
  Future<Result<void>> signOut() async {
    _signedIn = false;
    _changes.add(false);
    return ok;
  }
}
