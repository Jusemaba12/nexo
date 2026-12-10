import 'package:nexo/features/transactions/domain/entities/account_share.dart';
import 'package:nexo/features/transactions/domain/failures/finance_failures.dart';
import 'package:nexo/features/transactions/domain/repositories/finance_repository.dart';
import 'package:nexo/features/transactions/domain/services/account_shares.dart';
import 'package:nexo/features/transactions/infrastructure/di/finance_providers.dart';
import 'package:nexo/shared/application/services/clock.dart';
import 'package:nexo/shared/domain/failures/failure.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'create_transfer_from_many_use_case.g.dart';

/// Transferencia desde varias cuentas del hogar a una (ADR-026): cada
/// origen baja lo suyo y el destino sube la suma. No es ingreso ni gasto.
class CreateTransferFromManyUseCase {
  const CreateTransferFromManyUseCase({
    required this._repository,
    required this._clock,
  });

  final FinanceRepository _repository;
  final DateTime Function() _clock;

  Future<Result<void>> call({
    required List<AccountShare> sources,
    required String toAccountId,
    required DateTime occurredOn,
    required String description,
    required String note,
    required String idempotencyKey,
  }) {
    final DateTime now = _clock();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final Failure? invalid =
        sources.any((AccountShare s) => s.accountId == toAccountId)
        ? const SameAccountFailure()
        : occurredOn.isAfter(today)
        ? const InvalidDateFailure()
        : sharesFailure(sources, minimum: 1);
    if (invalid != null) {
      return Future<Result<void>>.value(Err<void>(invalid));
    }
    return _repository.createTransferFromMany(
      sources: sources,
      toAccountId: toAccountId,
      occurredOn: occurredOn,
      description: description.trim(),
      note: note.trim(),
      idempotencyKey: idempotencyKey,
    );
  }
}

@Riverpod(keepAlive: true)
CreateTransferFromManyUseCase createTransferFromManyUseCase(Ref ref) =>
    CreateTransferFromManyUseCase(
      repository: ref.watch(financeRepositoryProvider),
      clock: ref.watch(clockProvider),
    );
