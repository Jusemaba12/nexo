import 'package:nexo/features/auth/domain/repositories/auth_repository.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:nexo/shared/infrastructure/helpers/guard.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseAuthRepository implements AuthRepository {
  const SupabaseAuthRepository({required this._auth});

  final GoTrueClient _auth;

  static const String _tag = 'SupabaseAuthRepository';

  @override
  bool get isSignedIn => _auth.currentSession != null;

  @override
  String? get email => _auth.currentUser?.email;

  @override
  String? get userId => _auth.currentUser?.id;

  @override
  Stream<bool> get signedInChanges =>
      _auth.onAuthStateChange.map((AuthState state) => state.session != null);

  @override
  Future<Result<void>> sendCode(String email) => guard<void>(
    tag: _tag,
    run: () => _auth.signInWithOtp(email: email),
  );

  @override
  Future<Result<void>> verifyCode({
    required String email,
    required String code,
  }) => guard<void>(
    tag: _tag,
    run: () => _auth.verifyOTP(email: email, token: code, type: OtpType.email),
  );

  @override
  Future<Result<void>> signOut() => guard<void>(tag: _tag, run: _auth.signOut);
}
