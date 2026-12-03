import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/presentation/widgets/nexo_amount.dart';
import 'package:nexo/shared/presentation/widgets/nexo_bottom_navigation.dart';
import 'package:nexo/shared/presentation/widgets/nexo_button.dart';
import 'package:nexo/shared/presentation/widgets/nexo_empty_state.dart';
import 'package:nexo/shared/presentation/widgets/nexo_input.dart';
import 'package:nexo/shared/presentation/widgets/nexo_status_views.dart';

import '../../helpers/pump_app.dart';

Money _cop(int minor) => Money(minor: minor, currency: Currency.cop);

void main() {
  group('NexoAmount', () {
    testWidgets('dibuja los decimales al 65 % y se lee completo', (
      WidgetTester tester,
    ) async {
      await pumpNexo(tester, child: NexoAmount(money: _cop(123456789)));
      expect(find.bySemanticsLabel(r'$ 1.234.567,89'), findsOneWidget);
      final RichText text = tester.widget<RichText>(
        find.descendant(
          of: find.byType(NexoAmount),
          matching: find.byType(RichText),
        ),
      );
      // Text.rich envuelve el TextSpan del importe en otro con el estilo
      // por defecto.
      final TextSpan root =
          (text.text as TextSpan).children!.single as TextSpan;
      final TextSpan decimals = root.children!.last as TextSpan;
      expect(decimals.text, ',89');
      expect(
        decimals.style!.fontSize,
        NexoTypography.amount.fontSize! * NexoTypography.decimalsScale,
      );
      // La cifra va en Inter con dígitos tabulares.
      expect(root.style!.fontFamily, NexoTypography.family);
      expect(
        root.style!.fontFeatures,
        contains(const FontFeature.tabularFigures()),
      );
    });

    testWidgets(
      'los ingresos van en verde y los gastos en el color del texto',
      (WidgetTester tester) async {
        Color? colorOf(Money money) {
          final RichText text = tester.widget<RichText>(
            find.descendant(
              of: find.byType(NexoAmount),
              matching: find.byType(RichText),
            ),
          );
          return ((text.text as TextSpan).children!.single as TextSpan)
              .style!
              .color;
        }

        await pumpNexo(
          tester,
          child: NexoAmount(money: _cop(500), colorBySign: true),
        );
        expect(colorOf(_cop(500)), NexoColors.dark.success);

        await pumpNexo(
          tester,
          child: NexoAmount(money: _cop(-500), colorBySign: true),
        );
        expect(colorOf(_cop(-500)), NexoColors.dark.textPrimary);
      },
    );
  });

  testWidgets('la barra marca la pestaña activa y avisa al tocar otra', (
    WidgetTester tester,
  ) async {
    int? tapped;
    await pumpNexo(
      tester,
      child: Padding(
        padding: const EdgeInsets.all(NexoSizes.gutter),
        child: NexoBottomNavigation(
          selectedIndex: 0,
          onSelected: (int index) => tapped = index,
          items: const <NexoNavigationItem>[
            NexoNavigationItem(
              icon: Icon(Icons.home_outlined),
              label: 'Inicio',
            ),
            NexoNavigationItem(icon: Icon(Icons.flag_outlined), label: 'Metas'),
          ],
        ),
      ),
    );
    expect(
      tester.getSize(find.byType(NexoBottomNavigation)).height,
      NexoSizes.navigationHeight,
    );
    expect(find.byIcon(Icons.home_outlined), findsOneWidget);
    expect(find.byIcon(Icons.flag_outlined), findsOneWidget);
    final List<double> opacities = tester
        .widgetList<AnimatedOpacity>(find.byType(AnimatedOpacity))
        .map((AnimatedOpacity o) => o.opacity)
        .toList();
    expect(opacities, <double>[1, 0.55]);

    await tester.tap(find.bySemanticsLabel('Metas'));
    expect(tapped, 1);
  });

  testWidgets('el botón cargando no se puede pulsar', (
    WidgetTester tester,
  ) async {
    int taps = 0;
    await pumpNexo(
      tester,
      child: NexoPrimaryButton(
        label: 'Guardar',
        loading: true,
        onPressed: () => taps++,
      ),
    );
    await tester.tap(find.byType(NexoPrimaryButton));
    expect(taps, 0);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('el estado vacío muestra título, mensaje y acción', (
    WidgetTester tester,
  ) async {
    int created = 0;
    await pumpNexo(
      tester,
      child: NexoEmptyState(
        icon: Icons.flag_rounded,
        title: 'Sin metas',
        message: 'Creen la primera',
        actionLabel: 'Crear',
        onAction: () => created++,
      ),
    );
    expect(find.text('Sin metas'), findsOneWidget);
    expect(find.text('Creen la primera'), findsOneWidget);
    await tester.tap(find.text('Crear'));
    expect(created, 1);
  });

  testWidgets('la vista de error reintenta con su texto por defecto', (
    WidgetTester tester,
  ) async {
    int retries = 0;
    await pumpNexo(tester, child: NexoErrorView(onRetry: () => retries++));
    expect(find.text('Algo salió mal. Inténtenlo de nuevo.'), findsOneWidget);
    await tester.tap(find.text('Reintentar'));
    expect(retries, 1);
  });

  testWidgets('la vista de carga se anuncia', (WidgetTester tester) async {
    await pumpNexo(tester, child: const NexoLoadingView());
    expect(find.bySemanticsLabel('Cargando'), findsOneWidget);
    // El esqueleto, nunca una rueda en el centro.
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('el campo valida al escribir', (WidgetTester tester) async {
    await pumpNexo(
      tester,
      child: NexoInput(
        label: 'Correo',
        validator: (String? value) =>
            (value ?? '').contains('@') ? null : 'Correo no válido',
      ),
    );
    await tester.enterText(find.byType(TextFormField), 'abc');
    await tester.pump();
    expect(find.text('Correo no válido'), findsOneWidget);
  });
}
