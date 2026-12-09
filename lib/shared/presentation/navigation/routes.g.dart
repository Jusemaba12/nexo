// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'routes.dart';

// **************************************************************************
// GoRouterGenerator
// **************************************************************************

List<RouteBase> get $appRoutes => [
  $signInRoute,
  $welcomeRoute,
  $pinSetupRoute,
  $householdSetupRoute,
  $tabsShellRoute,
];

RouteBase get $signInRoute => GoRouteData.$route(
  path: '/sign-in',
  hasOverriddenOnExit: false,
  factory: $SignInRoute._fromState,
);

mixin $SignInRoute on GoRouteData {
  static SignInRoute _fromState(GoRouterState state) => const SignInRoute();

  @override
  String get location => GoRouteData.$location('/sign-in');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $welcomeRoute => GoRouteData.$route(
  path: '/welcome',
  hasOverriddenOnExit: false,
  factory: $WelcomeRoute._fromState,
);

mixin $WelcomeRoute on GoRouteData {
  static WelcomeRoute _fromState(GoRouterState state) => const WelcomeRoute();

  @override
  String get location => GoRouteData.$location('/welcome');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $pinSetupRoute => GoRouteData.$route(
  path: '/pin',
  hasOverriddenOnExit: false,
  factory: $PinSetupRoute._fromState,
);

mixin $PinSetupRoute on GoRouteData {
  static PinSetupRoute _fromState(GoRouterState state) => const PinSetupRoute();

  @override
  String get location => GoRouteData.$location('/pin');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $householdSetupRoute => GoRouteData.$route(
  path: '/household',
  hasOverriddenOnExit: false,
  factory: $HouseholdSetupRoute._fromState,
);

mixin $HouseholdSetupRoute on GoRouteData {
  static HouseholdSetupRoute _fromState(GoRouterState state) =>
      const HouseholdSetupRoute();

  @override
  String get location => GoRouteData.$location('/household');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $tabsShellRoute => StatefulShellRouteData.$route(
  factory: $TabsShellRouteExtension._fromState,
  branches: [
    StatefulShellBranchData.$branch(
      routes: [
        GoRouteData.$route(
          path: '/home',
          hasOverriddenOnExit: false,
          factory: $HomeRoute._fromState,
          routes: [
            GoRouteData.$route(
              path: 'budgets',
              hasOverriddenOnExit: false,
              parentNavigatorKey: BudgetsRoute.$parentNavigatorKey,
              factory: $BudgetsRoute._fromState,
            ),
            GoRouteData.$route(
              path: 'available',
              hasOverriddenOnExit: false,
              parentNavigatorKey: AvailableRoute.$parentNavigatorKey,
              factory: $AvailableRoute._fromState,
            ),
            GoRouteData.$route(
              path: 'distributions/:id',
              hasOverriddenOnExit: false,
              parentNavigatorKey: DistributionRoute.$parentNavigatorKey,
              factory: $DistributionRoute._fromState,
            ),
            GoRouteData.$route(
              path: 'incomes/new',
              hasOverriddenOnExit: false,
              parentNavigatorKey: IncomeNewRoute.$parentNavigatorKey,
              factory: $IncomeNewRoute._fromState,
            ),
            GoRouteData.$route(
              path: 'incomes/:id',
              hasOverriddenOnExit: false,
              parentNavigatorKey: IncomeEditRoute.$parentNavigatorKey,
              factory: $IncomeEditRoute._fromState,
            ),
            GoRouteData.$route(
              path: 'obligations',
              hasOverriddenOnExit: false,
              parentNavigatorKey: ObligationsRoute.$parentNavigatorKey,
              factory: $ObligationsRoute._fromState,
            ),
            GoRouteData.$route(
              path: 'obligations/new',
              hasOverriddenOnExit: false,
              parentNavigatorKey: ObligationNewRoute.$parentNavigatorKey,
              factory: $ObligationNewRoute._fromState,
            ),
            GoRouteData.$route(
              path: 'obligations/:id',
              hasOverriddenOnExit: false,
              parentNavigatorKey: ObligationEditRoute.$parentNavigatorKey,
              factory: $ObligationEditRoute._fromState,
            ),
            GoRouteData.$route(
              path: 'loans',
              hasOverriddenOnExit: false,
              parentNavigatorKey: LoansRoute.$parentNavigatorKey,
              factory: $LoansRoute._fromState,
              routes: [
                GoRouteData.$route(
                  path: 'new',
                  hasOverriddenOnExit: false,
                  parentNavigatorKey: LoanNewRoute.$parentNavigatorKey,
                  factory: $LoanNewRoute._fromState,
                ),
                GoRouteData.$route(
                  path: 'from-income',
                  hasOverriddenOnExit: false,
                  parentNavigatorKey: LoanIncomeRoute.$parentNavigatorKey,
                  factory: $LoanIncomeRoute._fromState,
                ),
                GoRouteData.$route(
                  path: ':id',
                  hasOverriddenOnExit: false,
                  parentNavigatorKey: LoanDetailRoute.$parentNavigatorKey,
                  factory: $LoanDetailRoute._fromState,
                  routes: [
                    GoRouteData.$route(
                      path: 'edit',
                      hasOverriddenOnExit: false,
                      parentNavigatorKey: LoanEditRoute.$parentNavigatorKey,
                      factory: $LoanEditRoute._fromState,
                    ),
                    GoRouteData.$route(
                      path: 'repay',
                      hasOverriddenOnExit: false,
                      parentNavigatorKey:
                          LoanRepaymentRoute.$parentNavigatorKey,
                      factory: $LoanRepaymentRoute._fromState,
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ],
    ),
    StatefulShellBranchData.$branch(
      routes: [
        GoRouteData.$route(
          path: '/activity',
          hasOverriddenOnExit: false,
          factory: $ActivityRoute._fromState,
          routes: [
            GoRouteData.$route(
              path: 'review',
              hasOverriddenOnExit: false,
              parentNavigatorKey: BankReviewRoute.$parentNavigatorKey,
              factory: $BankReviewRoute._fromState,
            ),
            GoRouteData.$route(
              path: ':id',
              hasOverriddenOnExit: false,
              parentNavigatorKey: TransactionDetailRoute.$parentNavigatorKey,
              factory: $TransactionDetailRoute._fromState,
            ),
          ],
        ),
      ],
    ),
    StatefulShellBranchData.$branch(
      routes: [
        GoRouteData.$route(
          path: '/intelligence',
          hasOverriddenOnExit: false,
          factory: $IntelligenceRoute._fromState,
          routes: [
            GoRouteData.$route(
              path: 'projection',
              hasOverriddenOnExit: false,
              parentNavigatorKey: ProjectionRoute.$parentNavigatorKey,
              factory: $ProjectionRoute._fromState,
            ),
            GoRouteData.$route(
              path: 'simulator',
              hasOverriddenOnExit: false,
              parentNavigatorKey: SimulatorRoute.$parentNavigatorKey,
              factory: $SimulatorRoute._fromState,
            ),
          ],
        ),
      ],
    ),
    StatefulShellBranchData.$branch(
      routes: [
        GoRouteData.$route(
          path: '/goals',
          hasOverriddenOnExit: false,
          factory: $GoalsRoute._fromState,
          routes: [
            GoRouteData.$route(
              path: 'new',
              hasOverriddenOnExit: false,
              parentNavigatorKey: GoalNewRoute.$parentNavigatorKey,
              factory: $GoalNewRoute._fromState,
            ),
            GoRouteData.$route(
              path: ':id',
              hasOverriddenOnExit: false,
              parentNavigatorKey: GoalEditRoute.$parentNavigatorKey,
              factory: $GoalEditRoute._fromState,
            ),
          ],
        ),
      ],
    ),
    StatefulShellBranchData.$branch(
      routes: [
        GoRouteData.$route(
          path: '/settings',
          hasOverriddenOnExit: false,
          factory: $SettingsRoute._fromState,
          routes: [
            GoRouteData.$route(
              path: 'pin/edit',
              hasOverriddenOnExit: false,
              parentNavigatorKey: PinChangeRoute.$parentNavigatorKey,
              factory: $PinChangeRoute._fromState,
            ),
            GoRouteData.$route(
              path: 'profile',
              hasOverriddenOnExit: false,
              parentNavigatorKey: ProfileRoute.$parentNavigatorKey,
              factory: $ProfileRoute._fromState,
            ),
            GoRouteData.$route(
              path: 'accounts/new',
              hasOverriddenOnExit: false,
              parentNavigatorKey: AccountNewRoute.$parentNavigatorKey,
              factory: $AccountNewRoute._fromState,
            ),
            GoRouteData.$route(
              path: 'accounts/:id/edit',
              hasOverriddenOnExit: false,
              parentNavigatorKey: AccountEditRoute.$parentNavigatorKey,
              factory: $AccountEditRoute._fromState,
            ),
            GoRouteData.$route(
              path: 'bank-email',
              hasOverriddenOnExit: false,
              parentNavigatorKey: BankEmailRoute.$parentNavigatorKey,
              factory: $BankEmailRoute._fromState,
            ),
            GoRouteData.$route(
              path: 'accounts/:id/import',
              hasOverriddenOnExit: false,
              parentNavigatorKey: StatementImportRoute.$parentNavigatorKey,
              factory: $StatementImportRoute._fromState,
            ),
          ],
        ),
      ],
    ),
  ],
);

extension $TabsShellRouteExtension on TabsShellRoute {
  static TabsShellRoute _fromState(GoRouterState state) =>
      const TabsShellRoute();
}

mixin $HomeRoute on GoRouteData {
  static HomeRoute _fromState(GoRouterState state) => const HomeRoute();

  @override
  String get location => GoRouteData.$location('/home');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $BudgetsRoute on GoRouteData {
  static BudgetsRoute _fromState(GoRouterState state) => const BudgetsRoute();

  @override
  String get location => GoRouteData.$location('/home/budgets');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $AvailableRoute on GoRouteData {
  static AvailableRoute _fromState(GoRouterState state) =>
      const AvailableRoute();

  @override
  String get location => GoRouteData.$location('/home/available');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $DistributionRoute on GoRouteData {
  static DistributionRoute _fromState(GoRouterState state) =>
      DistributionRoute(id: state.pathParameters['id']!);

  DistributionRoute get _self => this as DistributionRoute;

  @override
  String get location => GoRouteData.$location(
    '/home/distributions/${Uri.encodeComponent(_self.id)}',
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $IncomeNewRoute on GoRouteData {
  static IncomeNewRoute _fromState(GoRouterState state) =>
      const IncomeNewRoute();

  @override
  String get location => GoRouteData.$location('/home/incomes/new');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $IncomeEditRoute on GoRouteData {
  static IncomeEditRoute _fromState(GoRouterState state) =>
      IncomeEditRoute(id: state.pathParameters['id']!);

  IncomeEditRoute get _self => this as IncomeEditRoute;

  @override
  String get location =>
      GoRouteData.$location('/home/incomes/${Uri.encodeComponent(_self.id)}');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $ObligationsRoute on GoRouteData {
  static ObligationsRoute _fromState(GoRouterState state) =>
      const ObligationsRoute();

  @override
  String get location => GoRouteData.$location('/home/obligations');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $ObligationNewRoute on GoRouteData {
  static ObligationNewRoute _fromState(GoRouterState state) =>
      const ObligationNewRoute();

  @override
  String get location => GoRouteData.$location('/home/obligations/new');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $ObligationEditRoute on GoRouteData {
  static ObligationEditRoute _fromState(GoRouterState state) =>
      ObligationEditRoute(id: state.pathParameters['id']!);

  ObligationEditRoute get _self => this as ObligationEditRoute;

  @override
  String get location => GoRouteData.$location(
    '/home/obligations/${Uri.encodeComponent(_self.id)}',
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $LoansRoute on GoRouteData {
  static LoansRoute _fromState(GoRouterState state) => const LoansRoute();

  @override
  String get location => GoRouteData.$location('/home/loans');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $LoanNewRoute on GoRouteData {
  static LoanNewRoute _fromState(GoRouterState state) =>
      LoanNewRoute(transactionId: state.uri.queryParameters['transaction-id']);

  LoanNewRoute get _self => this as LoanNewRoute;

  @override
  String get location => GoRouteData.$location(
    '/home/loans/new',
    queryParams: {
      if (_self.transactionId != null) 'transaction-id': _self.transactionId,
    },
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $LoanIncomeRoute on GoRouteData {
  static LoanIncomeRoute _fromState(GoRouterState state) => LoanIncomeRoute(
    transactionId: state.uri.queryParameters['transaction-id']!,
  );

  LoanIncomeRoute get _self => this as LoanIncomeRoute;

  @override
  String get location => GoRouteData.$location(
    '/home/loans/from-income',
    queryParams: {'transaction-id': _self.transactionId},
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $LoanDetailRoute on GoRouteData {
  static LoanDetailRoute _fromState(GoRouterState state) =>
      LoanDetailRoute(id: state.pathParameters['id']!);

  LoanDetailRoute get _self => this as LoanDetailRoute;

  @override
  String get location =>
      GoRouteData.$location('/home/loans/${Uri.encodeComponent(_self.id)}');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $LoanEditRoute on GoRouteData {
  static LoanEditRoute _fromState(GoRouterState state) =>
      LoanEditRoute(id: state.pathParameters['id']!);

  LoanEditRoute get _self => this as LoanEditRoute;

  @override
  String get location => GoRouteData.$location(
    '/home/loans/${Uri.encodeComponent(_self.id)}/edit',
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $LoanRepaymentRoute on GoRouteData {
  static LoanRepaymentRoute _fromState(GoRouterState state) =>
      LoanRepaymentRoute(id: state.pathParameters['id']!);

  LoanRepaymentRoute get _self => this as LoanRepaymentRoute;

  @override
  String get location => GoRouteData.$location(
    '/home/loans/${Uri.encodeComponent(_self.id)}/repay',
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $ActivityRoute on GoRouteData {
  static ActivityRoute _fromState(GoRouterState state) => const ActivityRoute();

  @override
  String get location => GoRouteData.$location('/activity');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $BankReviewRoute on GoRouteData {
  static BankReviewRoute _fromState(GoRouterState state) =>
      const BankReviewRoute();

  @override
  String get location => GoRouteData.$location('/activity/review');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $TransactionDetailRoute on GoRouteData {
  static TransactionDetailRoute _fromState(GoRouterState state) =>
      TransactionDetailRoute(id: state.pathParameters['id']!);

  TransactionDetailRoute get _self => this as TransactionDetailRoute;

  @override
  String get location =>
      GoRouteData.$location('/activity/${Uri.encodeComponent(_self.id)}');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $IntelligenceRoute on GoRouteData {
  static IntelligenceRoute _fromState(GoRouterState state) =>
      const IntelligenceRoute();

  @override
  String get location => GoRouteData.$location('/intelligence');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $ProjectionRoute on GoRouteData {
  static ProjectionRoute _fromState(GoRouterState state) =>
      const ProjectionRoute();

  @override
  String get location => GoRouteData.$location('/intelligence/projection');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $SimulatorRoute on GoRouteData {
  static SimulatorRoute _fromState(GoRouterState state) =>
      const SimulatorRoute();

  @override
  String get location => GoRouteData.$location('/intelligence/simulator');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $GoalsRoute on GoRouteData {
  static GoalsRoute _fromState(GoRouterState state) => const GoalsRoute();

  @override
  String get location => GoRouteData.$location('/goals');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $GoalNewRoute on GoRouteData {
  static GoalNewRoute _fromState(GoRouterState state) => const GoalNewRoute();

  @override
  String get location => GoRouteData.$location('/goals/new');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $GoalEditRoute on GoRouteData {
  static GoalEditRoute _fromState(GoRouterState state) =>
      GoalEditRoute(id: state.pathParameters['id']!);

  GoalEditRoute get _self => this as GoalEditRoute;

  @override
  String get location =>
      GoRouteData.$location('/goals/${Uri.encodeComponent(_self.id)}');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $SettingsRoute on GoRouteData {
  static SettingsRoute _fromState(GoRouterState state) => const SettingsRoute();

  @override
  String get location => GoRouteData.$location('/settings');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $PinChangeRoute on GoRouteData {
  static PinChangeRoute _fromState(GoRouterState state) =>
      const PinChangeRoute();

  @override
  String get location => GoRouteData.$location('/settings/pin/edit');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $ProfileRoute on GoRouteData {
  static ProfileRoute _fromState(GoRouterState state) => const ProfileRoute();

  @override
  String get location => GoRouteData.$location('/settings/profile');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $AccountNewRoute on GoRouteData {
  static AccountNewRoute _fromState(GoRouterState state) =>
      const AccountNewRoute();

  @override
  String get location => GoRouteData.$location('/settings/accounts/new');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $AccountEditRoute on GoRouteData {
  static AccountEditRoute _fromState(GoRouterState state) =>
      AccountEditRoute(id: state.pathParameters['id']!);

  AccountEditRoute get _self => this as AccountEditRoute;

  @override
  String get location => GoRouteData.$location(
    '/settings/accounts/${Uri.encodeComponent(_self.id)}/edit',
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $BankEmailRoute on GoRouteData {
  static BankEmailRoute _fromState(GoRouterState state) =>
      const BankEmailRoute();

  @override
  String get location => GoRouteData.$location('/settings/bank-email');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $StatementImportRoute on GoRouteData {
  static StatementImportRoute _fromState(GoRouterState state) =>
      StatementImportRoute(id: state.pathParameters['id']!);

  StatementImportRoute get _self => this as StatementImportRoute;

  @override
  String get location => GoRouteData.$location(
    '/settings/accounts/${Uri.encodeComponent(_self.id)}/import',
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}
