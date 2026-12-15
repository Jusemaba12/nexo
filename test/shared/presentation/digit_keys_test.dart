import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexo/shared/presentation/widgets/digit_keys.dart';

void main() {
  testWidgets('los números y borrar del teclado físico llegan al teclado', (
    WidgetTester tester,
  ) async {
    final List<String> typed = <String>[];
    int deleted = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: DigitKeys(
          onDigit: typed.add,
          onDelete: () => deleted++,
          child: const SizedBox(),
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.digit4);
    await tester.sendKeyEvent(LogicalKeyboardKey.numpad7);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
    await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
    expect(typed, <String>['4', '7']);
    expect(deleted, 1);
  });

  testWidgets('desactivado no recibe nada', (WidgetTester tester) async {
    final List<String> typed = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: DigitKeys(
          enabled: false,
          onDigit: typed.add,
          onDelete: () {},
          child: const SizedBox(),
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.digit1);
    expect(typed, isEmpty);
  });

  testWidgets('con un campo de texto activo, los números van al campo', (
    WidgetTester tester,
  ) async {
    final List<String> typed = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Material(
          child: DigitKeys(
            onDigit: typed.add,
            onDelete: () {},
            child: const TextField(autofocus: true),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.digit5);
    expect(typed, isEmpty);
  });
}
