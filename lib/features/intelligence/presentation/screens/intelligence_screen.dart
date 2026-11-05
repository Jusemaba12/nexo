import 'package:flutter/material.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/widgets/nexo_empty_state.dart';
import 'package:nexo/shared/presentation/widgets/nexo_scaffold.dart';
import 'package:nexo/shared/presentation/widgets/nexo_screen_header.dart';

/// Inteligencia: recomendaciones, simulaciones y chat. Vacía hasta la fase 5.
class IntelligenceScreen extends StatelessWidget {
  const IntelligenceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    return NexoScaffold(
      header: NexoScreenHeader(title: l10n.tabIntelligence),
      fill: NexoEmptyState(
        icon: Icons.auto_awesome_rounded,
        title: l10n.intelligenceEmptyTitle,
        message: l10n.intelligenceEmptyMessage,
      ),
    );
  }
}
