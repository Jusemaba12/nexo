import 'package:nexo/features/auth/infrastructure/di/auth_providers.dart';
import 'package:nexo/features/household/domain/entities/household.dart';
import 'package:nexo/features/household/presentation/providers/household/household_provider.dart';
import 'package:nexo/features/sources/application/use_cases/manage_sync_key_use_case.dart';
import 'package:nexo/features/sources/application/use_cases/read_bank_emails_use_case.dart';
import 'package:nexo/features/sources/application/use_cases/review_bank_email_use_case.dart';
import 'package:nexo/features/sources/domain/entities/email_sync_status.dart';
import 'package:nexo/features/sources/domain/entities/pending_bank_email.dart';
import 'package:nexo/features/sources/presentation/providers/bank_email/bank_email_state.dart';
import 'package:nexo/features/transactions/presentation/providers/finance/finance_provider.dart';
import 'package:nexo/features/transactions/presentation/providers/finance/finance_state.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'bank_email_provider.g.dart';

/// Correo del banco del hogar: estado del script y correos por revisar. Se
/// vuelve a leer cada vez que se leen las finanzas (al volver a la app, al
/// deslizar para actualizar y tras cada cambio). Los correos que esperaban
/// cuenta y cuyos dígitos ya están en una se asignan solos.
@Riverpod(keepAlive: true)
class BankEmailController extends _$BankEmailController {
  @override
  Future<BankEmailState> build() async {
    ref.watch(sessionChangesProvider);
    final Household? household = await ref.watch(
      householdControllerProvider.future,
    );
    if (household == null) return BankEmailState.empty;
    final FinanceState finance = await ref.watch(
      financeControllerProvider.future,
    );
    final ReadBankEmailsUseCase read = ref.watch(readBankEmailsUseCaseProvider);
    final List<PendingBankEmail> pending = (await read.pending()).getOrThrow();
    final int assigned = await ref
        .read(reviewBankEmailUseCaseProvider)
        .assignKnown(pending: pending, accounts: finance.snapshot.accounts);
    if (assigned > 0) {
      // Los movimientos nuevos cambian el resumen; al releerlo se vuelve a
      // construir esta bandeja, ya sin esos correos.
      ref.invalidate(financeControllerProvider);
    }
    final Result<EmailSyncStatus> status = await read.status();
    final List<PendingBankEmail> left = assigned == 0
        ? pending
        : (await read.pending()).getOrThrow();
    return BankEmailState(status: status.getOrThrow(), pending: left);
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }

  /// Crea una clave y devuelve el script listo para pegar.
  Future<Result<String>> createScript() async {
    final Result<String> result = await ref
        .read(manageSyncKeyUseCaseProvider)
        .createScript();
    if (result.isOk) await refresh();
    return result;
  }

  Future<Result<void>> revoke() async {
    final Result<void> result = await ref
        .read(manageSyncKeyUseCaseProvider)
        .revoke();
    if (result.isOk) await refresh();
    return result;
  }

  /// Asigna la cuenta; el movimiento nuevo aparece en Actividad.
  Future<Result<void>> assign({
    required PendingBankEmail email,
    required String accountId,
  }) async {
    final Result<void> result = await ref
        .read(reviewBankEmailUseCaseProvider)
        .assign(email: email, accountId: accountId);
    if (result.isOk) {
      ref.invalidate(financeControllerProvider);
      await refresh();
    }
    return result;
  }

  Future<Result<void>> ignore(PendingBankEmail email) async {
    final Result<void> result = await ref
        .read(reviewBankEmailUseCaseProvider)
        .ignore(email);
    if (result.isOk) await refresh();
    return result;
  }
}
