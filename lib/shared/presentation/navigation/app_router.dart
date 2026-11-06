import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:nexo/features/account/domain/entities/account_profile.dart';
import 'package:nexo/features/account/presentation/providers/account/account_provider.dart';
import 'package:nexo/features/auth/domain/repositories/auth_repository.dart';
import 'package:nexo/features/auth/infrastructure/di/auth_providers.dart';
import 'package:nexo/features/auth/presentation/providers/app_lock/app_lock_provider.dart';
import 'package:nexo/features/auth/presentation/providers/app_lock/app_lock_state.dart';
import 'package:nexo/features/household/domain/entities/household.dart';
import 'package:nexo/features/household/presentation/providers/household/household_provider.dart';
import 'package:nexo/shared/presentation/navigation/entry_redirect.dart';
import 'package:nexo/shared/presentation/navigation/routes.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_router.g.dart';

/// Router de la app. Lleva a entrar, al aviso de privacidad, a crear el PIN
/// o a crear el hogar según haga falta (`entryRedirect`). Pedir el PIN al
/// abrir no pasa por el router: lo pone `AppLockGate` encima de todo.
@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final AuthRepository auth = ref.watch(authRepositoryProvider);
  // Cambian a dónde se puede ir: la sesión, el perfil, el PIN y el hogar.
  final ValueNotifier<int> refresh = ValueNotifier<int>(0);
  ref.onDispose(refresh.dispose);
  void notify() => refresh.value++;
  ref.listen(sessionChangesProvider, (_, _) => notify());
  ref.listen(accountControllerProvider, (_, _) => notify());
  ref.listen(householdControllerProvider, (_, _) => notify());
  ref.listen(appLockControllerProvider, (_, _) => notify());

  final GoRouter router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: const HomeRoute().location,
    refreshListenable: refresh,
    redirect: (BuildContext context, GoRouterState state) {
      final AsyncValue<AccountProfile?> account = ref.read(
        accountControllerProvider,
      );
      final AsyncValue<Household?> household = ref.read(
        householdControllerProvider,
      );
      final AsyncValue<AppLockState> lock = ref.read(appLockControllerProvider);
      return entryRedirect(
        location: state.matchedLocation,
        signedIn: auth.isSignedIn,
        privacyAccepted: account.hasValue
            ? account.value?.privacyAccepted ?? false
            : null,
        hasPin: lock.value?.settings.enabled,
        hasHousehold: household.hasValue ? household.value != null : null,
      );
    },
    routes: $appRoutes,
  );
  ref.onDispose(router.dispose);
  return router;
}
