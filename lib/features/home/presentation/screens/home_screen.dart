import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nexo/features/account/presentation/providers/account/account_provider.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/navigation/routes.dart';
import 'package:nexo/shared/presentation/widgets/nexo_app_bar.dart';
import 'package:nexo/shared/presentation/widgets/nexo_avatar.dart';
import 'package:nexo/shared/presentation/widgets/nexo_card.dart';
import 'package:nexo/shared/presentation/widgets/nexo_empty_state.dart';
import 'package:nexo/shared/presentation/widgets/nexo_scaffold.dart';
import 'package:nexo/shared/presentation/widgets/nexo_screen_header.dart';

/// Inicio. Hasta que haya movimientos (fase 2) solo explica qué verán; el
/// subtítulo lo dará el motor financiero, nunca un texto inventado.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final String name =
        ref.watch(accountControllerProvider).value?.displayName ?? '';
    return NexoScaffold(
      header: NexoAppBar(
        leading: NexoHeaderButton(
          icon: Icons.menu_rounded,
          tooltip: l10n.openSettings,
          onPressed: () => const SettingsRoute().go(context),
        ),
        center: NexoAvatar(label: l10n.profileAvatar),
      ),
      children: <Widget>[
        NexoScreenHeader(
          title: name.isEmpty ? l10n.homeGreeting : l10n.homeGreetingName(name),
          subtitle: l10n.homeNoDataSubtitle,
        ),
        NexoCard(
          elevated: true,
          child: NexoEmptyState(
            icon: Icons.account_balance_wallet_rounded,
            title: l10n.homeSummaryEmptyTitle,
            message: l10n.homeSummaryEmptyMessage,
          ),
        ),
      ],
    );
  }
}
