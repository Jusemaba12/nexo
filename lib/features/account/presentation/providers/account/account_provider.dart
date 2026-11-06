import 'package:nexo/features/account/application/use_cases/accept_privacy_use_case.dart';
import 'package:nexo/features/account/application/use_cases/read_account_use_case.dart';
import 'package:nexo/features/account/application/use_cases/update_display_name_use_case.dart';
import 'package:nexo/features/account/domain/entities/account_profile.dart';
import 'package:nexo/features/auth/infrastructure/di/auth_providers.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'account_provider.g.dart';

/// Perfil de la cuenta con sesión; nulo sin sesión. Se vuelve a leer al
/// entrar o salir.
@Riverpod(keepAlive: true)
class AccountController extends _$AccountController {
  @override
  Future<AccountProfile?> build() async {
    ref.watch(sessionChangesProvider);
    if (!ref.watch(authRepositoryProvider).isSignedIn) return null;
    return (await ref.watch(readAccountUseCaseProvider).call()).getOrThrow();
  }

  Future<Result<void>> acceptPrivacy({required String displayName}) async {
    final Result<void> result = await ref
        .read(acceptPrivacyUseCaseProvider)
        .call(displayName: displayName);
    if (result.isOk) {
      state = AsyncData<AccountProfile?>(
        AccountProfile(displayName: displayName.trim(), privacyAccepted: true),
      );
    }
    return result;
  }

  Future<Result<void>> updateDisplayName(String name) async {
    final Result<void> result = await ref
        .read(updateDisplayNameUseCaseProvider)
        .call(name);
    if (result.isOk) {
      if (state.value case final AccountProfile current?) {
        state = AsyncData<AccountProfile?>(
          AccountProfile(
            displayName: name.trim(),
            privacyAccepted: current.privacyAccepted,
          ),
        );
      }
    }
    return result;
  }
}
