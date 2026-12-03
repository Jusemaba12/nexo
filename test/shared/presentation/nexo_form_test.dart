import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexo/shared/presentation/widgets/nexo_form.dart';
import 'package:nexo/shared/presentation/widgets/nexo_grouped_list.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('la cifra muestra su error debajo y lo plegado se valida', (
    WidgetTester tester,
  ) async {
    final GlobalKey<FormState> form = GlobalKey<FormState>();
    final TextEditingController amount = TextEditingController();
    final TextEditingController notes = TextEditingController(text: 'x');
    addTearDown(amount.dispose);
    addTearDown(notes.dispose);
    bool expanded = false;
    await pumpNexo(
      tester,
      child: StatefulBuilder(
        builder: (BuildContext context, StateSetter setState) => Form(
          key: form,
          child: ListView(
            children: <Widget>[
              NexoAmountField(
                label: 'Valor',
                helper: 'Ayuda',
                controller: amount,
                validator: (String? v) =>
                    (v ?? '').isEmpty ? 'Escriban el valor' : null,
              ),
              NexoMoreDetails(
                label: 'Más detalles',
                expanded: expanded,
                onToggle: () => setState(() => expanded = !expanded),
                children: <Widget>[
                  NexoGroupedList(
                    children: <Widget>[
                      NexoFormTextField(
                        label: 'Notas',
                        controller: notes,
                        validator: (String? v) =>
                            v == 'x' ? 'Notas inválidas' : null,
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    expect(find.text('Ayuda'), findsOneWidget);
    expect(find.text('Notas'), findsNothing);

    // Plegado, el campo sigue montado: el formulario lo valida.
    expect(form.currentState!.validate(), isFalse);
    await tester.pumpAndSettle();
    expect(find.text('Escriban el valor'), findsOneWidget);
    expect(find.text('Ayuda'), findsNothing);

    await tester.tap(find.text('Más detalles'));
    await tester.pumpAndSettle();
    expect(find.text('Notas'), findsOneWidget);
    expect(find.text('Notas inválidas'), findsOneWidget);
  });
}
