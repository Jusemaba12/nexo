import 'package:nexo/features/settings/domain/repositories/amount_privacy_repository.dart';
import 'package:nexo/features/settings/domain/repositories/appearance_repository.dart';
import 'package:nexo/features/settings/infrastructure/repositories/preferences_amount_privacy_repository.dart';
import 'package:nexo/features/settings/infrastructure/repositories/preferences_appearance_repository.dart';
import 'package:nexo/shared/infrastructure/services/preferences.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'settings_providers.g.dart';

@Riverpod(keepAlive: true)
AppearanceRepository appearanceRepository(Ref ref) =>
    PreferencesAppearanceRepository(
      preferences: ref.watch(sharedPreferencesProvider),
    );

@Riverpod(keepAlive: true)
AmountPrivacyRepository amountPrivacyRepository(Ref ref) =>
    PreferencesAmountPrivacyRepository(
      preferences: ref.watch(sharedPreferencesProvider),
    );
