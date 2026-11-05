import 'package:nexo/features/settings/domain/repositories/appearance_repository.dart';
import 'package:nexo/features/settings/infrastructure/repositories/preferences_appearance_repository.dart';
import 'package:nexo/shared/infrastructure/services/preferences.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'settings_providers.g.dart';

@Riverpod(keepAlive: true)
AppearanceRepository appearanceRepository(Ref ref) =>
    PreferencesAppearanceRepository(
      preferences: ref.watch(sharedPreferencesProvider),
    );
