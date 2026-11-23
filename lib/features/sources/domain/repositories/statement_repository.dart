import 'dart:typed_data';

import 'package:nexo/features/sources/domain/entities/statement_preview.dart';
import 'package:nexo/shared/domain/result.dart';

/// Extractos en PDF (§12.2): el servidor los lee y devuelve una vista
/// previa; solo se guardan cuando el hogar confirma.
abstract interface class StatementRepository {
  Future<Result<StatementPreview>> preview(Uint8List pdf);

  Future<Result<StatementImportResult>> import({
    required String accountId,
    required StatementPreview preview,
  });
}

/// Elegir un PDF del teléfono; nulo si la persona cancela.
abstract interface class StatementFilePicker {
  Future<Uint8List?> pickPdf();
}
