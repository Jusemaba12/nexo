import 'package:nexo/features/auth/infrastructure/di/auth_providers.dart';
import 'package:nexo/features/household/domain/entities/household.dart';
import 'package:nexo/features/household/presentation/providers/household/household_provider.dart';
import 'package:nexo/features/obligations/application/use_cases/obligations_use_case.dart';
import 'package:nexo/features/obligations/domain/entities/obligation.dart';
import 'package:nexo/features/transactions/presentation/providers/finance/finance_provider.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'obligations_provider.g.dart';

/// Obligaciones activas. Se vuelven a leer con las finanzas: un movimiento
/// nuevo puede ser el pago de alguna.
@Riverpod(keepAlive: true)
class ObligationsController extends _$ObligationsController {
  @override
  Future<List<Obligation>> build() async {
    ref.watch(sessionChangesProvider);
    final Household? household = await ref.watch(
      householdControllerProvider.future,
    );
    if (household == null) return const <Obligation>[];
    await ref.watch(financeControllerProvider.future);
    return (await ref.watch(obligationsUseCaseProvider).obligations())
        .getOrThrow();
  }

  Future<Result<T>> _reload<T>(Future<Result<T>> action) async {
    final Result<T> result = await action;
    if (result.isOk) ref.invalidateSelf();
    return result;
  }

  Future<Result<String>> save(ObligationDraft draft) =>
      _reload(ref.read(obligationsUseCaseProvider).save(draft));

  Future<Result<void>> archive(Obligation obligation) =>
      _reload(ref.read(obligationsUseCaseProvider).archive(obligation));

  Future<Result<void>> pay({
    required Obligation obligation,
    String? transactionId,
  }) => _reload(
    ref
        .read(obligationsUseCaseProvider)
        .pay(obligation: obligation, transactionId: transactionId),
  );
}
