import 'package:nexo/features/planning/domain/entities/forecast.dart';
import 'package:nexo/features/transactions/infrastructure/mappers/finance_mapper.dart';
import 'package:nexo/shared/domain/money.dart';

Money _cop(Object? cents) =>
    Money(minor: (cents as num?)?.toInt() ?? 0, currency: Currency.cop);

DateTime _day(Object? value) {
  final DateTime parsed = DateTime.parse(value! as String);
  return DateTime(parsed.year, parsed.month, parsed.day);
}

LiquidityRisk _risk(Object? value) => switch (value) {
  'short' => LiquidityRisk.short,
  'tight' => LiquidityRisk.tight,
  _ => LiquidityRisk.ok,
};

List<Map<String, dynamic>> _rows(Object? list) => <Map<String, dynamic>>[
  for (final Object? r in list as List<Object?>? ?? const <Object?>[])
    r! as Map<String, dynamic>,
];

/// `data` de la acción `projection` de la función `finance`.
Receivables _receivables(Object? value) {
  if (value is! Map<String, dynamic>) return Receivables.none;
  return Receivables(
    pending: _cop(value['pending_cents']),
    probable: _cop(value['probable_cents']),
    unconfirmed: _cop(value['unconfirmed_cents']),
  );
}

Projection projectionFromJson(Map<String, dynamic> json) => Projection(
  receivables: _receivables(json['receivables']),
  today: _day(json['today']),
  start: _cop(json['start_cents']),
  reserved: _cop(json['reserved_cents']),
  dailyVariable: _cop(json['daily_variable_cents']),
  variableBasis: switch (json['variable_basis']) {
    'history' => VariableBasis.history,
    'budgets' => VariableBasis.budgets,
    _ => VariableBasis.none,
  },
  horizons: <ForecastHorizon>[
    for (final Map<String, dynamic> h in _rows(json['horizons']))
      ForecastHorizon(
        days: (h['days'] as num).toInt(),
        endDate: _day(h['end_date']),
        end: _cop(h['end_cents']),
        lowestDate: _day(h['lowest_date']),
        lowest: _cop(h['lowest_cents']),
        risk: _risk(h['risk']),
      ),
  ],
  points: <ForecastPoint>[
    for (final Map<String, dynamic> p in _rows(json['points']))
      ForecastPoint(date: _day(p['date']), balance: _cop(p['balance_cents'])),
  ],
  events: <ForecastEvent>[
    for (final Map<String, dynamic> e in _rows(json['events']))
      ForecastEvent(
        date: _day(e['date']),
        name: e['name'] as String? ?? '',
        amount: _cop(e['amount_cents']),
        certainty: switch (e['certainty']) {
          'expected' => ForecastCertainty.expected,
          'estimated' => ForecastCertainty.estimated,
          'purchase' => ForecastCertainty.purchase,
          _ => ForecastCertainty.scheduled,
        },
      ),
  ],
  months: <ForecastMonth>[
    for (final Map<String, dynamic> m in _rows(json['months']))
      ForecastMonth(
        month: _day('${m['month']}-01'),
        incomes: _cop(m['incomes_cents']),
        obligations: _cop(m['obligations_cents']),
        variable: _cop(m['variable_cents']),
        net: _cop(m['net_cents']),
        complete: m['complete'] as bool? ?? false,
      ),
  ],
  savingsCapacity: _cop(json['savings_capacity_cents']),
);

/// Cuerpo de la acción `simulate`.
Map<String, Object?> purchaseToJson(PurchaseDraft p) => <String, Object?>{
  'action': 'simulate',
  'purchase': <String, Object?>{
    'name': p.name,
    'amount_cents': p.amount.minor,
    'date': dateKey(p.date),
    'method': p.method == PaymentMethod.card ? 'card' : 'account',
    'installments': p.method == PaymentMethod.card ? p.installments : 1,
    'monthly_rate': p.method == PaymentMethod.card
        ? p.monthlyRatePercent / 100
        : 0,
    'extra_cents': p.extra.minor,
  },
};

/// `data` de la acción `simulate`.
SimulationResult simulationFromJson(Map<String, dynamic> json) {
  final Map<String, dynamic> now = json['now'] as Map<String, dynamic>;
  final Map<String, dynamic> before = json['before'] as Map<String, dynamic>;
  final Map<String, dynamic> adjust = json['adjust'] as Map<String, dynamic>;
  return SimulationResult(
    totalCost: _cop(json['total_cost_cents']),
    interest: _cop(json['interest_cents']),
    monthlyPayment: _cop(json['monthly_payment_cents']),
    riskBefore: _risk(before['risk']),
    riskNow: _risk(now['risk']),
    lowestNow: _cop(now['lowest_cents']),
    lowestDateNow: _day(now['lowest_date']),
    touchesReserved: _cop(now['touches_reserved_cents']),
    balanceAfter: _cop(now['balance_after_cents']),
    laterDate: json['later_date'] == null ? null : _day(json['later_date']),
    monthlyCut: _cop(adjust['monthly_cut_cents']),
    cutMonths: (adjust['months'] as num?)?.toInt() ?? 1,
    cutFeasible: adjust['feasible'] as bool? ?? false,
    cuts: <CategoryCut>[
      for (final Map<String, dynamic> c in _rows(adjust['cuts']))
        CategoryCut(
          category: c['category'] as String,
          monthly: _cop(c['monthly_cents']),
        ),
    ],
  );
}
