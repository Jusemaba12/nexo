import 'package:nexo/features/sources/domain/entities/pending_bank_email.dart';
import 'package:nexo/features/sources/domain/failures/bank_email_failures.dart';
import 'package:nexo/features/sources/domain/repositories/bank_email_repository.dart';
import 'package:nexo/features/sources/infrastructure/di/bank_email_providers.dart';
import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'review_bank_email_use_case.g.dart';

/// Bandeja de revisión: asignar la cuenta a un correo entendido (NEXO
/// aprende sus dígitos) o ignorarlo. Nada se descarta sin que el hogar lo
/// decida.
class ReviewBankEmailUseCase {
  const ReviewBankEmailUseCase({required this._repository});

  final BankEmailRepository _repository;

  Future<Result<void>> assign({
    required PendingBankEmail email,
    required String accountId,
  }) {
    if (!email.canAssign) {
      return Future<Result<void>>.value(
        const Err<void>(BankEmailNotPendingFailure()),
      );
    }
    return _repository.resolve(emailId: email.id, accountId: accountId);
  }

  Future<Result<void>> ignore(PendingBankEmail email) =>
      _repository.ignore(email.id);

  /// La cuenta de [email] según sus dígitos: la única de [accounts] que los
  /// tiene, o nula.
  static FinancialAccount? accountFor(
    PendingBankEmail email, {
    required List<FinancialAccount> accounts,
  }) {
    final String? digits = email.digits;
    if (!email.canAssign || digits == null) return null;
    final List<FinancialAccount> matches = <FinancialAccount>[
      for (final FinancialAccount a in accounts)
        if (a.matchDigits.contains(digits)) a,
    ];
    return matches.length == 1 ? matches.single : null;
  }

  /// Asigna los correos que esperaban cuenta y cuyos dígitos ya están en una
  /// (p. ej. llegaron antes de escribir los dígitos). Devuelve cuántos.
  Future<int> assignKnown({
    required List<PendingBankEmail> pending,
    required List<FinancialAccount> accounts,
  }) async {
    int assigned = 0;
    for (final PendingBankEmail email in pending) {
      final FinancialAccount? account = accountFor(email, accounts: accounts);
      if (account == null) continue;
      final Result<void> result = await assign(
        email: email,
        accountId: account.id,
      );
      if (result.isOk) assigned++;
    }
    return assigned;
  }
}

@Riverpod(keepAlive: true)
ReviewBankEmailUseCase reviewBankEmailUseCase(Ref ref) =>
    ReviewBankEmailUseCase(repository: ref.watch(bankEmailRepositoryProvider));
