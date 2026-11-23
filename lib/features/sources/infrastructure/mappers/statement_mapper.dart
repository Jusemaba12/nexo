import 'package:nexo/features/sources/domain/entities/statement_preview.dart';
import 'package:nexo/features/sources/domain/failures/statement_failures.dart';
import 'package:nexo/features/transactions/infrastructure/mappers/finance_mapper.dart';
import 'package:nexo/shared/domain/failures/failure.dart';
import 'package:nexo/shared/domain/money.dart';

Money _cop(Object? cents) =>
    Money(minor: (cents as num?)?.toInt() ?? 0, currency: Currency.cop);

DateTime _day(Object? value) {
  final DateTime parsed = DateTime.parse(value! as String);
  return DateTime(parsed.year, parsed.month, parsed.day);
}

const Map<String, StatementMovementKind> _kinds =
    <String, StatementMovementKind>{
      'transfer_in': StatementMovementKind.transferIn,
      'transfer_out': StatementMovementKind.transferOut,
      'tax': StatementMovementKind.tax,
      'fee': StatementMovementKind.fee,
      'yield': StatementMovementKind.yield,
    };

/// `data` de la función `statement-import`.
StatementPreview statementPreviewFromJson(Map<String, dynamic> json) {
  final Map<String, dynamic> summary = json['summary'] as Map<String, dynamic>;
  return StatementPreview(
    bank: json['bank'] as String,
    periodStart: _day(json['period_start']),
    periodEnd: _day(json['period_end']),
    balanced: json['balanced'] as bool? ?? false,
    opening: _cop(summary['opening_cents']),
    closing: _cop(summary['closing_cents']),
    movements: <StatementMovement>[
      for (final Object? m in json['movements'] as List<Object?>)
        _movement(m! as Map<String, dynamic>),
    ],
    unknown: <String>[
      for (final Object? u in json['unknown'] as List<Object?>? ?? <Object?>[])
        u! as String,
    ],
  );
}

StatementMovement _movement(Map<String, dynamic> json) => StatementMovement(
  key: json['key'] as String,
  date: _day(json['date']),
  description: json['description'] as String? ?? '',
  amount: _cop(json['amount_cents']),
  incoming: json['direction'] == 'in',
  kind: _kinds[json['kind']] ?? StatementMovementKind.other,
);

/// Movimientos para `import_statement`.
List<Map<String, Object?>> statementMovementsToJson(
  List<StatementMovement> movements,
) => <Map<String, Object?>>[
  for (final StatementMovement m in movements)
    <String, Object?>{
      'key': m.key,
      'date': dateKey(m.date),
      'description': m.description,
      'amount_cents': m.amount.minor,
      'direction': m.incoming ? 'in' : 'out',
    },
];

StatementImportResult importResultFromJson(Map<String, dynamic> json) =>
    StatementImportResult(
      created: (json['created'] as num?)?.toInt() ?? 0,
      matched: (json['matched'] as num?)?.toInt() ?? 0,
      repeated: (json['repeated'] as num?)?.toInt() ?? 0,
    );

/// Códigos de `statement-import` y motivos de `import_statement`.
Failure? statementFailureFromCode(String? code) => switch (code) {
  'unsupported_statement' => const UnsupportedStatementFailure(),
  'unreadable' || 'invalid_body' => const UnreadableStatementFailure(),
  'too_large' => const StatementTooLargeFailure(),
  'invalid_statement' => const InvalidStatementFailure(),
  _ => null,
};
