/// Estado del correo del banco (especificación §12.1): la clave del script
/// de quien mira, cuándo llegó el último correo al hogar y cuántos esperan
/// revisión.
class EmailSyncStatus {
  const EmailSyncStatus({
    required this.hasKey,
    required this.householdHasKey,
    required this.pending,
    this.keyCreatedAt,
    this.lastUsedAt,
    this.lastEmailAt,
  });

  static const EmailSyncStatus none = EmailSyncStatus(
    hasKey: false,
    householdHasKey: false,
    pending: 0,
  );

  /// Días sin correos a partir de los cuales Inicio avisa.
  static const int staleDays = 7;

  /// Quien mira tiene el script instalado (una clave activa).
  final bool hasKey;
  final DateTime? keyCreatedAt;

  /// Última vez que su script habló con el servidor.
  final DateTime? lastUsedAt;

  /// Alguien del hogar tiene el script.
  final bool householdHasKey;

  /// Último correo del banco que llegó al hogar.
  final DateTime? lastEmailAt;

  /// Correos que esperan revisión.
  final int pending;

  /// Hay script pero hace [staleDays] días que no llega nada: puede que el
  /// script se haya detenido.
  bool isStale({required DateTime now}) {
    final DateTime? last = lastEmailAt;
    return householdHasKey &&
        last != null &&
        now.difference(last).inDays >= staleDays;
  }
}
