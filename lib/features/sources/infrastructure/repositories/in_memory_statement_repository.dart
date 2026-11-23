import 'dart:typed_data';

import 'package:nexo/features/sources/domain/entities/statement_preview.dart';
import 'package:nexo/features/sources/domain/failures/statement_failures.dart';
import 'package:nexo/features/sources/domain/repositories/statement_repository.dart';
import 'package:nexo/shared/domain/result.dart';

/// Extractos en memoria, para los tests: devuelve [previewResult] y anota lo
/// importado. Las claves ya importadas cuentan como repetidas.
class InMemoryStatementRepository implements StatementRepository {
  InMemoryStatementRepository({this.previewResult});

  /// Lo que «lee» el servidor; sin él, el extracto no se reconoce.
  final StatementPreview? previewResult;

  /// Cuenta → claves importadas.
  final Map<String, Set<String>> imported = <String, Set<String>>{};

  @override
  Future<Result<StatementPreview>> preview(Uint8List pdf) async {
    final StatementPreview? result = previewResult;
    return result == null
        ? const Err<StatementPreview>(UnsupportedStatementFailure())
        : Ok<StatementPreview>(result);
  }

  @override
  Future<Result<StatementImportResult>> import({
    required String accountId,
    required StatementPreview preview,
  }) async {
    final Set<String> keys = imported.putIfAbsent(accountId, () => <String>{});
    int created = 0;
    for (final StatementMovement m in preview.movements) {
      if (keys.add(m.key)) created++;
    }
    return Ok<StatementImportResult>(
      StatementImportResult(
        created: created,
        matched: 0,
        repeated: preview.movements.length - created,
      ),
    );
  }
}
