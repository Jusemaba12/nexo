import 'package:nexo/features/household/domain/entities/household.dart';
import 'package:nexo/features/household/domain/entities/household_invitation.dart';
import 'package:nexo/shared/domain/result.dart';

/// El hogar de la persona con sesión. Crear, invitar y unirse los valida el
/// servidor (pertenencia, límite de miembros, caducidad del código).
abstract interface class HouseholdRepository {
  /// El hogar actual, o nulo si todavía no tiene.
  Future<Result<Household?>> current();

  Future<Result<void>> create(String name);

  /// Nuevo código de invitación; anula los anteriores sin usar.
  Future<Result<HouseholdInvitation>> invite();

  Future<Result<void>> join(String code);

  /// Cambia el nombre del hogar actual (cualquier miembro puede).
  Future<Result<void>> rename(String name);
}
