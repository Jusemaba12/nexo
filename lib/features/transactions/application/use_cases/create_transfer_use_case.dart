import 'package:nexo/features/transactions/domain/failures/finance_failures.dart';
import 'package:nexo/features/transactions/domain/repositories/finance_repository.dart';
import 'package:nexo/features/transactions/infrastructure/di/finance_providers.dart';
import 'package:nexo/shared/application/services/clock.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'create_transfer_use_case.g.dart';

/// Mueve plata entre dos cuentas del hogar, por ejemplo pagar la tarjeta
/// desde Nu. No cuenta como ingreso ni como gasto: baja una cuenta y sube la
/// otra.
class CreateTransferUseCase {
  const CreateTransferUseCase({
    required this._repository,
    required this._clock,
  });

  final FinanceRepository _repository;
  final DateTime Function() _clock;

  Future<Result<void>> call({
    required String fromAccountId,
    required String toAccountId,
    required Money amount,
    required DateTime occurredOn,
    required String description,
    required String note,
    required String idempotencyKey,
  }) {
    final DateTime now = _clock();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final Result<void>? invalid = fromAccountId == toAccountId
        ? const Err<void>(SameAccountFailure())
        : !amount.isPositive
        ? const Err<void>(InvalidAmountFailure())
        : occurredOn.isAfter(today)
        ? const Err<void>(InvalidDateFailure())
        : null;
    if (invalid != null) return Future<Result<void>>.value(invalid);
    return _repository.createTransfer(
      fromAccountId: fromAccountId,
      toAccountId: toAccountId,
      amount: amount,
      occurredOn: occurredOn,
      description: description.trim(),
      note: note.trim(),
      idempotencyKey: idempotencyKey,
    );
  }
}

@Riverpod(keepAlive: true)
CreateTransferUseCase createTransferUseCase(Ref ref) => CreateTransferUseCase(
  repository: ref.watch(financeRepositoryProvider),
  clock: ref.watch(clockProvider),
);
