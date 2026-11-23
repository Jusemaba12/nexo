import 'package:nexo/features/obligations/domain/entities/obligation.dart';
import 'package:nexo/features/obligations/domain/failures/obligation_failures.dart';
import 'package:nexo/features/obligations/domain/repositories/obligation_repository.dart';
import 'package:nexo/features/obligations/infrastructure/di/obligation_providers.dart';
import 'package:nexo/features/transactions/domain/entities/transaction_category.dart';
import 'package:nexo/features/transactions/domain/failures/finance_failures.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'obligations_use_case.g.dart';

/// Leer, crear, editar, archivar y pagar obligaciones.
class ObligationsUseCase {
  const ObligationsUseCase({required this._repository});

  static const int maxNameLength = 60;

  final ObligationRepository _repository;

  Future<Result<List<Obligation>>> obligations() => _repository.obligations();

  Future<Result<String>> save(ObligationDraft draft) {
    final String name = draft.name.trim();
    final Result<String>? invalid = switch (draft) {
      _ when name.isEmpty || name.length > maxNameLength => const Err<String>(
        InvalidObligationNameFailure(),
      ),
      ObligationDraft(:final Money amount) when !amount.isPositive =>
        const Err<String>(InvalidAmountFailure()),
      ObligationDraft(:final TransactionCategory category)
          when category.isIncome =>
        const Err<String>(InvalidCategoryFailure()),
      _ => null,
    };
    if (invalid != null) return Future<Result<String>>.value(invalid);
    return _repository.save(
      ObligationDraft(
        id: draft.id,
        name: name,
        amount: draft.amount,
        category: draft.category,
        frequency: draft.frequency,
        firstDue: draft.firstDue,
        accountId: draft.accountId,
      ),
    );
  }

  Future<Result<void>> archive(Obligation obligation) =>
      _repository.archive(obligation.id);

  /// Confirmar el pago con el movimiento sugerido o, sin él, a mano.
  Future<Result<void>> pay({
    required Obligation obligation,
    String? transactionId,
  }) => _repository.pay(
    obligationId: obligation.id,
    transactionId: transactionId,
  );
}

@Riverpod(keepAlive: true)
ObligationsUseCase obligationsUseCase(Ref ref) =>
    ObligationsUseCase(repository: ref.watch(obligationRepositoryProvider));
