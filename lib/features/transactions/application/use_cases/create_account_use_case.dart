import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/domain/failures/finance_failures.dart';
import 'package:nexo/features/transactions/domain/repositories/finance_repository.dart';
import 'package:nexo/features/transactions/domain/services/account_name.dart';
import 'package:nexo/features/transactions/infrastructure/di/finance_providers.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'create_account_use_case.g.dart';

/// Crea una cuenta del hogar con su saldo de hoy, que es el punto de partida
/// del saldo conciliado. En las tarjetas el saldo es la deuda en negativo y
/// el cupo es opcional; en las demás cuentas el cupo se ignora. La
/// categoría ordena las listas; el nombre propio solo vale en «otra».
class CreateAccountUseCase {
  const CreateAccountUseCase({required this._repository});

  final FinanceRepository _repository;

  Future<Result<void>> call({
    required String name,
    required String institution,
    required AccountKind kind,
    required Money balance,
    AccountCategory category = AccountCategory.other,
    String categoryLabel = '',
    Money? creditLimit,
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
    final Money? limit = kind == AccountKind.creditCard ? creditLimit : null;
    if (limit != null && !limit.isPositive) {
      return Future<Result<void>>.value(
        const Err<void>(InvalidAmountFailure()),
      );
    }
    return _repository.createAccount(
      name: name.trim(),
      institution: institution.trim(),
      kind: kind,
      balance: balance,
      category: category,
      categoryLabel: label,
      creditLimit: limit,
    );
  }
}

@Riverpod(keepAlive: true)
CreateAccountUseCase createAccountUseCase(Ref ref) =>
    CreateAccountUseCase(repository: ref.watch(financeRepositoryProvider));
