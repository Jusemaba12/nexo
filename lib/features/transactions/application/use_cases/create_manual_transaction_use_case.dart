import 'package:nexo/features/transactions/domain/entities/manual_transaction_draft.dart';
import 'package:nexo/features/transactions/domain/entities/transaction_category.dart';
import 'package:nexo/features/transactions/domain/failures/finance_failures.dart';
import 'package:nexo/features/transactions/domain/repositories/finance_repository.dart';
import 'package:nexo/features/transactions/infrastructure/di/finance_providers.dart';
import 'package:nexo/shared/application/services/clock.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'create_manual_transaction_use_case.g.dart';

/// Registra a mano un ingreso o un gasto. Comprueba el importe, la fecha y
/// que la categoría sea del mismo sentido; [idempotencyKey] evita que tocar
/// dos veces «Guardar» lo duplique.
class CreateManualTransactionUseCase {
  const CreateManualTransactionUseCase({
    required this._repository,
    required this._clock,
  });

  final FinanceRepository _repository;
  final DateTime Function() _clock;

  Future<Result<void>> call({
    required ManualTransactionDraft draft,
    required String idempotencyKey,
  }) {
    final DateTime now = _clock();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final Result<void>? invalid = switch (draft) {
      ManualTransactionDraft(:final Money amount) when !amount.isPositive =>
        const Err<void>(InvalidAmountFailure()),
      ManualTransactionDraft(:final DateTime occurredOn)
          when occurredOn.isAfter(today) =>
        const Err<void>(InvalidDateFailure()),
      ManualTransactionDraft(
        :final TransactionCategory category?,
        :final bool isIncome,
      )
          when category.isIncome != isIncome =>
        const Err<void>(InvalidCategoryFailure()),
      _ => null,
    };
    if (invalid != null) return Future<Result<void>>.value(invalid);
    return _repository.createManual(
      draft: draft,
      idempotencyKey: idempotencyKey,
    );
  }
}

@Riverpod(keepAlive: true)
CreateManualTransactionUseCase createManualTransactionUseCase(Ref ref) =>
    CreateManualTransactionUseCase(
      repository: ref.watch(financeRepositoryProvider),
      clock: ref.watch(clockProvider),
    );
