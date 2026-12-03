import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:nexo/features/planning/application/use_cases/forecast_use_case.dart';
import 'package:nexo/features/planning/domain/entities/forecast.dart';
import 'package:nexo/features/planning/domain/failures/planning_failures.dart';
import 'package:nexo/features/planning/domain/repositories/forecast_repository.dart';
import 'package:nexo/features/planning/infrastructure/mappers/forecast_mapper.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/domain/result.dart';

import '../../helpers/app_harness.dart';

Money _pesos(int units) => Money.units(units: units, currency: Currency.cop);

/// Respuesta con la forma de la función `finance` (handler_test.ts).
Map<String, dynamic> _projectionJson() => <String, dynamic>{
  'today': '2026-11-24',
  'start_cents': 300000000,
  'reserved_cents': 50000000,
  'daily_variable_cents': 1000000,
  'variable_basis': 'history',
  'horizons': <Object>[
    for (final int d in <int>[7, 15, 30, 90, 365])
      <String, dynamic>{
        'days': d,
        'end_date': '2026-12-23',
        'end_cents': 474600000,
        'lowest_date': '2026-12-14',
        'lowest_cents': 178600000,
        'risk': d == 7 ? 'tight' : 'ok',
      },
  ],
  'points': <Object>[
    <String, dynamic>{'date': '2026-11-24', 'balance_cents': 299000000},
    <String, dynamic>{'date': '2026-11-25', 'balance_cents': 298000000},
  ],
  'events': <Object>[
    <String, dynamic>{
      'date': '2026-11-30',
      'name': 'Arriendo',
      'amount_cents': -100400000,
      'certainty': 'scheduled',
    },
    <String, dynamic>{
      'date': '2026-12-15',
      'name': 'Sueldo',
      'amount_cents': 400000000,
      'certainty': 'expected',
    },
  ],
  'months': <Object>[
    <String, dynamic>{
      'month': '2026-12',
      'incomes_cents': 400000000,
      'obligations_cents': 100400000,
      'variable_cents': 31000000,
      'net_cents': 268600000,
      'complete': true,
    },
  ],
  'savings_capacity_cents': 268600000,
};

Map<String, dynamic> _simulationJson() => <String, dynamic>{
  'total_cost_cents': 140560000,
  'interest_cents': 0,
  'monthly_payment_cents': 0,
  'before': <String, dynamic>{'lowest_cents': 178600000, 'risk': 'ok'},
  'now': <String, dynamic>{
    'lowest_cents': 38040000,
    'lowest_date': '2026-12-14',
    'risk': 'tight',
    'touches_reserved_cents': 11960000,
    'balance_after_cents': 158440000,
  },
  'later_date': '2026-12-15',
  'adjust': <String, dynamic>{
    'monthly_cut_cents': 11960000,
    'months': 1,
    'feasible': true,
    'cuts': <Object>[
      <String, dynamic>{'category': 'restaurants', 'monthly_cents': 8970000},
      <String, dynamic>{'category': 'shopping', 'monthly_cents': 2990000},
    ],
  },
};

class _FakeForecast implements ForecastRepository {
  PurchaseDraft? last;

  @override
  Future<Result<Projection>> projection() async =>
      Ok<Projection>(projectionFromJson(_projectionJson()));

  @override
  Future<Result<SimulationResult>> simulate(PurchaseDraft purchase) async {
    last = purchase;
    return Ok<SimulationResult>(simulationFromJson(_simulationJson()));
  }
}

PurchaseDraft _purchase({int pesos = 1400000, int installments = 1}) =>
    PurchaseDraft(
      name: 'Televisor',
      amount: _pesos(pesos),
      date: DateTime(2026, 11, 24),
      method: PaymentMethod.card,
      installments: installments,
      monthlyRatePercent: 2,
    );

void main() {
  test('lee la proyección y la simulación', () {
    final Projection p = projectionFromJson(_projectionJson());
    expect(p.horizon(30).lowestDate, DateTime(2026, 12, 14));
    expect(p.horizon(7).risk, LiquidityRisk.tight);
    expect(p.events.first.certainty, ForecastCertainty.scheduled);
    expect(p.events.last.amount, _pesos(4000000));
    expect(p.months.single.month, DateTime(2026, 12));
    expect(p.savingsCapacity, _pesos(2686000));

    final SimulationResult s = simulationFromJson(_simulationJson());
    expect(s.fitsNow, isFalse);
    expect(s.laterDate, DateTime(2026, 12, 15));
    expect(s.cuts.first.monthly, _pesos(89700));
  });

  test('la compra se envía con el interés en tanto por uno', () {
    final Map<String, Object?> body = purchaseToJson(
      _purchase(installments: 3),
    );
    final Map<String, Object?> p = body['purchase']! as Map<String, Object?>;
    expect(body['action'], 'simulate');
    expect(p['method'], 'card');
    expect(p['installments'], 3);
    expect(p['monthly_rate'], 0.02);
    expect(p['date'], '2026-11-24');
  });

  test('caso de uso: sin servidor y compras inválidas', () async {
    final _FakeForecast fake = _FakeForecast();
    expect(
      await ForecastUseCase(repository: fake, isAvailable: false).projection(),
      const Err<Projection>(ForecastUnavailableFailure()),
    );
    final ForecastUseCase forecast = ForecastUseCase(
      repository: fake,
      isAvailable: true,
    );
    expect(
      await forecast.simulate(_purchase(pesos: 0)),
      const Err<SimulationResult>(InvalidPurchaseFailure()),
    );
    expect(
      await forecast.simulate(_purchase(installments: 60)),
      const Err<SimulationResult>(InvalidPurchaseFailure()),
    );
    expect((await forecast.simulate(_purchase())).isOk, isTrue);
  });

  testWidgets('Inteligencia → proyección y simulador', (
    WidgetTester tester,
  ) async {
    final _FakeForecast fake = _FakeForecast();
    await pumpUnlockedApp(
      tester,
      clock: () => DateTime(2026, 11, 24, 10),
      overrides: <Override>[
        forecastUseCaseProvider.overrideWithValue(
          ForecastUseCase(repository: fake, isAvailable: true),
        ),
      ],
    );
    await tester.tap(find.bySemanticsLabel('Análisis'));
    await tester.pumpAndSettle();
    // Análisis muestra la proyección a 30 días; tocarla abre la completa.
    expect(find.textContaining('quedarían en'), findsOneWidget);
    await tester.tap(find.text('Próximos 30 días'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Punto más bajo'), findsOneWidget);
    expect(find.text('No toca lo reservado.'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Arriendo'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(ListView).last,
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('Arriendo'), findsOneWidget);
    // Los horizontes están arriba: se vuelve a subir.
    await tester.scrollUntilVisible(
      find.text('12 meses'),
      -200,
      scrollable: find
          .descendant(
            of: find.byType(ListView).last,
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.ensureVisible(find.text('12 meses'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('12 meses'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Capacidad de ahorro'), findsOneWidget);
    await tester.tap(find.byTooltip('Atrás'));
    await tester.pumpAndSettle();

    // El simulador va después de la proyección en Análisis.
    await scrollTo(tester, '¿Nos alcanza?');
    await tester.tap(find.text('¿Nos alcanza?'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, '¿Qué quieren comprar?'),
      'Televisor',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Valor'),
      '1400000',
    );
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).last, const Offset(0, -500));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simular'));
    await tester.pumpAndSettle();
    expect(fake.last?.name, 'Televisor');
    await tester.drag(find.byType(ListView).last, const Offset(0, -800));
    await tester.pumpAndSettle();
    expect(find.text('Comprar en la fecha elegida'), findsOneWidget);
    expect(find.textContaining('Desde el 15 dic 2026'), findsOneWidget);
    expect(find.textContaining('Restaurantes'), findsOneWidget);
  });
}
