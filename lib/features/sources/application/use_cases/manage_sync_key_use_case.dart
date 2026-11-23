import 'package:nexo/features/sources/domain/repositories/bank_email_repository.dart';
import 'package:nexo/features/sources/domain/services/bank_alerts_script.dart';
import 'package:nexo/features/sources/infrastructure/di/bank_email_providers.dart';
import 'package:nexo/shared/domain/failures/failure.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'manage_sync_key_use_case.g.dart';

/// Crea o revoca la clave del script de Gmail. Crear devuelve el script ya
/// listo para pegar (con la clave dentro): la clave no se vuelve a mostrar.
class ManageSyncKeyUseCase {
  const ManageSyncKeyUseCase({
    required this._repository,
    required this._endpoint,
  });

  final BankEmailRepository _repository;
  final String _endpoint;

  Future<Result<String>> createScript() async =>
      switch (await _repository.createKey()) {
        Ok<String>(:final String value) => Ok<String>(
          bankAlertsScript(endpoint: _endpoint, key: value),
        ),
        Err<String>(:final Failure failure) => Err<String>(failure),
      };

  Future<Result<void>> revoke() => _repository.revokeKey();
}

@Riverpod(keepAlive: true)
ManageSyncKeyUseCase manageSyncKeyUseCase(Ref ref) => ManageSyncKeyUseCase(
  repository: ref.watch(bankEmailRepositoryProvider),
  endpoint: ref.watch(bankIngestEndpointProvider),
);
