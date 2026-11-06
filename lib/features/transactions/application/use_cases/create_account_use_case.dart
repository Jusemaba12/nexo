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
/// del saldo conciliado.
class CreateAccountUseCase {
  const CreateAccountUseCase({required this._repository});

  final FinanceRepository _repository;

  Future<Result<void>> call({
    required String name,
    required String institution,
    required AccountKind kind,
    required Money balance,
  }) {
    if (!isValidAccountName(name) ||
        institution.trim().length > accountNameMaxLength) {
      return Future<Result<void>>.value(
        const Err<void>(InvalidAccountNameFailure()),
      );
    }
    return _repository.createAccount(
      name: name.trim(),
      institution: institution.trim(),
      kind: kind,
      balance: balance,
    );
  }
}

@Riverpod(keepAlive: true)
CreateAccountUseCase createAccountUseCase(Ref ref) =>
    CreateAccountUseCase(repository: ref.watch(financeRepositoryProvider));
