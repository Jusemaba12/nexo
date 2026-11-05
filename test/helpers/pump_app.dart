import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_theme.dart';

/// Pinta [child] con el tema de NEXO (oscuro por defecto) y los textos en
/// español.
Future<void> pumpNexo(
  WidgetTester tester, {
  required Widget child,
  ThemeData? theme,
  Locale locale = const Locale('es'),
}) => tester.pumpWidget(
  MaterialApp(
    theme: theme ?? NexoTheme.dark(),
    locale: locale,
    localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: Center(child: child)),
  ),
);
