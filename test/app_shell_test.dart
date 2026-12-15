import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/presentation/widgets/nexo_bottom_navigation.dart';
import 'package:nexo/shared/presentation/widgets/wide_frame.dart';

import 'helpers/app_harness.dart';

Future<void> _pumpApp(WidgetTester tester, {Locale? locale}) =>
    pumpUnlockedApp(tester, locale: locale ?? const Locale('es'));

Color _background(WidgetTester tester) =>
    Theme.of(tester.element(find.byType(NexoBottomNavigation)))
        .extension<NexoColors>()!
        .background;

void main() {
  testWidgets('abre en Inicio, en oscuro, con cuatro pestañas y el «+»', (
    WidgetTester tester,
  ) async {
    await _pumpApp(tester);
    expect(find.text('Hola'), findsOneWidget);
    expect(find.text('Su resumen financiero'), findsOneWidget);
    expect(_background(tester), NexoColors.dark.background);
    final Finder bar = find.byType(NexoBottomNavigation);
    for (final String tab in <String>[
      'Inicio',
      'Movimientos',
      'Plan',
      'Análisis',
    ]) {
      expect(find.bySemanticsLabel(tab), findsOneWidget, reason: tab);
      // El nombre se ve bajo el icono.
      expect(
        find.descendant(of: bar, matching: find.text(tab)),
        findsOneWidget,
      );
    }
    expect(find.bySemanticsLabel('Registrar un movimiento'), findsOneWidget);
    // Ajustes se abre desde el menú, no desde la barra.
    expect(find.bySemanticsLabel('Ajustes'), findsNothing);
  });

  testWidgets('en pantallas anchas: menú lateral y contenido centrado', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await _pumpApp(tester);
    expect(find.byType(NexoBottomNavigation), findsNothing);
    final Finder side = find.byType(NexoSideNavigation);
    expect(side, findsOneWidget);
    expect(find.descendant(of: side, matching: find.text('Plan')), findsOne);
    // La app ocupa como mucho el marco, centrada en la ventana.
    final Rect frame = tester.getRect(side);
    expect(frame.left, (1440 - WideFrame.maxWidth) / 2);
    await tester.tap(find.descendant(of: side, matching: find.text('Plan')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('el «+» abre el registro rápido y guarda un gasto', (
    WidgetTester tester,
  ) async {
    await _pumpApp(tester);
    await tester.tap(find.text('Añadir cuenta'));
    await tester.pumpAndSettle();
    await enterField(tester, label: 'Nombre', text: 'Hogar');
    await enterField(tester, label: 'Saldo actual', text: '500000');
    await tapVisible(tester, find.text('Guardar cuenta', skipOffstage: false));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Registrar un movimiento'));
    await tester.pumpAndSettle();
    final Finder sheet = find.byType(BottomSheet);
    Finder inSheet(String text) =>
        find.descendant(of: sheet, matching: find.text(text));
    // Sin valor no se puede guardar.
    expect(
      tester
          .widget<FilledButton>(
            find.descendant(of: sheet, matching: find.byType(FilledButton)),
          )
          .onPressed,
      isNull,
    );
    for (final String key in <String>['4', '5', '000']) {
      await tester.tap(inSheet(key));
      await tester.pump();
    }
    expect(inSheet(r'$ 45.000'), findsOneWidget);
    // La categoría se elige en su selector.
    await tapVisible(tester, inSheet('Categoría'));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Restaurantes y domicilios').last);
    await tester.pumpAndSettle();
    expect(inSheet('Restaurantes y domicilios'), findsOneWidget);
    await tester.ensureVisible(inSheet('Guardar gasto'));
    await tester.pumpAndSettle();
    await tester.tap(inSheet('Guardar gasto'));
    await tester.pumpAndSettle();
    expect(sheet, findsNothing);
    expect(find.text('Gasto registrado'), findsOneWidget);
    // Aparece en los últimos movimientos de Inicio.
    expect(
      find.text(r'−$ 45.000', findRichText: true, skipOffstage: false),
      findsOneWidget,
    );
  });

  testWidgets('cada pestaña muestra su pantalla', (WidgetTester tester) async {
    await _pumpApp(tester);
    final Map<String, String> expected = <String, String>{
      'Movimientos': 'Todavía no hay movimientos',
      'Análisis': '¿Nos alcanza?',
      'Plan':
          'Todavía no tienen presupuestos. Empiecen por las categorías '
          'donde más gastan.',
      'Inicio': 'Su resumen financiero',
    };
    for (final MapEntry<String, String> tab in expected.entries) {
      await tester.tap(find.bySemanticsLabel(tab.key));
      await tester.pumpAndSettle();
      expect(find.text(tab.value), findsOneWidget, reason: tab.key);
    }
    await openSettings(tester);
    await tester.pumpAndSettle();
    await scrollTo(tester, 'Apariencia');
    expect(find.text('Apariencia'), findsOneWidget);
  });

  testWidgets('la foto de Inicio abre Ajustes con el perfil arriba y la '
      'flecha vuelve a Inicio', (WidgetTester tester) async {
    await _pumpApp(tester);
    await openSettings(tester);
    await tester.pumpAndSettle();
    expect(find.text('Ajustes'), findsOneWidget);
    // Ajustes no está en la barra: ninguna pestaña queda marcada.
    expect(
      tester
          .getSemantics(find.bySemanticsLabel('Inicio'))
          .getSemanticsData()
          .flagsCollection
          .isSelected,
      isNot(Tristate.isTrue),
    );

    // El perfil está arriba de Ajustes.
    await tester.tap(find.bySemanticsLabel('Ver su perfil'));
    await tester.pumpAndSettle();
    expect(find.text('Perfil'), findsOneWidget);
    expect(
      find.text('Están usando NEXO sin cuenta, solo en este teléfono.'),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('Atrás'));
    await tester.pumpAndSettle();

    // La flecha de Ajustes vuelve a Inicio.
    await tester.tap(find.byTooltip('Atrás'));
    await tester.pumpAndSettle();
    expect(find.text('Su resumen financiero'), findsOneWidget);
  });

  testWidgets('cambiar a claro desde Ajustes cambia el tema', (
    WidgetTester tester,
  ) async {
    await _pumpApp(tester);
    await openSettings(tester);
    await tester.pumpAndSettle();
    await scrollTo(tester, 'Apariencia');
    await tester.ensureVisible(find.text('Apariencia'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apariencia'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Claro'));
    await tester.pumpAndSettle();
    expect(_background(tester), NexoColors.light.background);
  });

  testWidgets('la hoja de apariencia se abre por encima de la barra', (
    WidgetTester tester,
  ) async {
    await _pumpApp(tester);
    await openSettings(tester);
    await tester.pumpAndSettle();
    await scrollTo(tester, 'Apariencia');
    await tester.ensureVisible(find.text('Apariencia'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apariencia'));
    await tester.pumpAndSettle();
    // La barra vive fuera del navegador de cada pestaña: la hoja debe ir en
    // el principal para no quedar debajo de ella.
    expect(
      Navigator.of(tester.element(find.byType(BottomSheet))),
      Navigator.of(
        tester.element(find.byType(NexoBottomNavigation)),
        rootNavigator: true,
      ),
    );
  });

  testWidgets('Plan cambia de sección con las píldoras', (
    WidgetTester tester,
  ) async {
    await _pumpApp(tester);
    await tester.tap(find.bySemanticsLabel('Plan'));
    await tester.pumpAndSettle();
    final Map<String, String> sections = <String, String>{
      'Pagos': 'Añadir pago fijo',
      'Metas': 'Sin metas por ahora',
      'Préstamos': 'Registrar préstamo',
      'Presupuestos': 'Añadir presupuesto',
    };
    for (final MapEntry<String, String> s in sections.entries) {
      await tester.tap(find.text(s.key));
      await tester.pumpAndSettle();
      expect(find.text(s.value), findsWidgets, reason: s.key);
    }
    // La sección elegida se conserva al volver a la pestaña.
    await tester.tap(find.text('Metas'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Inicio'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Plan'));
    await tester.pumpAndSettle();
    expect(find.text('Sin metas por ahora'), findsOneWidget);
  });

  testWidgets('en inglés también se ve completa', (WidgetTester tester) async {
    await _pumpApp(tester, locale: const Locale('en'));
    expect(find.text('Hi'), findsOneWidget);
    expect(find.bySemanticsLabel('Insights'), findsOneWidget);
  });
}
