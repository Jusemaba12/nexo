import 'package:nexo/shared/presentation/navigation/routes.dart';

/// A dónde llevar a quien abre la app, en orden: entrar con el correo,
/// aceptar el aviso de privacidad, crear el PIN de este teléfono, tener
/// hogar e Inicio. Nulo: se queda donde está. [privacyAccepted], [hasPin] y
/// [hasHousehold] son nulos mientras se leen o si no se pudieron leer (sin
/// conexión no se bloquea a nadie).
String? entryRedirect({
  required String location,
  required bool signedIn,
  required bool? privacyAccepted,
  required bool? hasPin,
  required bool? hasHousehold,
}) {
  final String signIn = const SignInRoute().location;
  final String welcome = const WelcomeRoute().location;
  final String pin = const PinSetupRoute().location;
  final String setup = const HouseholdSetupRoute().location;
  String? goTo(String target) => location == target ? null : target;

  if (!signedIn) return goTo(signIn);
  if (privacyAccepted == null) return null;
  if (!privacyAccepted) return goTo(welcome);
  if (hasPin == null) return null;
  if (!hasPin) return goTo(pin);
  if (hasHousehold == null) return null;
  if (!hasHousehold) return goTo(setup);
  return <String>[signIn, welcome, pin, setup].contains(location)
      ? const HomeRoute().location
      : null;
}
