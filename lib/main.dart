import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nexo/app.dart';
import 'package:nexo/shared/configurations/environment/env.dart';
import 'package:nexo/shared/infrastructure/services/preferences.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Que la versión de producción recorte también las fuentes de los otros
  // grosores de Lucide en vez de incluirlas enteras. No hace nada al
  // ejecutarse.
  LucideIcons.forceCompileTimeTreeShaking();
  if (Env.hasBackend) {
    await Supabase.initialize(
      url: Env.supabaseUrl,
      publishableKey: Env.supabasePublishableKey,
    );
  }
  final SharedPreferencesWithCache preferences = await openPreferences();
  runApp(
    ProviderScope(
      overrides: <Override>[
        sharedPreferencesProvider.overrideWithValue(preferences),
      ],
      child: const NexoApp(),
    ),
  );
}
