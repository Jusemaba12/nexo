import 'package:nexo/features/transactions/domain/failures/finance_failures.dart';
import 'package:nexo/features/transactions/domain/repositories/finance_repository.dart';
import 'package:nexo/features/transactions/infrastructure/di/finance_providers.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'set_account_digits_use_case.g.dart';

/// Guarda los últimos 4 dígitos de la cuenta y de sus tarjetas débito, como
/// los escribe la persona («1234, 5678»). Con ellos las alertas del banco
/// encuentran la cuenta.
class SetAccountDigitsUseCase {
  const SetAccountDigitsUseCase({required this._repository});

  static const int maxDigits = 10;

  final FinanceRepository _repository;

  /// Los grupos de dígitos de [text], o nulo si alguno no tiene 4 números.
  static List<String>? parse(String text) {
    final List<String> parts = <String>[
      for (final String part in text.split(RegExp(r'[\s,;]+')))
        if (part.isNotEmpty) part,
    ];
    final RegExp four = RegExp(r'^\d{4}$');
    if (parts.length > maxDigits || !parts.every(four.hasMatch)) return null;
    return parts.toSet().toList()..sort();
  }

  Future<Result<void>> call({required String accountId, required String text}) {
    final List<String>? digits = parse(text);
    if (digits == null) {
      return Future<Result<void>>.value(
        const Err<void>(InvalidDigitsFailure()),
      );
    }
    return _repository.setAccountDigits(accountId: accountId, digits: digits);
  }
}

@Riverpod(keepAlive: true)
SetAccountDigitsUseCase setAccountDigitsUseCase(Ref ref) =>
    SetAccountDigitsUseCase(repository: ref.watch(financeRepositoryProvider));
