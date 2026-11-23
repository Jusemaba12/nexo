import 'package:nexo/shared/domain/money.dart';

enum GoalKind {
  emergency('emergency'),
  travel('travel'),
  housing('housing'),
  vehicle('vehicle'),
  purchase('purchase'),
  custom('custom');

  const GoalKind(this.key);

  /// Clave de la base de datos.
  final String key;

  static GoalKind fromKey(String? key) => values.firstWhere(
    (GoalKind k) => k.key == key,
    orElse: () => GoalKind.custom,
  );
}

/// Aporte (positivo) o retiro (negativo) de una meta.
class GoalContribution {
  const GoalContribution({
    required this.amount,
    required this.note,
    required this.date,
  });

  final Money amount;
  final String note;
  final DateTime date;
}

/// Meta del hogar: lo ahorrado son los aportes que registran (dinero
/// apartado de forma virtual; no se mueve nada en las cuentas).
class Goal {
  const Goal({
    required this.id,
    required this.name,
    required this.kind,
    required this.target,
    required this.saved,
    this.targetDate,
    this.achievedAt,
    this.monthsLeft,
    this.monthlyNeeded,
    this.contributions = const <GoalContribution>[],
  });

  final String id;
  final String name;
  final GoalKind kind;
  final Money target;
  final Money saved;
  final DateTime? targetDate;
  final DateTime? achievedAt;

  /// Meses hasta la fecha (al menos 1), si tiene fecha.
  final int? monthsLeft;

  /// Lo que hay que aportar al mes para llegar a tiempo, si tiene fecha y
  /// falta.
  final Money? monthlyNeeded;

  /// Los últimos, del más reciente al más antiguo.
  final List<GoalContribution> contributions;

  bool get isAchieved => achievedAt != null;

  Money get remaining => saved.minor >= target.minor
      ? const Money.zero(currency: Currency.cop)
      : target - saved;

  double get progress => target.isPositive
      ? (saved.minor / target.minor).clamp(0, 1).toDouble()
      : 0;
}

/// Lo que se escribe al crear o editar una meta.
class GoalDraft {
  const GoalDraft({
    required this.name,
    required this.kind,
    required this.target,
    this.id,
    this.targetDate,
  });

  /// Nulo al crear.
  final String? id;
  final String name;
  final GoalKind kind;
  final Money target;
  final DateTime? targetDate;
}
