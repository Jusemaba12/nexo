import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexo/shared/presentation/widgets/dismiss_keyboard.dart';

void main() {
  late FocusNode first;
  late FocusNode second;
  late int presses;

  Future<void> pump(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      builder: (BuildContext context, Widget? child) =>
          DismissKeyboard(child: child!),
      home: Scaffold(
        body: Column(
          children: <Widget>[
            TextField(focusNode: first),
            TextField(focusNode: second),
            FilledButton(onPressed: () => presses++, child: const Text('Ok')),
            const Expanded(child: Center(child: Text('Zona libre'))),
          ],
        ),
      ),
    ),
  );

  setUp(() {
    first = FocusNode();
    second = FocusNode();
    presses = 0;
  });

  tearDown(() {
    first.dispose();
    second.dispose();
  });

  testWidgets('tocar fuera del campo oculta el teclado', (
    WidgetTester tester,
  ) async {
    await pump(tester);
    await tester.tap(find.byType(TextField).first);
    await tester.pump();
    expect(first.hasFocus, isTrue);
    expect(tester.testTextInput.isVisible, isTrue);

    await tester.tap(find.text('Zona libre'));
    await tester.pump();
    expect(first.hasFocus, isFalse);
    expect(tester.testTextInput.isVisible, isFalse);
  });

  testWidgets('los botones y los otros campos siguen funcionando', (
    WidgetTester tester,
  ) async {
    await pump(tester);
    await tester.tap(find.byType(TextField).first);
    await tester.pump();

    await tester.tap(find.byType(TextField).last);
    await tester.pump();
    expect(second.hasFocus, isTrue);

    await tester.tap(find.text('Ok'));
    await tester.pump();
    expect(presses, 1);
  });
}
