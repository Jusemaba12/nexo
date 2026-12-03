import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_theme.dart';
import 'package:nexo/shared/presentation/widgets/nexo_button.dart';
import 'package:nexo/shared/presentation/widgets/nexo_grouped_list.dart';
import 'package:nexo/shared/presentation/widgets/nexo_notices.dart';
import 'package:nexo/shared/presentation/widgets/nexo_pill.dart';
import 'package:nexo/shared/presentation/widgets/nexo_section_label.dart';
import 'package:nexo/shared/presentation/widgets/nexo_segmented.dart';
import 'package:nexo/shared/presentation/widgets/nexo_skeleton.dart';

import '../../helpers/pump_app.dart';

Color? _textColor(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).style?.color;

void main() {
  group('NexoGroupedList', () {
    testWidgets('una sola tarjeta con separadores solo entre filas', (
      WidgetTester tester,
    ) async {
      await pumpNexo(
        tester,
        child: const NexoGroupedList(
          children: <Widget>[
            NexoListRow(title: 'Cuentas', value: '2'),
            NexoListRow(title: 'Correo del banco'),
            NexoListRow(title: 'Importar extracto'),
          ],
        ),
      );
      expect(find.byType(Divider), findsNWidgets(2));
      final Divider divider = tester.widget<Divider>(
        find.byType(Divider).first,
      );
      expect(divider.color, NexoColors.dark.divider);
      expect(divider.indent, NexoSizes.cardPadding);
    });

    testWidgets('el separador empieza después del icono en caja', (
      WidgetTester tester,
    ) async {
      await pumpNexo(
        tester,
        child: const NexoGroupedList(
          children: <Widget>[
            NexoListRow(title: 'Éxito', icon: LucideIcons.shoppingCart),
            NexoListRow(title: 'Rappi', icon: LucideIcons.coffee),
          ],
        ),
      );
      final Divider divider = tester.widget<Divider>(find.byType(Divider));
      expect(
        divider.indent,
        NexoSizes.cardPadding + NexoIconBox.size + NexoSizes.gap,
      );
      expect(find.byType(NexoIconBox), findsNWidgets(2));
    });
  });

  group('NexoListRow', () {
    testWidgets('muestra ayuda y valor, y la flecha solo si se puede tocar', (
      WidgetTester tester,
    ) async {
      int taps = 0;
      await pumpNexo(
        tester,
        child: NexoGroupedList(
          children: <Widget>[
            NexoListRow(
              title: 'Nuestro hogar',
              subtitle: 'Creado en noviembre',
              value: '2 miembros',
              onTap: () => taps++,
            ),
            const NexoListRow(title: 'Versión', value: '1.0'),
          ],
        ),
      );
      expect(find.text('Creado en noviembre'), findsOneWidget);
      expect(find.text('2 miembros'), findsOneWidget);
      expect(find.byIcon(LucideIcons.chevronRight), findsOneWidget);
      await tester.tap(find.text('Nuestro hogar'));
      expect(taps, 1);
      expect(
        _textColor(tester, 'Creado en noviembre'),
        NexoColors.dark.textSecondary,
      );
    });

    testWidgets('la fila destructiva va en rojo', (WidgetTester tester) async {
      await pumpNexo(
        tester,
        child: NexoGroupedList(
          children: <Widget>[
            NexoListRow(
              title: 'Cerrar sesión',
              destructive: true,
              showChevron: false,
              onTap: () {},
            ),
          ],
        ),
      );
      expect(_textColor(tester, 'Cerrar sesión'), NexoColors.dark.error);
      expect(find.byIcon(LucideIcons.chevronRight), findsNothing);
    });
  });

  group('NexoSegmented', () {
    testWidgets('marca la opción elegida y avisa al cambiar', (
      WidgetTester tester,
    ) async {
      String? changed;
      await pumpNexo(
        tester,
        child: SizedBox(
          width: 300,
          child: NexoSegmented<String>(
            segments: const <NexoSegment<String>>[
              NexoSegment<String>(value: 'month', label: 'Mes'),
              NexoSegment<String>(value: 'year', label: 'Año'),
            ],
            selected: 'month',
            onChanged: (String value) => changed = value,
          ),
        ),
      );
      expect(_textColor(tester, 'Mes'), NexoColors.dark.textPrimary);
      expect(_textColor(tester, 'Año'), NexoColors.dark.textSecondary);
      expect(
        tester.getSemantics(find.text('Mes')),
        matchesSemantics(
          isSelected: true,
          hasSelectedState: true,
          isButton: true,
          isInMutuallyExclusiveGroup: true,
          label: 'Mes',
        ),
      );
      // Tocar la elegida no hace nada.
      await tester.tap(find.text('Mes'));
      expect(changed, isNull);
      await tester.tap(find.text('Año'));
      expect(changed, 'year');
    });
  });

  group('NexoPill', () {
    testWidgets('la elegida va en lavanda y se toca en 44 de alto', (
      WidgetTester tester,
    ) async {
      int taps = 0;
      await pumpNexo(
        tester,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            NexoPill(label: 'Todos', selected: true, onTap: () {}),
            NexoPill(
              label: 'Categoría',
              selected: false,
              trailingIcon: LucideIcons.chevronDown,
              onTap: () => taps++,
            ),
          ],
        ),
      );
      expect(_textColor(tester, 'Todos'), NexoColors.dark.onAvatar);
      expect(_textColor(tester, 'Categoría'), NexoColors.dark.textPrimary);
      expect(find.byIcon(LucideIcons.chevronDown), findsOneWidget);
      expect(tester.getSize(find.byType(NexoPill).last).height, 44);
      // Tocar justo encima de la parte visible también cuenta.
      final Rect pill = tester.getRect(find.byType(NexoPill).last);
      await tester.tapAt(Offset(pill.center.dx, pill.top + 2));
      expect(taps, 1);
    });
  });

  group('botones', () {
    testWidgets('el enlace va en el acento', (WidgetTester tester) async {
      await pumpNexo(
        tester,
        child: NexoLinkButton(
          label: 'Ver todos',
          icon: LucideIcons.chevronDown,
          onPressed: () {},
        ),
      );
      final TextButton button = tester.widget<TextButton>(
        find.byType(TextButton),
      );
      final Color? color = NexoTheme.dark()
          .textButtonTheme
          .style
          ?.foregroundColor
          ?.resolve(<WidgetState>{});
      expect(button.style, isNull);
      expect(color, NexoColors.dark.secondary);
      expect(find.byIcon(LucideIcons.chevronDown), findsOneWidget);
    });

    testWidgets('el destructivo va en rojo y gris si está desactivado', (
      WidgetTester tester,
    ) async {
      await pumpNexo(
        tester,
        child: const NexoDestructiveButton(label: 'Eliminar', onPressed: null),
      );
      final ButtonStyle style = tester
          .widget<TextButton>(find.byType(TextButton))
          .style!;
      expect(
        style.foregroundColor?.resolve(<WidgetState>{}),
        NexoColors.dark.error,
      );
      expect(
        style.foregroundColor?.resolve(<WidgetState>{WidgetState.disabled}),
        NexoColors.dark.textSecondary,
      );
    });
  });

  group('NexoSectionLabel', () {
    testWidgets('en mayúsculas, como encabezado, con el total a la derecha', (
      WidgetTester tester,
    ) async {
      await pumpNexo(
        tester,
        child: NexoSectionLabel(
          text: 'Ayer',
          trailing: r'+$ 5.880.000',
          trailingColor: NexoColors.dark.success,
        ),
      );
      expect(find.text('AYER'), findsOneWidget);
      expect(
        tester.getSemantics(find.text('AYER')),
        matchesSemantics(isHeader: true, label: 'AYER'),
      );
      expect(_textColor(tester, r'+$ 5.880.000'), NexoColors.dark.success);
    });
  });

  group('estados', () {
    testWidgets('el esqueleto se anuncia como cargando y tiene sus filas', (
      WidgetTester tester,
    ) async {
      await pumpNexo(
        tester,
        child: const SizedBox(width: 360, child: NexoSkeletonList(rows: 4)),
      );
      expect(find.bySemanticsLabel('Cargando'), findsOneWidget);
      expect(find.byType(Divider), findsNWidgets(3));
      // El brillo se repite: avanza sin quedarse esperando.
      await tester.pump(const Duration(milliseconds: 600));
    });

    testWidgets('el esqueleto queda quieto si se reduce el movimiento', (
      WidgetTester tester,
    ) async {
      await pumpNexo(
        tester,
        child: const MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: SizedBox(width: 360, child: NexoSkeletonList()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(NexoSkeletonList), findsOneWidget);
    });

    testWidgets('el error en línea explica y reintenta', (
      WidgetTester tester,
    ) async {
      int retries = 0;
      await pumpNexo(
        tester,
        child: SizedBox(
          width: 360,
          child: NexoInlineError(
            title: 'Sin conexión',
            message: 'Ven los datos de hace 5 minutos.',
            onRetry: () => retries++,
          ),
        ),
      );
      expect(_textColor(tester, 'Sin conexión'), NexoColors.dark.error);
      expect(find.text('Ven los datos de hace 5 minutos.'), findsOneWidget);
      await tester.tap(find.text('Reintentar'));
      expect(retries, 1);
    });

    testWidgets('la confirmación muestra el visto y su acción', (
      WidgetTester tester,
    ) async {
      int actions = 0;
      await pumpNexo(
        tester,
        child: Builder(
          builder: (BuildContext context) => TextButton(
            onPressed: () => showNexoConfirmation(
              context,
              message: 'Gasto registrado',
              actionLabel: 'Ver',
              onAction: () => actions++,
            ),
            child: const Text('abrir'),
          ),
        ),
      );
      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();
      expect(find.text('Gasto registrado'), findsOneWidget);
      expect(find.byIcon(LucideIcons.check), findsOneWidget);
      await tester.tap(find.text('Ver'));
      expect(actions, 1);
    });
  });
}
