import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:nexo/features/sources/application/use_cases/statement_import_use_case.dart';
import 'package:nexo/features/sources/domain/entities/statement_preview.dart';
import 'package:nexo/features/sources/domain/failures/statement_failures.dart';
import 'package:nexo/features/sources/domain/repositories/statement_repository.dart';
import 'package:nexo/features/sources/infrastructure/di/statement_providers.dart';
import 'package:nexo/features/sources/infrastructure/mappers/statement_mapper.dart';
import 'package:nexo/features/sources/infrastructure/repositories/in_memory_statement_repository.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/domain/result.dart';

import '../../helpers/app_harness.dart';

Money _pesos(int units) => Money.units(units: units, currency: Currency.cop);

/// Vista previa anonimizada con la forma de un extracto real de Nu.
StatementPreview _preview({bool balanced = true}) => StatementPreview(
  bank: 'nu',
  periodStart: DateTime(2026, 10),
  periodEnd: DateTime(2026, 10, 31),
  balanced: balanced,
  opening: _pesos(1000),
  closing: _pesos(50206),
  movements: <StatementMovement>[
    StatementMovement(
      key: 'k1',
      date: DateTime(2026, 10, 20),
      description: 'Recibiste de Persona Uno Ejemplo',
      amount: _pesos(250000),
      incoming: true,
      kind: StatementMovementKind.transferIn,
    ),
    StatementMovement(
      key: 'k2',
      date: DateTime(2026, 10, 20),
      description: 'Enviaste a Persona Dos Ejemplo',
      amount: _pesos(200000),
      incoming: false,
      kind: StatementMovementKind.transferOut,
    ),
  ],
  unknown: const <String>[],
);

class _FakePicker implements StatementFilePicker {
  @override
  Future<Uint8List?> pickPdf() async => Uint8List.fromList(<int>[1, 2, 3]);
}

void main() {
  test('lee la vista previa que devuelve el servidor', () {
    final StatementPreview preview = statementPreviewFromJson(<String, dynamic>{
      'bank': 'nu',
      'period_start': '2026-10-01',
      'period_end': '2026-10-31',
      'balanced': true,
      'summary': <String, dynamic>{
        'opening_cents': 100000,
        'closing_cents': 5020620,
      },
      'movements': <Object>[
        <String, dynamic>{
          'key': 'tax|2026-10-31',
          'date': '2026-10-31',
          'description': 'Impuesto del 4x1000',
          'amount_cents': 80000,
          'direction': 'out',
          'kind': 'tax',
        },
      ],
      'unknown': <String>['Fila rara'],
    });
    expect(preview.periodEnd, DateTime(2026, 10, 31));
    expect(
      preview.closing,
      const Money(minor: 5020620, currency: Currency.cop),
    );
    expect(preview.movements.single.kind, StatementMovementKind.tax);
    expect(preview.movements.single.signedAmount.isNegative, isTrue);
    expect(preview.unknown, <String>['Fila rara']);
    expect(
      statementMovementsToJson(preview.movements).single,
      <String, Object?>{
        'key': 'tax|2026-10-31',
        'date': '2026-10-31',
        'description': 'Impuesto del 4x1000',
        'amount_cents': 80000,
        'direction': 'out',
      },
    );
    expect(
      statementFailureFromCode('unsupported_statement'),
      const UnsupportedStatementFailure(),
    );
  });

  group('caso de uso', () {
    final InMemoryStatementRepository repository = InMemoryStatementRepository(
      previewResult: _preview(),
    );

    test('sin servidor no lee extractos', () async {
      final StatementImportUseCase local = StatementImportUseCase(
        repository: repository,
        isAvailable: false,
      );
      expect(
        await local.preview(Uint8List(1)),
        const Err<StatementPreview>(StatementUnavailableFailure()),
      );
    });

    test('un PDF de más de 5 MB no se envía', () async {
      final StatementImportUseCase useCase = StatementImportUseCase(
        repository: repository,
        isAvailable: true,
      );
      expect(
        await useCase.preview(Uint8List(StatementImportUseCase.maxBytes + 1)),
        const Err<StatementPreview>(StatementTooLargeFailure()),
      );
    });

    test('lo que no cuadra no se importa; lo repetido no se duplica', () async {
      final StatementImportUseCase useCase = StatementImportUseCase(
        repository: repository,
        isAvailable: true,
      );
      expect(
        await useCase.import(
          accountId: 'a1',
          preview: _preview(balanced: false),
        ),
        const Err<StatementImportResult>(StatementNotBalancedFailure()),
      );
      final StatementImportResult first = (await useCase.import(
        accountId: 'a1',
        preview: _preview(),
      )).valueOrNull!;
      expect(first.created, 2);
      final StatementImportResult again = (await useCase.import(
        accountId: 'a1',
        preview: _preview(),
      )).valueOrNull!;
      expect(again.created, 0);
      expect(again.repeated, 2);
    });
  });

  testWidgets('importar el extracto desde las opciones de la cuenta', (
    WidgetTester tester,
  ) async {
    final InMemoryStatementRepository repository = InMemoryStatementRepository(
      previewResult: _preview(),
    );
    await pumpUnlockedApp(
      tester,
      overrides: <Override>[
        statementFilePickerProvider.overrideWithValue(_FakePicker()),
        statementImportUseCaseProvider.overrideWithValue(
          StatementImportUseCase(repository: repository, isAvailable: true),
        ),
      ],
    );
    await tester.tap(find.text('Añadir cuenta'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Nombre'), 'Nu');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Saldo actual'),
      '50206',
    );
    await tester.tap(find.text('Guardar cuenta'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Ajustes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Importar extracto'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Elegir PDF'));
    await tester.pumpAndSettle();
    expect(find.text('Extracto de octubre 2026'), findsOneWidget);
    expect(find.textContaining('Cuadra:'), findsOneWidget);
    expect(find.text('Recibiste de Persona Uno Ejemplo'), findsOneWidget);

    await tester.drag(find.byType(ListView).last, const Offset(0, -600));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Importar 2 movimientos'));
    await tester.pumpAndSettle();
    expect(find.text('Importados: 2. Ya estaban: 0.'), findsOneWidget);
    expect(repository.imported.values.single, <String>{'k1', 'k2'});
  });
}
