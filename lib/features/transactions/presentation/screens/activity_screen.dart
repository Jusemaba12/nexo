import 'package:flutter/material.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/widgets/nexo_empty_state.dart';
import 'package:nexo/shared/presentation/widgets/nexo_scaffold.dart';
import 'package:nexo/shared/presentation/widgets/nexo_screen_header.dart';

/// Actividad: movimientos del hogar. Vacía hasta la fase 2.
class ActivityScreen extends StatelessWidget {
  const ActivityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    return NexoScaffold(
      header: NexoScreenHeader(title: l10n.tabActivity),
      fill: NexoEmptyState(
        icon: Icons.receipt_long_rounded,
        title: l10n.activityEmptyTitle,
        message: l10n.activityEmptyMessage,
      ),
    );
  }
}
