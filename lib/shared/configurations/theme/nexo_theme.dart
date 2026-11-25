import 'package:flutter/material.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';

/// Tema de NEXO: superficies neutras sin bordes (la profundidad sale del
/// contraste entre capas), tarjetas muy redondeadas y acentos de NEXO.
/// Oscuro por defecto; claro disponible desde Ajustes.
abstract final class NexoTheme {
  static ThemeData dark() =>
      _build(brightness: Brightness.dark, c: NexoColors.dark);

  static ThemeData light() =>
      _build(brightness: Brightness.light, c: NexoColors.light);

  static ThemeData _build({
    required Brightness brightness,
    required NexoColors c,
  }) {
    final ColorScheme scheme = ColorScheme(
      brightness: brightness,
      primary: c.primary,
      onPrimary: c.onPrimary,
      secondary: c.secondary,
      onSecondary: c.onAvatar,
      secondaryContainer: c.avatarBackground,
      onSecondaryContainer: c.onAvatar,
      error: c.error,
      onError: c.onPrimary,
      surface: c.background,
      onSurface: c.textPrimary,
      onSurfaceVariant: c.textSecondary,
      surfaceContainerLowest: c.background,
      surfaceContainerLow: c.surface,
      surfaceContainer: c.surface,
      surfaceContainerHigh: c.surfaceElevated,
      surfaceContainerHighest: c.surfaceElevated,
      outline: c.textSecondary,
      outlineVariant: c.surfaceElevated,
      surfaceTint: Colors.transparent,
    );
    final ThemeData base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: NexoTypography.body,
    );
    final TextTheme text = base.textTheme
        .copyWith(
          headlineSmall: NexoTypography.greeting,
          titleLarge: NexoTypography.cardTitle,
          titleMedium: NexoTypography.cardTitle.copyWith(fontSize: 16),
          bodyLarge: NexoTypography.text,
          bodyMedium: NexoTypography.listRow,
          bodySmall: NexoTypography.listRow.copyWith(fontSize: 12),
          labelLarge: NexoTypography.button,
          labelMedium: NexoTypography.label,
          labelSmall: NexoTypography.label.copyWith(fontSize: 11),
        )
        .apply(bodyColor: c.textPrimary, displayColor: c.textPrimary);

    final BorderRadius listRadius = BorderRadius.circular(NexoSizes.radiusList);
    OutlineInputBorder inputBorder({Color? color, double width = 1.5}) =>
        OutlineInputBorder(
          borderRadius: listRadius,
          borderSide: color == null
              ? BorderSide.none
              : BorderSide(color: color, width: width),
        );

    return base.copyWith(
      textTheme: text,
      scaffoldBackgroundColor: c.background,
      extensions: <ThemeExtension<dynamic>>[c],
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: c.background,
        foregroundColor: c.textPrimary,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: NexoTypography.cardTitle.copyWith(color: c.textPrimary),
      ),
      iconTheme: IconThemeData(color: c.textPrimary),
      dividerTheme: DividerThemeData(
        color: c.surfaceElevated,
        thickness: 1,
        space: 1,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: c.primary,
          foregroundColor: c.onPrimary,
          disabledBackgroundColor: c.surfaceElevated,
          disabledForegroundColor: c.textSecondary,
          minimumSize: const Size.fromHeight(NexoSizes.buttonHeight),
          shape: RoundedRectangleBorder(borderRadius: listRadius),
          textStyle: NexoTypography.button,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: c.surfaceElevated,
          foregroundColor: c.textPrimary,
          disabledForegroundColor: c.textSecondary,
          minimumSize: const Size.fromHeight(NexoSizes.buttonHeight),
          side: BorderSide.none,
          shape: RoundedRectangleBorder(borderRadius: listRadius),
          textStyle: NexoTypography.button,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: c.primary,
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(borderRadius: listRadius),
          textStyle: NexoTypography.button,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: NexoSizes.cardPadding,
          vertical: 18,
        ),
        border: inputBorder(),
        enabledBorder: inputBorder(),
        focusedBorder: inputBorder(color: c.primary),
        errorBorder: inputBorder(color: c.error),
        focusedErrorBorder: inputBorder(color: c.error),
        labelStyle: NexoTypography.text.copyWith(color: c.textSecondary),
        floatingLabelStyle: NexoTypography.label.copyWith(color: c.primary),
        hintStyle: NexoTypography.text.copyWith(color: c.textSecondary),
        errorStyle: NexoTypography.label.copyWith(color: c.error),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: c.textPrimary,
        textColor: c.textPrimary,
        titleTextStyle: NexoTypography.text.copyWith(color: c.textPrimary),
        subtitleTextStyle: NexoTypography.listRow.copyWith(
          color: c.textSecondary,
        ),
        shape: RoundedRectangleBorder(borderRadius: listRadius),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (Set<WidgetState> states) => states.contains(WidgetState.selected)
              ? c.primary
              : c.textSecondary,
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: c.primary,
        linearTrackColor: c.surfaceElevated,
        circularTrackColor: c.surfaceElevated,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: c.textSecondary,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(NexoSizes.radiusCard),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(NexoSizes.radiusCard),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: c.textPrimary,
        contentTextStyle: NexoTypography.listRow.copyWith(color: c.background),
        shape: RoundedRectangleBorder(borderRadius: listRadius),
      ),
      // Como en el Figma: sin bordes; lo elegido va en lavanda con texto
      // oscuro y lo demás sobre la superficie de lista.
      chipTheme: ChipThemeData(
        backgroundColor: c.surface,
        selectedColor: c.avatarBackground,
        disabledColor: c.surface,
        side: BorderSide.none,
        showCheckmark: false,
        checkmarkColor: c.onAvatar,
        labelStyle: NexoTypography.listRow.copyWith(color: c.textPrimary),
        secondaryLabelStyle: NexoTypography.listRow.copyWith(color: c.onAvatar),
        padding: const EdgeInsets.symmetric(
          horizontal: NexoSizes.small,
          vertical: NexoSizes.tight + NexoSizes.hairline,
        ),
        shape: RoundedRectangleBorder(borderRadius: listRadius),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith(
            (Set<WidgetState> states) => states.contains(WidgetState.selected)
                ? c.avatarBackground
                : c.surface,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (Set<WidgetState> states) => states.contains(WidgetState.selected)
                ? c.onAvatar
                : c.textSecondary,
          ),
          side: const WidgetStatePropertyAll<BorderSide>(BorderSide.none),
          shape: WidgetStatePropertyAll<OutlinedBorder>(
            RoundedRectangleBorder(borderRadius: listRadius),
          ),
          textStyle: WidgetStatePropertyAll<TextStyle>(NexoTypography.listRow),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: c.textPrimary,
          borderRadius: BorderRadius.circular(8),
        ),
        textStyle: NexoTypography.label.copyWith(color: c.background),
      ),
    );
  }
}
