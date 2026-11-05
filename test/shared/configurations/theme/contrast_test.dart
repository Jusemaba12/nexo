import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_theme.dart';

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

  for (final (String name, NexoColors c) in <(String, NexoColors)>[
    ('oscuro', NexoColors.dark),
    ('claro', NexoColors.light),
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
  }

  test('cada tema lleva sus colores y el oscuro es oscuro', () {
    expect(NexoTheme.dark().extension<NexoColors>(), NexoColors.dark);
    expect(NexoTheme.light().extension<NexoColors>(), NexoColors.light);
    expect(NexoTheme.dark().brightness, Brightness.dark);
    expect(NexoTheme.dark().colorScheme.primary, NexoColors.dark.primary);
    expect(NexoTheme.dark().scaffoldBackgroundColor, const Color(0xFF202020));
  });
}
