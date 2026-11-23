import 'dart:convert';
import 'dart:typed_data';

import 'package:nexo/features/sources/domain/entities/statement_preview.dart';
import 'package:nexo/features/sources/domain/repositories/statement_repository.dart';
import 'package:nexo/features/sources/infrastructure/mappers/statement_mapper.dart';
import 'package:nexo/features/transactions/infrastructure/mappers/finance_mapper.dart';
import 'package:nexo/shared/domain/failures/failure.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:nexo/shared/infrastructure/helpers/guard.dart';
import 'package:nexo/shared/infrastructure/services/ai_invoker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Extractos con la función `statement-import` (vista previa) y la función
/// SQL `import_statement` (de `20261109000000_statement_import`).
class SupabaseStatementRepository implements StatementRepository {
  const SupabaseStatementRepository({required this._client});

  final SupabaseClient _client;

  static const String _tag = 'SupabaseStatementRepository';

  @override
  Future<Result<StatementPreview>> preview(Uint8List pdf) =>
      guard<StatementPreview>(
        tag: _tag,
        run: () async {
          try {
            final FunctionResponse response = await _client.functions.invoke(
              'statement-import',
              body: <String, Object?>{'pdf_base64': base64Encode(pdf)},
            );
            final Map<String, dynamic> body =
                (response.data as Map<dynamic, dynamic>)
                    .cast<String, dynamic>();
            return statementPreviewFromJson(
              (body['data'] as Map<dynamic, dynamic>).cast<String, dynamic>(),
            );
          } on FunctionException catch (error) {
            final Failure? failure = statementFailureFromCode(
              functionErrorCode(error),
            );
            if (failure != null) throw failure;
            rethrow;
          }
        },
      );

  @override
  Future<Result<StatementImportResult>> import({
    required String accountId,
    required StatementPreview preview,
  }) => guard<StatementImportResult>(
    tag: _tag,
    run: () async {
      try {
        final Object? data = await _client.rpc<Object?>(
          'import_statement',
          params: <String, Object?>{
            'p_account_id': accountId,
            'p_bank': preview.bank,
            'p_period_start': dateKey(preview.periodStart),
            'p_period_end': dateKey(preview.periodEnd),
            'p_closing_cents': preview.closing.minor,
            'p_movements': statementMovementsToJson(preview.movements),
          },
        );
        return importResultFromJson(data! as Map<String, dynamic>);
      } on PostgrestException catch (error) {
        final Failure? failure =
            statementFailureFromCode(error.message) ??
            financeFailureFromMessage(error.message);
        if (failure != null) throw failure;
        rethrow;
      }
    },
  );
}
