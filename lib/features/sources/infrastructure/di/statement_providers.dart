import 'package:nexo/features/sources/domain/repositories/statement_repository.dart';
import 'package:nexo/features/sources/infrastructure/repositories/in_memory_statement_repository.dart';
import 'package:nexo/features/sources/infrastructure/repositories/supabase_statement_repository.dart';
import 'package:nexo/features/sources/infrastructure/services/file_statement_picker.dart';
import 'package:nexo/shared/configurations/environment/env.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'statement_providers.g.dart';

@Riverpod(keepAlive: true)
StatementRepository statementRepository(Ref ref) => Env.hasBackend
    ? SupabaseStatementRepository(client: Supabase.instance.client)
    : InMemoryStatementRepository();

@Riverpod(keepAlive: true)
StatementFilePicker statementFilePicker(Ref ref) => const FileStatementPicker();
