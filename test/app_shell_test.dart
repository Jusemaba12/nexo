import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/presentation/navigation/nexo_drawer.dart';
import 'package:nexo/shared/presentation/widgets/nexo_bottom_navigation.dart';

import 'helpers/app_harness.dart';

Future<void> _pumpApp(WidgetTester tester, {Locale? locale}) =>
    pumpUnlockedApp(tester, locale: locale ?? const Locale('es'));

Color _background(WidgetTester tester) =>
    Theme.of(tester.element(find.byType(NexoBottomNavigation)))
        .extension<NexoColors>()!
        .background;

void main() {
  testWidgets('abre en Inicio, en oscuro y con las cinco pestañas', (
    WidgetTester tester,
  ) async {
    await _pumpApp(tester);
    expect(find.text('Hola'), findsOneWidget);
    expect(find.text('Su resumen financiero'), findsOneWidget);
    expect(_background(tester), NexoColors.dark.background);
    for (final String tab in <String>[
      'Inicio',
      'Actividad',
      'Inteligencia',
      'Metas',
      'Ajustes',
    ]) {
      expect(find.bySemanticsLabel(tab), findsOneWidget);
    }
  });

  testWidgets('cada pestaña muestra su pantalla', (WidgetTester tester) async {
    await _pumpApp(tester);
    final Map<String, String> expected = <String, String>{
      'Actividad': 'Todavía no hay movimientos',
      'Inteligencia': 'Simulador de compras',
      'Metas': 'Sin metas por ahora',
      'Ajustes': 'Apariencia',
      'Inicio': 'Su resumen financiero',
    };
    for (final MapEntry<String, String> tab in expected.entries) {
      await tester.tap(find.bySemanticsLabel(tab.key));
      await tester.pumpAndSettle();
      expect(find.text(tab.value), findsOneWidget, reason: tab.key);
    }
  });

  testWidgets('el menú lateral navega, marca la sección activa y no abre '
      'Ajustes por su cuenta', (WidgetTester tester) async {
    await _pumpApp(tester);
    final Finder drawer = find.byType(NexoDrawer);
    Finder item(String label) =>
        find.descendant(of: drawer, matching: find.text(label));
    bool selected(String label) =>
        tester
            .getSemantics(item(label))
            .getSemanticsData()
            .flagsCollection
            .isSelected ==
        Tristate.isTrue;

    await tester.tap(find.byTooltip('Abrir menú'));
    await tester.pumpAndSettle();
    expect(drawer, findsOneWidget);
    // Abrir el menú no cambia de pantalla.
    expect(find.text('Su resumen financiero'), findsOneWidget);
    expect(find.text('Apariencia'), findsNothing);
    for (final String label in <String>[
      'Inicio',
      'Actividad',
      'Inteligencia',
      'Metas',
      'Ajustes',
    ]) {
      expect(item(label), findsOneWidget, reason: label);
    }
    expect(selected('Inicio'), isTrue);
    expect(selected('Metas'), isFalse);

    // Elegir una sección cierra el menú y va a ella.
    await tester.tap(item('Metas'));
    await tester.pumpAndSettle();
    expect(drawer, findsNothing);
    expect(find.text('Sin metas por ahora'), findsOneWidget);

    // Desde Metas el menú marca Metas.
    await tester.tap(find.byTooltip('Abrir menú'));
    await tester.pumpAndSettle();
    expect(selected('Metas'), isTrue);
    expect(selected('Inicio'), isFalse);
    await tester.tap(item('Ajustes'));
    await tester.pumpAndSettle();
    expect(find.text('Apariencia'), findsOneWidget);

    // El encabezado lleva al perfil.
    await tester.tap(find.byTooltip('Abrir menú'));
    await tester.pumpAndSettle();
    await tester.tap(item('Su perfil'));
    await tester.pumpAndSettle();
    expect(find.text('Perfil'), findsOneWidget);
    expect(
      find.text('Están usando NEXO sin cuenta, solo en este teléfono.'),
      findsOneWidget,
    );
  });

  testWidgets('cambiar a claro desde Ajustes cambia el tema', (
    WidgetTester tester,
  ) async {
    await _pumpApp(tester);
    await tester.tap(find.bySemanticsLabel('Ajustes'));
    await tester.pumpAndSettle();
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
    await tester.tap(find.bySemanticsLabel('Ajustes'));
    await tester.pumpAndSettle();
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

  testWidgets('en inglés también se ve completa', (WidgetTester tester) async {
    await _pumpApp(tester, locale: const Locale('en'));
    expect(find.text('Hi'), findsOneWidget);
    expect(find.bySemanticsLabel('Settings'), findsOneWidget);
  });
}
