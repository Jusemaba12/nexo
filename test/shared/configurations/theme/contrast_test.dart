import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexo/features/intelligence/presentation/widgets/analysis_month_card.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_theme.dart';
import 'package:nexo/shared/presentation/widgets/nexo_notices.dart';

/// Contraste WCAG 2.1 entre dos colores opacos.
double _contrast(Color a, Color b) {
  final double la = a.computeLuminance();
  final double lb = b.computeLuminance();
  final double lighter = la > lb ? la : lb;
  final double darker = la > lb ? lb : la;
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  const double textMinimum = 4.5;

  for (final (String name, NexoColors c, Brightness brightness)
      in <(String, NexoColors, Brightness)>[
        ('oscuro', NexoColors.dark, Brightness.dark),
        ('claro', NexoColors.light, Brightness.light),
      ]) {
    test('tema $name: texto y acentos llegan a WCAG AA en las superficies', () {
      final Map<String, Color> foregrounds = <String, Color>{
        'textPrimary': c.textPrimary,
        'textSecondary': c.textSecondary,
        'primary': c.primary,
        'secondary': c.secondary,
        'success': c.success,
        'warning': c.warning,
        'error': c.error,
      };
      final Map<String, Color> surfaces = <String, Color>{
        'background': c.background,
        'surface': c.surface,
        'surfaceElevated': c.surfaceElevated,
      };
      final List<String> failing = <String>[
        for (final MapEntry<String, Color> fg in foregrounds.entries)
          for (final MapEntry<String, Color> bg in surfaces.entries)
            if (_contrast(fg.value, bg.value) < textMinimum)
              '${fg.key} sobre ${bg.key}: '
                  '${_contrast(fg.value, bg.value).toStringAsFixed(2)}',
      ];
      expect(failing, isEmpty);
    });

    test('tema $name: texto sobre el color principal y el avatar', () {
      expect(_contrast(c.onPrimary, c.primary), greaterThan(textMinimum));
      expect(
        _contrast(c.onAvatar, c.avatarBackground),
        greaterThan(textMinimum),
      );
    });

    test('tema $name: las barras de «En qué se fue» llegan a 3:1', () {
      for (int i = 0; i < 3; i++) {
        final Color bar = Color.alphaBlend(
          c.secondary.withValues(alpha: AnalysisMonthCard.barOpacity(i)),
          c.surface,
        );
        expect(
          _contrast(bar, c.surface),
          greaterThanOrEqualTo(3),
          reason: '$i',
        );
      }
    });

    test('tema $name: el coral de la pareja lleva texto oscuro legible', () {
      expect(_contrast(c.onAvatar, c.partner), greaterThan(textMinimum));
    });

    test('tema $name: el texto se lee sobre el segmento elegido', () {
      expect(
        _contrast(c.textPrimary, c.controlSelected),
        greaterThan(textMinimum),
      );
      expect(c.controlSelected, isNot(c.surfaceElevated));
    });

    test('tema $name: el error en línea se lee sobre su franja roja', () {
      for (final Color surface in <Color>[c.background, c.surface]) {
        final Color band = Color.alphaBlend(
          c.error.withValues(alpha: NexoInlineError.tintFor(brightness)),
          surface,
        );
        expect(_contrast(c.error, band), greaterThan(textMinimum));
        // El aviso ámbar (correos por revisar) usa la misma franja.
        final Color amber = Color.alphaBlend(
          c.warning.withValues(alpha: NexoInlineError.tintFor(brightness)),
          surface,
        );
        expect(_contrast(c.warning, amber), greaterThan(textMinimum));
        expect(_contrast(c.textSecondary, band), greaterThan(textMinimum));
      }
    });

    test('tema $name: el separador se distingue de la tarjeta', () {
      expect(c.divider, isNot(c.surface));
      expect(_contrast(c.divider, c.surface), greaterThan(1.1));
    });
  }

  test('la acción del aviso flotante se lee sobre su fondo invertido', () {
    for (final ThemeData theme in <ThemeData>[
      NexoTheme.dark(),
      NexoTheme.light(),
    ]) {
      expect(
        _contrast(
          theme.snackBarTheme.actionTextColor!,
          theme.snackBarTheme.backgroundColor!,
        ),
        greaterThan(textMinimum),
      );
    }
  });

  test('cada tema lleva sus colores y el oscuro es oscuro', () {
    expect(NexoTheme.dark().extension<NexoColors>(), NexoColors.dark);
    expect(NexoTheme.light().extension<NexoColors>(), NexoColors.light);
    expect(NexoTheme.dark().brightness, Brightness.dark);
    expect(NexoTheme.dark().colorScheme.primary, NexoColors.dark.primary);
    expect(NexoTheme.dark().scaffoldBackgroundColor, const Color(0xFF0B0B0D));
  });
}
