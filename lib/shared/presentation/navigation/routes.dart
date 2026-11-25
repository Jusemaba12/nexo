import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nexo/features/account/presentation/screens/profile_screen.dart';
import 'package:nexo/features/account/presentation/screens/welcome_screen.dart';
import 'package:nexo/features/auth/presentation/screens/change_pin_screen.dart';
import 'package:nexo/features/auth/presentation/screens/pin_setup_screen.dart';
import 'package:nexo/features/auth/presentation/screens/sign_in_screen.dart';
import 'package:nexo/features/budgets/presentation/screens/budgets_screen.dart';
import 'package:nexo/features/goals/presentation/screens/goal_form_screen.dart';
import 'package:nexo/features/home/presentation/screens/home_screen.dart';
import 'package:nexo/features/household/presentation/screens/household_setup_screen.dart';
import 'package:nexo/features/intelligence/presentation/screens/intelligence_screen.dart';
import 'package:nexo/features/loans/presentation/screens/loan_detail_screen.dart';
import 'package:nexo/features/loans/presentation/screens/loan_form_screen.dart';
import 'package:nexo/features/loans/presentation/screens/loan_repayment_screen.dart';
import 'package:nexo/features/loans/presentation/screens/loans_screen.dart';
import 'package:nexo/features/obligations/presentation/screens/obligation_form_screen.dart';
import 'package:nexo/features/obligations/presentation/screens/obligations_screen.dart';
import 'package:nexo/features/plan/presentation/screens/plan_screen.dart';
import 'package:nexo/features/planning/presentation/screens/available_screen.dart';
import 'package:nexo/features/planning/presentation/screens/distribution_screen.dart';
import 'package:nexo/features/planning/presentation/screens/income_form_screen.dart';
import 'package:nexo/features/planning/presentation/screens/projection_screen.dart';
import 'package:nexo/features/planning/presentation/screens/simulator_screen.dart';
import 'package:nexo/features/settings/presentation/screens/settings_screen.dart';
import 'package:nexo/features/sources/presentation/screens/bank_email_screen.dart';
import 'package:nexo/features/sources/presentation/screens/bank_review_screen.dart';
import 'package:nexo/features/sources/presentation/screens/statement_import_screen.dart';
import 'package:nexo/features/transactions/presentation/screens/account_form_screen.dart';
import 'package:nexo/features/transactions/presentation/screens/activity_screen.dart';
import 'package:nexo/features/transactions/presentation/screens/transaction_detail_screen.dart';
import 'package:nexo/features/transactions/presentation/screens/transaction_form_screen.dart';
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

/// Crear el PIN de este teléfono (obligatorio) y, si hay, activar la
/// biometría.
@TypedGoRoute<PinSetupRoute>(path: '/pin')
class PinSetupRoute extends GoRouteData with $PinSetupRoute {
  const PinSetupRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const PinSetupScreen();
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
      routes: <TypedRoute<RouteData>>[
        TypedGoRoute<HomeRoute>(
          path: '/home',
          routes: <TypedRoute<RouteData>>[
            TypedGoRoute<BudgetsRoute>(path: 'budgets'),
            TypedGoRoute<AvailableRoute>(path: 'available'),
            TypedGoRoute<DistributionRoute>(path: 'distributions/:id'),
            TypedGoRoute<IncomeNewRoute>(path: 'incomes/new'),
            TypedGoRoute<IncomeEditRoute>(path: 'incomes/:id'),
            TypedGoRoute<ObligationsRoute>(path: 'obligations'),
            TypedGoRoute<ObligationNewRoute>(path: 'obligations/new'),
            TypedGoRoute<ObligationEditRoute>(path: 'obligations/:id'),
            TypedGoRoute<LoansRoute>(
              path: 'loans',
              routes: <TypedRoute<RouteData>>[
                TypedGoRoute<LoanNewRoute>(path: 'new'),
                TypedGoRoute<LoanDetailRoute>(
                  path: ':id',
                  routes: <TypedRoute<RouteData>>[
                    TypedGoRoute<LoanEditRoute>(path: 'edit'),
                    TypedGoRoute<LoanRepaymentRoute>(path: 'repay'),
                  ],
                ),
              ],
            ),
          ],
        ),
      ],
    ),
    TypedStatefulShellBranch<ActivityBranch>(
      routes: <TypedRoute<RouteData>>[
        TypedGoRoute<ActivityRoute>(
          path: '/activity',
          routes: <TypedRoute<RouteData>>[
            TypedGoRoute<TransactionNewRoute>(path: 'new'),
            TypedGoRoute<BankReviewRoute>(path: 'review'),
            TypedGoRoute<TransactionDetailRoute>(path: ':id'),
          ],
        ),
      ],
    ),
    TypedStatefulShellBranch<IntelligenceBranch>(
      routes: <TypedRoute<RouteData>>[
        TypedGoRoute<IntelligenceRoute>(
          path: '/intelligence',
          routes: <TypedRoute<RouteData>>[
            TypedGoRoute<ProjectionRoute>(path: 'projection'),
            TypedGoRoute<SimulatorRoute>(path: 'simulator'),
          ],
        ),
      ],
    ),
    TypedStatefulShellBranch<GoalsBranch>(
      routes: <TypedRoute<RouteData>>[
        TypedGoRoute<GoalsRoute>(
          path: '/goals',
          routes: <TypedRoute<RouteData>>[
            TypedGoRoute<GoalNewRoute>(path: 'new'),
            TypedGoRoute<GoalEditRoute>(path: ':id'),
          ],
        ),
      ],
    ),
    TypedStatefulShellBranch<SettingsBranch>(
      routes: <TypedRoute<RouteData>>[
        TypedGoRoute<SettingsRoute>(
          path: '/settings',
          routes: <TypedRoute<RouteData>>[
            TypedGoRoute<PinChangeRoute>(path: 'pin/edit'),
            TypedGoRoute<ProfileRoute>(path: 'profile'),
            TypedGoRoute<AccountNewRoute>(path: 'accounts/new'),
            TypedGoRoute<AccountEditRoute>(path: 'accounts/:id/edit'),
            TypedGoRoute<BankEmailRoute>(path: 'bank-email'),
            TypedGoRoute<StatementImportRoute>(path: 'accounts/:id/import'),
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

/// Pestaña Plan (presupuestos, pagos fijos, metas y préstamos). Conserva
/// la ruta de Metas para no cambiar las direcciones de sus pantallas.
class GoalsRoute extends GoRouteData with $GoalsRoute {
  const GoalsRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const PlanScreen();
}

class SettingsRoute extends GoRouteData with $SettingsRoute {
  const SettingsRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const SettingsScreen();
}

class PinChangeRoute extends GoRouteData with $PinChangeRoute {
  const PinChangeRoute();

  static final GlobalKey<NavigatorState> $parentNavigatorKey = rootNavigatorKey;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const ChangePinScreen();
}

/// Registrar un movimiento a mano, a pantalla completa.
class TransactionNewRoute extends GoRouteData with $TransactionNewRoute {
  const TransactionNewRoute();

  static final GlobalKey<NavigatorState> $parentNavigatorKey = rootNavigatorKey;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const TransactionFormScreen();
}

class TransactionDetailRoute extends GoRouteData with $TransactionDetailRoute {
  const TransactionDetailRoute({required this.id});

  static final GlobalKey<NavigatorState> $parentNavigatorKey = rootNavigatorKey;

  final String id;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      TransactionDetailScreen(transactionId: id);
}

/// Añadir una cuenta con su saldo de hoy.
class AccountNewRoute extends GoRouteData with $AccountNewRoute {
  const AccountNewRoute();

  static final GlobalKey<NavigatorState> $parentNavigatorKey = rootNavigatorKey;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const AccountFormScreen();
}

/// Préstamos del hogar.
class LoansRoute extends GoRouteData with $LoansRoute {
  const LoansRoute();

  static final GlobalKey<NavigatorState> $parentNavigatorKey = rootNavigatorKey;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const LoansScreen();
}

/// Registrar un préstamo; con [transactionId], a partir de ese gasto.
class LoanNewRoute extends GoRouteData with $LoanNewRoute {
  const LoanNewRoute({this.transactionId});

  final String? transactionId;

  static final GlobalKey<NavigatorState> $parentNavigatorKey = rootNavigatorKey;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      LoanFormScreen(fromTransactionId: transactionId);
}

class LoanDetailRoute extends GoRouteData with $LoanDetailRoute {
  const LoanDetailRoute({required this.id});

  final String id;

  static final GlobalKey<NavigatorState> $parentNavigatorKey = rootNavigatorKey;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      LoanDetailScreen(loanId: id);
}

class LoanEditRoute extends GoRouteData with $LoanEditRoute {
  const LoanEditRoute({required this.id});

  final String id;

  static final GlobalKey<NavigatorState> $parentNavigatorKey = rootNavigatorKey;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      LoanFormScreen(loanId: id);
}

/// Registrar un abono; con [transactionId], a partir de ese ingreso.
class LoanRepaymentRoute extends GoRouteData with $LoanRepaymentRoute {
  const LoanRepaymentRoute({required this.id, this.transactionId});

  final String id;
  final String? transactionId;

  static final GlobalKey<NavigatorState> $parentNavigatorKey = rootNavigatorKey;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      LoanRepaymentScreen(loanId: id, fromTransactionId: transactionId);
}

/// Perfil: foto, nombre, correo y sesión.
class ProfileRoute extends GoRouteData with $ProfileRoute {
  const ProfileRoute();

  static final GlobalKey<NavigatorState> $parentNavigatorKey = rootNavigatorKey;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const ProfileScreen();
}

/// Editar el nombre, el banco y la categoría de una cuenta.
class AccountEditRoute extends GoRouteData with $AccountEditRoute {
  const AccountEditRoute({required this.id});

  final String id;

  static final GlobalKey<NavigatorState> $parentNavigatorKey = rootNavigatorKey;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      AccountFormScreen(accountId: id);
}

/// Correos del banco por revisar.
class BankReviewRoute extends GoRouteData with $BankReviewRoute {
  const BankReviewRoute();

  static final GlobalKey<NavigatorState> $parentNavigatorKey = rootNavigatorKey;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const BankReviewScreen();
}

/// Script de Gmail para las alertas del banco.
class BankEmailRoute extends GoRouteData with $BankEmailRoute {
  const BankEmailRoute();

  static final GlobalKey<NavigatorState> $parentNavigatorKey = rootNavigatorKey;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const BankEmailScreen();
}

/// Importar el extracto en PDF de una cuenta.
class StatementImportRoute extends GoRouteData with $StatementImportRoute {
  const StatementImportRoute({required this.id});

  static final GlobalKey<NavigatorState> $parentNavigatorKey = rootNavigatorKey;

  final String id;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      StatementImportScreen(accountId: id);
}

/// Presupuestos del mes por categoría.
class BudgetsRoute extends GoRouteData with $BudgetsRoute {
  const BudgetsRoute();

  static final GlobalKey<NavigatorState> $parentNavigatorKey = rootNavigatorKey;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const BudgetsScreen();
}

/// Pagos fijos del hogar.
class ObligationsRoute extends GoRouteData with $ObligationsRoute {
  const ObligationsRoute();

  static final GlobalKey<NavigatorState> $parentNavigatorKey = rootNavigatorKey;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const ObligationsScreen();
}

/// Crear un pago fijo.
class ObligationNewRoute extends GoRouteData with $ObligationNewRoute {
  const ObligationNewRoute();

  static final GlobalKey<NavigatorState> $parentNavigatorKey = rootNavigatorKey;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const ObligationFormScreen();
}

/// Editar un pago fijo.
class ObligationEditRoute extends GoRouteData with $ObligationEditRoute {
  const ObligationEditRoute({required this.id});

  static final GlobalKey<NavigatorState> $parentNavigatorKey = rootNavigatorKey;

  final String id;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      ObligationFormScreen(obligationId: id);
}

/// Crear una meta.
class GoalNewRoute extends GoRouteData with $GoalNewRoute {
  const GoalNewRoute();

  static final GlobalKey<NavigatorState> $parentNavigatorKey = rootNavigatorKey;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const GoalFormScreen();
}

/// Editar una meta.
class GoalEditRoute extends GoRouteData with $GoalEditRoute {
  const GoalEditRoute({required this.id});

  static final GlobalKey<NavigatorState> $parentNavigatorKey = rootNavigatorKey;

  final String id;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      GoalFormScreen(goalId: id);
}

/// Detalle del dinero disponible e ingresos esperados.
class AvailableRoute extends GoRouteData with $AvailableRoute {
  const AvailableRoute();

  static final GlobalKey<NavigatorState> $parentNavigatorKey = rootNavigatorKey;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const AvailableScreen();
}

/// Crear un ingreso esperado.
class IncomeNewRoute extends GoRouteData with $IncomeNewRoute {
  const IncomeNewRoute();

  static final GlobalKey<NavigatorState> $parentNavigatorKey = rootNavigatorKey;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const IncomeFormScreen();
}

/// Editar un ingreso esperado.
class IncomeEditRoute extends GoRouteData with $IncomeEditRoute {
  const IncomeEditRoute({required this.id});

  static final GlobalKey<NavigatorState> $parentNavigatorKey = rootNavigatorKey;

  final String id;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      IncomeFormScreen(incomeId: id);
}

/// Propuesta de reparto de un ingreso.
class DistributionRoute extends GoRouteData with $DistributionRoute {
  const DistributionRoute({required this.id});

  static final GlobalKey<NavigatorState> $parentNavigatorKey = rootNavigatorKey;

  final String id;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      DistributionScreen(distributionId: id);
}

/// Proyección del saldo.
class ProjectionRoute extends GoRouteData with $ProjectionRoute {
  const ProjectionRoute();

  static final GlobalKey<NavigatorState> $parentNavigatorKey = rootNavigatorKey;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const ProjectionScreen();
}

/// Simulador de compras.
class SimulatorRoute extends GoRouteData with $SimulatorRoute {
  const SimulatorRoute();

  static final GlobalKey<NavigatorState> $parentNavigatorKey = rootNavigatorKey;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const SimulatorScreen();
}
