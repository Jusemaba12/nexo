import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nexo/features/account/domain/services/display_name.dart';
import 'package:nexo/features/account/presentation/providers/account/account_provider.dart';
import 'package:nexo/features/auth/application/use_cases/sign_out_use_case.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/helpers/result_snack_bar.dart';
import 'package:nexo/shared/presentation/widgets/nexo_brand_mark.dart';
import 'package:nexo/shared/presentation/widgets/nexo_button.dart';
import 'package:nexo/shared/presentation/widgets/nexo_form.dart';
import 'package:nexo/shared/presentation/widgets/nexo_grouped_list.dart';
import 'package:nexo/shared/presentation/widgets/nexo_section_label.dart';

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
      padding: const EdgeInsets.symmetric(
        horizontal: NexoSizes.cardPadding,
        vertical: NexoSizes.gap,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          NexoIconBox(icon: icon, color: colors.secondary),
          const SizedBox(width: NexoSizes.gap),
          Expanded(
            child: Text(
              text,
              style: NexoTypography.helper.copyWith(
                fontSize: 14,
                color: colors.textPrimary,
              ),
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
              const SizedBox(height: NexoSizes.blockGap),
              NexoEntryHeader(
                title: l10n.welcomeTitle,
                subtitle: l10n.welcomeIntro,
              ),
              const SizedBox(height: 36),
              NexoGroupedList(
                children: <Widget>[
                  NexoFormTextField(
                    label: l10n.welcomeNameLabel,
                    hint: l10n.welcomeNameHint,
                    controller: _name,
                    enabled: !_busy,
                    textInputAction: TextInputAction.done,
                    autofillHints: const <String>[AutofillHints.givenName],
                    inputFormatters: <TextInputFormatter>[
                      LengthLimitingTextInputFormatter(displayNameMaxLength),
                    ],
                    validator: (String? value) =>
                        (value?.trim().isEmpty ?? true)
                        ? l10n.welcomeNameRequired
                        : null,
                  ),
                ],
              ),
              const SizedBox(height: NexoSizes.blockGap),
              NexoSectionLabel(text: l10n.welcomeDataTitle),
              const SizedBox(height: NexoSizes.small),
              NexoGroupedList(
                children: <Widget>[
                  point(LucideIcons.layoutGrid, l10n.welcomeShared),
                  point(LucideIcons.lock, l10n.welcomeStorage),
                  point(LucideIcons.zap, l10n.welcomeAi),
                  point(LucideIcons.circleCheck, l10n.welcomeApproval),
                  point(LucideIcons.trash2, l10n.welcomeRights),
                ],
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
