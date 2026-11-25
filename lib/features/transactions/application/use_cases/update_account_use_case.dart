import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/domain/failures/finance_failures.dart';
import 'package:nexo/features/transactions/domain/repositories/finance_repository.dart';
import 'package:nexo/features/transactions/domain/services/account_name.dart';
import 'package:nexo/features/transactions/infrastructure/di/finance_providers.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'update_account_use_case.g.dart';

/// Cambia el nombre, la entidad y la categoría de una cuenta. El saldo y los
/// movimientos no cambian: la cuenta solo pasa a otro lugar de las listas.
class UpdateAccountUseCase {
  const UpdateAccountUseCase({required this._repository});

  final FinanceRepository _repository;

  Future<Result<void>> call({
    required String accountId,
    required String name,
    required String institution,
    required AccountCategory category,
    required String categoryLabel,
  }) {
    if (!isValidAccountName(name) ||
        institution.trim().length > accountNameMaxLength) {
      return Future<Result<void>>.value(
        const Err<void>(InvalidAccountNameFailure()),
      );
    }
    final String? label = normalizedCategoryLabel(
      category: category,
      label: categoryLabel,
    );
    if (label == null) {
      return Future<Result<void>>.value(
        const Err<void>(InvalidAccountCategoryFailure()),
      );
    }
    return _repository.updateAccount(
      accountId: accountId,
      name: name.trim(),
      institution: institution.trim(),
      category: category,
      categoryLabel: label,
    );
  }
}

@Riverpod(keepAlive: true)
UpdateAccountUseCase updateAccountUseCase(Ref ref) =>
    UpdateAccountUseCase(repository: ref.watch(financeRepositoryProvider));
