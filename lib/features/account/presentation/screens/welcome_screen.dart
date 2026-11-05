import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nexo/features/account/application/use_cases/accept_privacy_use_case.dart';
import 'package:nexo/features/account/presentation/providers/account/account_provider.dart';
import 'package:nexo/features/auth/application/use_cases/sign_out_use_case.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/helpers/result_snack_bar.dart';
import 'package:nexo/shared/presentation/widgets/nexo_button.dart';
import 'package:nexo/shared/presentation/widgets/nexo_card.dart';
import 'package:nexo/shared/presentation/widgets/nexo_input.dart';
import 'package:nexo/shared/presentation/widgets/nexo_screen_header.dart';

/// Aviso de privacidad (Ley 1581 de 2012) que cada cuenta acepta una vez,
/// junto con el nombre que verá el resto del hogar.
class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  final TextEditingController _name = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _accept() async {
    if (!_form.currentState!.validate()) return;
    final AppLocalizations l10n = context.l10n;
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    final bool done = showResultSnackBar(
      messenger: messenger,
      l10n: l10n,
      result: await ref
          .read(accountControllerProvider.notifier)
          .acceptPrivacy(displayName: _name.text),
    );
    // Si salió bien, el router lleva a la siguiente pantalla.
    if (!done && mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    Widget point(IconData icon, String text) => Padding(
      padding: const EdgeInsets.only(bottom: NexoSizes.gap * 1.5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 22, color: colors.primary),
          const SizedBox(width: NexoSizes.gap * 1.2),
          Expanded(
            child: Text(
              text,
              style: NexoTypography.listRow.copyWith(color: colors.textPrimary),
            ),
          ),
        ],
      ),
    );
    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(NexoSizes.gutter),
            children: <Widget>[
              NexoScreenHeader(
                title: l10n.welcomeTitle,
                subtitle: l10n.welcomeIntro,
              ),
              const SizedBox(height: NexoSizes.blockGap),
              NexoInput(
                label: l10n.welcomeNameLabel,
                hint: l10n.welcomeNameHint,
                controller: _name,
                enabled: !_busy,
                textInputAction: TextInputAction.done,
                autofillHints: const <String>[AutofillHints.givenName],
                inputFormatters: <TextInputFormatter>[
                  LengthLimitingTextInputFormatter(
                    AcceptPrivacyUseCase.maxNameLength,
                  ),
                ],
                validator: (String? value) => (value?.trim().isEmpty ?? true)
                    ? l10n.welcomeNameRequired
                    : null,
              ),
              const SizedBox(height: NexoSizes.blockGap),
              NexoCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      l10n.welcomeDataTitle,
                      style: NexoTypography.cardTitle.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: NexoSizes.blockGap),
                    point(Icons.home_outlined, l10n.welcomeShared),
                    point(Icons.lock_outline_rounded, l10n.welcomeStorage),
                    point(Icons.auto_awesome_outlined, l10n.welcomeAi),
                    point(
                      Icons.check_circle_outline_rounded,
                      l10n.welcomeApproval,
                    ),
                    point(Icons.delete_outline_rounded, l10n.welcomeRights),
                  ],
                ),
              ),
              const SizedBox(height: NexoSizes.blockGap),
              NexoPrimaryButton(
                label: l10n.welcomeAccept,
                loading: _busy,
                onPressed: _accept,
              ),
              const SizedBox(height: NexoSizes.gap),
              TextButton(
                onPressed: _busy
                    ? null
                    : () => ref.read(signOutUseCaseProvider).call(),
                child: Text(l10n.welcomeLeave),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
