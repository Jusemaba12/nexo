import 'dart:typed_data';

import 'package:nexo/features/sources/domain/entities/statement_preview.dart';
import 'package:nexo/features/sources/domain/failures/statement_failures.dart';
import 'package:nexo/features/sources/domain/repositories/statement_repository.dart';
import 'package:nexo/features/sources/infrastructure/di/statement_providers.dart';
import 'package:nexo/shared/configurations/environment/env.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'statement_import_use_case.g.dart';

/// Importar el extracto de una cuenta: leerlo, mostrarlo y, solo si cuadra
/// y el hogar confirma, guardar sus movimientos.
class StatementImportUseCase {
  const StatementImportUseCase({
    required this._repository,
    required this.isAvailable,
  });

  /// Lo mismo que acepta el servidor.
  static const int maxBytes = 5 * 1024 * 1024;

  final StatementRepository _repository;

  /// Sin servidor no hay quien lea el PDF.
  final bool isAvailable;

  Future<Result<StatementPreview>> preview(Uint8List pdf) {
    if (!isAvailable) {
      return Future<Result<StatementPreview>>.value(
        const Err<StatementPreview>(StatementUnavailableFailure()),
      );
    }
    if (pdf.length > maxBytes) {
      return Future<Result<StatementPreview>>.value(
        const Err<StatementPreview>(StatementTooLargeFailure()),
      );
    }
    return _repository.preview(pdf);
  }

  Future<Result<StatementImportResult>> import({
    required String accountId,
    required StatementPreview preview,
  }) {
    if (!preview.balanced) {
      return Future<Result<StatementImportResult>>.value(
        const Err<StatementImportResult>(StatementNotBalancedFailure()),
      );
    }
    return _repository.import(accountId: accountId, preview: preview);
  }
}

@Riverpod(keepAlive: true)
StatementImportUseCase statementImportUseCase(Ref ref) =>
    StatementImportUseCase(
      repository: ref.watch(statementRepositoryProvider),
      isAvailable: Env.hasBackend,
    );
