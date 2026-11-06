import 'package:nexo/features/account/domain/entities/account_profile.dart';
import 'package:nexo/features/account/domain/repositories/account_repository.dart';
import 'package:nexo/shared/domain/result.dart';

/// Perfil en memoria: modo local (aviso ya aceptado, sin nombre) y tests.
class InMemoryAccountRepository implements AccountRepository {
  InMemoryAccountRepository({
    this.profile = const AccountProfile(displayName: '', privacyAccepted: true),
  });

  AccountProfile profile;

  @override
  Future<Result<AccountProfile>> read() async => Ok<AccountProfile>(profile);

  @override
  Future<Result<void>> acceptPrivacy({
    required String displayName,
    required DateTime acceptedAt,
  }) async {
    profile = AccountProfile(displayName: displayName, privacyAccepted: true);
    return ok;
  }

  @override
  Future<Result<void>> updateDisplayName(String displayName) async {
    profile = AccountProfile(
      displayName: displayName,
      privacyAccepted: profile.privacyAccepted,
    );
    return ok;
  }
}
