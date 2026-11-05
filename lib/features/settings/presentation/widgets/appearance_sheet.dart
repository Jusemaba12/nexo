import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nexo/features/settings/domain/entities/appearance.dart';
import 'package:nexo/features/settings/presentation/helpers/appearance_helpers.dart';
import 'package:nexo/features/settings/presentation/providers/appearance/appearance_provider.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/helpers/result_snack_bar.dart';
import 'package:nexo/shared/presentation/widgets/nexo_bottom_sheet.dart';

/// Abre la hoja para elegir oscuro, claro o como el teléfono.
Future<void> showAppearanceSheet(BuildContext context) =>
    showNexoBottomSheet<void>(
      context: context,
      title: context.l10n.settingsAppearance,
      child: const AppearanceOptions(),
    );

/// Opciones de apariencia; el cambio se aplica al momento.
class AppearanceOptions extends ConsumerWidget {
  const AppearanceOptions({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final Appearance current = ref.watch(appearanceControllerProvider);
    return RadioGroup<Appearance>(
      groupValue: current,
      onChanged: (Appearance? selected) async {
        if (selected == null) return;
        final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
        showResultSnackBar(
          messenger: messenger,
          l10n: l10n,
          result: await ref
              .read(appearanceControllerProvider.notifier)
              .select(selected),
        );
      },
      child: Column(
        children: <Widget>[
          for (final Appearance appearance in Appearance.values)
            RadioListTile<Appearance>(
              value: appearance,
              contentPadding: EdgeInsets.zero,
              secondary: Icon(appearanceIcon(appearance)),
              title: Text(appearanceLabel(l10n, appearance)),
            ),
        ],
      ),
    );
  }
}
