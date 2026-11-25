import 'package:feather_icons/feather_icons.dart';
import 'package:flutter/material.dart';
import 'package:nexo/features/settings/domain/entities/appearance.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';

/// Modo de tema de Flutter para cada apariencia.
ThemeMode themeModeFor(Appearance appearance) => switch (appearance) {
  Appearance.dark => ThemeMode.dark,
  Appearance.light => ThemeMode.light,
  Appearance.system => ThemeMode.system,
};

String appearanceLabel(AppLocalizations l10n, Appearance appearance) =>
    switch (appearance) {
      Appearance.dark => l10n.appearanceDark,
      Appearance.light => l10n.appearanceLight,
      Appearance.system => l10n.appearanceSystem,
    };

IconData appearanceIcon(Appearance appearance) => switch (appearance) {
  Appearance.dark => FeatherIcons.moon,
  Appearance.light => FeatherIcons.sun,
  Appearance.system => FeatherIcons.smartphone,
};
