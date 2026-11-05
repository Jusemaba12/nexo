import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:nexo/app.dart';
import 'package:nexo/features/auth/infrastructure/di/auth_providers.dart';
import 'package:nexo/features/auth/infrastructure/repositories/in_memory_lock_repository.dart';
import 'package:nexo/features/auth/infrastructure/services/in_memory_biometric_authenticator.dart';
import 'package:nexo/features/settings/infrastructure/di/settings_providers.dart';
import 'package:nexo/features/settings/infrastructure/repositories/in_memory_appearance_repository.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/presentation/widgets/nexo_bottom_navigation.dart';

Future<void> _pumpApp(WidgetTester tester, {Locale? locale}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: <Override>[
        appearanceRepositoryProvider.overrideWithValue(
          InMemoryAppearanceRepository(),
        ),
        lockRepositoryProvider.overrideWithValue(InMemoryLockRepository()),
        biometricAuthenticatorProvider.overrideWithValue(
          InMemoryBiometricAuthenticator(),
        ),
      ],
      child: NexoApp(locale: locale ?? const Locale('es')),
    ),
  );
  await tester.pumpAndSettle();
}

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
      'Inteligencia': 'NEXO necesita datos para ayudar',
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

  testWidgets('el menú de Inicio lleva a Ajustes', (WidgetTester tester) async {
    await _pumpApp(tester);
    await tester.tap(find.byTooltip('Abrir ajustes'));
    await tester.pumpAndSettle();
    expect(find.text('Apariencia'), findsOneWidget);
  });

  testWidgets('cambiar a claro desde Ajustes cambia el tema', (
    WidgetTester tester,
  ) async {
    await _pumpApp(tester);
    await tester.tap(find.bySemanticsLabel('Ajustes'));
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
