import 'package:flutter_test/flutter_test.dart';
import 'package:nexo/shared/presentation/navigation/entry_redirect.dart';

String? _redirect(
  String location, {
  bool signedIn = true,
  bool? privacy = true,
  bool? pin = true,
  bool? household = true,
}) => entryRedirect(
  location: location,
  signedIn: signedIn,
  privacyAccepted: privacy,
  hasPin: pin,
  hasHousehold: household,
);

void main() {
  test('sin sesión, a entrar', () {
    expect(_redirect('/home', signedIn: false), '/sign-in');
    expect(_redirect('/sign-in', signedIn: false), isNull);
  });

  test('sin aceptar el aviso, al aviso', () {
    expect(_redirect('/home', privacy: false), '/welcome');
    expect(_redirect('/sign-in', privacy: false), '/welcome');
    expect(_redirect('/welcome', privacy: false), isNull);
  });

  test('sin PIN en este teléfono, a crearlo antes del hogar', () {
    expect(_redirect('/home', pin: false), '/pin');
    expect(_redirect('/welcome', pin: false, household: false), '/pin');
    expect(_redirect('/pin', pin: false), isNull);
  });

  test('sin hogar, a crearlo o unirse', () {
    expect(_redirect('/home', household: false), '/household');
    expect(_redirect('/welcome', household: false), '/household');
  });

  test('con todo listo, de las pantallas de entrada a Inicio', () {
    for (final String entry in <String>[
      '/sign-in',
      '/welcome',
      '/pin',
      '/household',
    ]) {
      expect(_redirect(entry), '/home');
    }
    expect(_redirect('/settings'), isNull);
  });

  test('mientras se lee el perfil o el hogar no se mueve a nadie', () {
    expect(_redirect('/home', privacy: null), isNull);
    expect(_redirect('/sign-in', privacy: null), isNull);
    expect(_redirect('/home', pin: null), isNull);
    expect(_redirect('/home', household: null), isNull);
  });
}
