import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nexo/features/account/presentation/screens/welcome_screen.dart';
import 'package:nexo/features/auth/presentation/screens/pin_flow_screen.dart';
import 'package:nexo/features/auth/presentation/screens/sign_in_screen.dart';
import 'package:nexo/features/goals/presentation/screens/goals_screen.dart';
import 'package:nexo/features/home/presentation/screens/home_screen.dart';
import 'package:nexo/features/household/presentation/screens/household_setup_screen.dart';
import 'package:nexo/features/intelligence/presentation/screens/intelligence_screen.dart';
import 'package:nexo/features/settings/presentation/screens/settings_screen.dart';
import 'package:nexo/features/transactions/presentation/screens/activity_screen.dart';
import 'package:nexo/shared/presentation/navigation/tabs_shell.dart';

part 'routes.g.dart';

/// Navegador raíz: las rutas que lo usan se abren a pantalla completa, por
/// encima de la barra de pestañas.
final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

// Rutas tipadas (go_router_builder). Se navega con `XRoute(...).go(context)`
// o `.push(context)`; `.location` da la ruta como texto (avisos locales).
// Las rutas fijas como 'new' van antes que ':id' para que no se lean como id.

/// Entrar con el correo.
@TypedGoRoute<SignInRoute>(path: '/sign-in')
class SignInRoute extends GoRouteData with $SignInRoute {
  const SignInRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const SignInScreen();
}

/// Aviso de privacidad y nombre, una vez por cuenta.
@TypedGoRoute<WelcomeRoute>(path: '/welcome')
class WelcomeRoute extends GoRouteData with $WelcomeRoute {
  const WelcomeRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const WelcomeScreen();
}

/// Crear el hogar o unirse con un código.
@TypedGoRoute<HouseholdSetupRoute>(path: '/household')
class HouseholdSetupRoute extends GoRouteData with $HouseholdSetupRoute {
  const HouseholdSetupRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const HouseholdSetupScreen();
}

@TypedStatefulShellRoute<TabsShellRoute>(
  branches: <TypedStatefulShellBranch<StatefulShellBranchData>>[
    TypedStatefulShellBranch<HomeBranch>(
      routes: <TypedRoute<RouteData>>[TypedGoRoute<HomeRoute>(path: '/home')],
    ),
    TypedStatefulShellBranch<ActivityBranch>(
      routes: <TypedRoute<RouteData>>[
        TypedGoRoute<ActivityRoute>(path: '/activity'),
      ],
    ),
    TypedStatefulShellBranch<IntelligenceBranch>(
      routes: <TypedRoute<RouteData>>[
        TypedGoRoute<IntelligenceRoute>(path: '/intelligence'),
      ],
    ),
    TypedStatefulShellBranch<GoalsBranch>(
      routes: <TypedRoute<RouteData>>[TypedGoRoute<GoalsRoute>(path: '/goals')],
    ),
    TypedStatefulShellBranch<SettingsBranch>(
      routes: <TypedRoute<RouteData>>[
        TypedGoRoute<SettingsRoute>(
          path: '/settings',
          routes: <TypedRoute<RouteData>>[
            TypedGoRoute<PinCreateRoute>(path: 'pin/new'),
            TypedGoRoute<PinChangeRoute>(path: 'pin/edit'),
            TypedGoRoute<PinDisableRoute>(path: 'pin/off'),
          ],
        ),
      ],
    ),
  ],
)
class TabsShellRoute extends StatefulShellRouteData {
  const TabsShellRoute();

  @override
  Widget builder(
    BuildContext context,
    GoRouterState state,
    StatefulNavigationShell navigationShell,
  ) => TabsShell(shell: navigationShell);
}

class HomeBranch extends StatefulShellBranchData {
  const HomeBranch();
}

class ActivityBranch extends StatefulShellBranchData {
  const ActivityBranch();
}

class IntelligenceBranch extends StatefulShellBranchData {
  const IntelligenceBranch();
}

class GoalsBranch extends StatefulShellBranchData {
  const GoalsBranch();
}

class SettingsBranch extends StatefulShellBranchData {
  const SettingsBranch();
}

class HomeRoute extends GoRouteData with $HomeRoute {
  const HomeRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const HomeScreen();
}

class ActivityRoute extends GoRouteData with $ActivityRoute {
  const ActivityRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const ActivityScreen();
}

class IntelligenceRoute extends GoRouteData with $IntelligenceRoute {
  const IntelligenceRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const IntelligenceScreen();
}

class GoalsRoute extends GoRouteData with $GoalsRoute {
  const GoalsRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const GoalsScreen();
}

class SettingsRoute extends GoRouteData with $SettingsRoute {
  const SettingsRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const SettingsScreen();
}

class PinCreateRoute extends GoRouteData with $PinCreateRoute {
  const PinCreateRoute();

  static final GlobalKey<NavigatorState> $parentNavigatorKey = rootNavigatorKey;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const PinFlowScreen(flow: PinFlow.create);
}

class PinChangeRoute extends GoRouteData with $PinChangeRoute {
  const PinChangeRoute();

  static final GlobalKey<NavigatorState> $parentNavigatorKey = rootNavigatorKey;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const PinFlowScreen(flow: PinFlow.change);
}

class PinDisableRoute extends GoRouteData with $PinDisableRoute {
  const PinDisableRoute();

  static final GlobalKey<NavigatorState> $parentNavigatorKey = rootNavigatorKey;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const PinFlowScreen(flow: PinFlow.disable);
}
