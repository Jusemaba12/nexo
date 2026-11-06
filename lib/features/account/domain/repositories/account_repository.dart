import 'package:nexo/features/account/domain/entities/account_profile.dart';
import 'package:nexo/shared/domain/result.dart';

/// Perfil de la cuenta con sesión.
abstract interface class AccountRepository {
  Future<Result<AccountProfile>> read();

  /// Guarda el nombre y la fecha en que se aceptó el aviso.
  Future<Result<void>> acceptPrivacy({
    required String displayName,
    required DateTime acceptedAt,
  });

  Future<Result<void>> updateDisplayName(String displayName);
}
