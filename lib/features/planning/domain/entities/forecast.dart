import 'package:nexo/shared/domain/money.dart';

/// Riesgo de liquidez: [short], el saldo queda negativo; [tight], toca lo
/// reservado (metas y montos libres); [ok], no.
enum LiquidityRisk { ok, tight, short }

/// De dónde sale el gasto variable estimado.
enum VariableBasis { history, budgets, none }

/// programado: pago fijo; esperado: ingreso registrado; compra: la del
/// simulador.
enum ForecastCertainty { scheduled, expected, estimated, purchase }

class ForecastPoint {
  const ForecastPoint({required this.date, required this.balance});

  final DateTime date;
  final Money balance;
}

class ForecastEvent {
  const ForecastEvent({
    required this.date,
    required this.name,
    required this.amount,
    required this.certainty,
  });

  final DateTime date;
  final String name;

  /// Con signo: positivo entra, negativo sale.
  final Money amount;
  final ForecastCertainty certainty;
}

/// Resumen de un horizonte (7, 15, 30, 90 o 365 días).
class ForecastHorizon {
  const ForecastHorizon({
    required this.days,
    required this.endDate,
    required this.end,
    required this.lowestDate,
    required this.lowest,
    required this.risk,
  });

  final int days;
  final DateTime endDate;
  final Money end;
  final DateTime lowestDate;
  final Money lowest;
  final LiquidityRisk risk;
}

class ForecastMonth {
  const ForecastMonth({
    required this.month,
    required this.incomes,
    required this.obligations,
    required this.variable,
    required this.net,
    required this.complete,
  });

  final DateTime month;
  final Money incomes;
  final Money obligations;

  /// Estimado.
  final Money variable;
  final Money net;
  final bool complete;
}

/// Proyección del saldo a un año (§6.8). Lo programado y lo esperado son
/// datos del hogar; el gasto variable es una estimación.
class Projection {
  const Projection({
    required this.today,
    required this.start,
    required this.reserved,
    required this.dailyVariable,
    required this.variableBasis,
    required this.horizons,
    required this.points,
    required this.events,
    required this.months,
    required this.savingsCapacity,
    this.receivables = Receivables.none,
  });

  final DateTime today;
  final Money start;
  final Money reserved;
  final Money dailyVariable;
  final VariableBasis variableBasis;
  final List<ForecastHorizon> horizons;
  final List<ForecastPoint> points;
  final List<ForecastEvent> events;
  final List<ForecastMonth> months;
  final Money savingsCapacity;

  /// Dinero prestado por recuperar. No entra en el saldo proyectado.
  final Receivables receivables;

  ForecastHorizon horizon(int days) =>
      horizons.firstWhere((ForecastHorizon h) => h.days == days);
}

/// Lo que falta por recuperar de los préstamos (ADR-019): [probable] tiene
/// fecha de devolución futura; [unconfirmed] está vencido o sin fecha.
class Receivables {
  const Receivables({
    required this.pending,
    required this.probable,
    required this.unconfirmed,
  });

  static const Receivables none = Receivables(
    pending: Money.zero(currency: Currency.cop),
    probable: Money.zero(currency: Currency.cop),
    unconfirmed: Money.zero(currency: Currency.cop),
  );

  final Money pending;
  final Money probable;
  final Money unconfirmed;
}

enum PaymentMethod { account, card }

/// Lo que se quiere comprar (§7).
class PurchaseDraft {
  const PurchaseDraft({
    required this.name,
    required this.amount,
    required this.date,
    required this.method,
    this.installments = 1,
    this.monthlyRatePercent = 0,
    this.extra = const Money.zero(currency: Currency.cop),
  });

  static const int maxInstallments = 48;
  static const double maxMonthlyRatePercent = 10;

  final String name;
  final Money amount;
  final DateTime date;
  final PaymentMethod method;
  final int installments;

  /// Interés mensual en porcentaje (2 = 2 %).
  final double monthlyRatePercent;

  /// Gastos asociados (envío, instalación…).
  final Money extra;
}

class CategoryCut {
  const CategoryCut({required this.category, required this.monthly});

  final String category;
  final Money monthly;
}

/// Resultado del simulador: comprar ahora, más adelante o ajustando gastos.
class SimulationResult {
  const SimulationResult({
    required this.totalCost,
    required this.interest,
    required this.monthlyPayment,
    required this.riskBefore,
    required this.riskNow,
    required this.lowestNow,
    required this.lowestDateNow,
    required this.touchesReserved,
    required this.balanceAfter,
    required this.monthlyCut,
    required this.cutMonths,
    required this.cutFeasible,
    required this.cuts,
    this.laterDate,
  });

  final Money totalCost;
  final Money interest;
  final Money monthlyPayment;
  final LiquidityRisk riskBefore;
  final LiquidityRisk riskNow;
  final Money lowestNow;
  final DateTime lowestDateNow;

  /// Cuánto de lo reservado se tocaría comprando en la fecha elegida.
  final Money touchesReserved;
  final Money balanceAfter;

  /// Primera fecha en que no toca lo reservado; nula si no hay en un año.
  final DateTime? laterDate;
  final Money monthlyCut;
  final int cutMonths;
  final bool cutFeasible;
  final List<CategoryCut> cuts;

  bool get fitsNow => touchesReserved.isZero;
}
