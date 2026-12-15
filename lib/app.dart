import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nexo/features/auth/presentation/widgets/app_lock_gate.dart';
import 'package:nexo/features/settings/presentation/helpers/appearance_helpers.dart';
import 'package:nexo/features/settings/presentation/providers/appearance/appearance_provider.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_theme.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/navigation/app_router.dart';
import 'package:nexo/shared/presentation/widgets/dismiss_keyboard.dart';
import 'package:nexo/shared/presentation/widgets/wide_frame.dart';

class NexoApp extends ConsumerWidget {
  const NexoApp({super.key, this.locale});

  /// Fuerza un idioma; por defecto se usa el del sistema.
  final Locale? locale;

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
    onGenerateTitle: (BuildContext context) => context.l10n.appName,
    debugShowCheckedModeBanner: false,
    theme: NexoTheme.light(),
    darkTheme: NexoTheme.dark(),
    themeMode: themeModeFor(ref.watch(appearanceControllerProvider)),
    locale: locale,
    routerConfig: ref.watch(appRouterProvider),
    builder: (BuildContext context, Widget? child) => WideFrame(
      child: DismissKeyboard(
        child: AppLockGate(child: child ?? const SizedBox.shrink()),
      ),
    ),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
  );
}
