import 'package:flutter/material.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/widgets/nexo_empty_state.dart';
import 'package:nexo/shared/presentation/widgets/nexo_scaffold.dart';
import 'package:nexo/shared/presentation/widgets/nexo_screen_header.dart';

/// Metas del hogar. Vacía hasta la fase 4.
class GoalsScreen extends StatelessWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    return NexoScaffold(
      header: NexoScreenHeader(title: l10n.tabGoals),
      fill: NexoEmptyState(
        icon: Icons.flag_rounded,
        title: l10n.goalsEmptyTitle,
        message: l10n.goalsEmptyMessage,
      ),
    );
  }
}
