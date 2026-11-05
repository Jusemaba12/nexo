import 'package:flutter_test/flutter_test.dart';
import 'package:nexo/features/auth/domain/services/pin_rules.dart';

void main() {
  test('el PIN tiene exactamente seis dígitos', () {
    expect(isWellFormedPin('482915'), isTrue);
    expect(isWellFormedPin('48291'), isFalse);
    expect(isWellFormedPin('4829153'), isFalse);
    expect(isWellFormedPin('48a915'), isFalse);
    expect(isWellFormedPin(''), isFalse);
  });

  test('repetidos y seguidos son débiles', () {
    for (final String weak in <String>[
      '000000',
      '777777',
      '123456',
      '987654',
    ]) {
      expect(isWeakPin(weak), isTrue, reason: weak);
    }
    for (final String strong in <String>['482915', '112233', '135790']) {
      expect(isWeakPin(strong), isFalse, reason: strong);
    }
  });

  test('cinco fallos sin espera y después cada vez más', () {
    expect(pinLockoutFor(1), Duration.zero);
    expect(pinLockoutFor(4), Duration.zero);
    expect(pinLockoutFor(5), const Duration(seconds: 30));
    expect(pinLockoutFor(6), const Duration(minutes: 1));
    expect(pinLockoutFor(7), const Duration(minutes: 5));
    expect(pinLockoutFor(8), const Duration(minutes: 15));
    expect(pinLockoutFor(20), const Duration(minutes: 15));
  });

  test('vuelve a pedir el PIN tras un minuto fuera', () {
    expect(shouldRelock(const Duration(seconds: 59)), isFalse);
    expect(shouldRelock(const Duration(minutes: 1)), isTrue);
  });
}
