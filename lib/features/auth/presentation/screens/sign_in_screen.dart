import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nexo/features/auth/presentation/providers/sign_in/sign_in_provider.dart';
import 'package:nexo/features/auth/presentation/providers/sign_in/sign_in_state.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/widgets/nexo_brand_mark.dart';
import 'package:nexo/shared/presentation/widgets/nexo_button.dart';
import 'package:nexo/shared/presentation/widgets/nexo_form.dart';
import 'package:nexo/shared/presentation/widgets/nexo_grouped_list.dart';

/// Entrar con el correo: se envía un código y se escribe aquí. Cada miembro
/// del hogar entra con su propio correo.
class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  /// Supabase permite configurar códigos de 6 a 10 dígitos.
  static const int _minCode = 6;
  static const int _maxCode = 10;

  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _code = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    await ref
        .read(signInControllerProvider.notifier)
        .submit(email: _email.text, code: _code.text);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    final SignInState signIn = ref.watch(signInControllerProvider);
    final bool sent = signIn.codeSent;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(NexoSizes.gutter),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    const SizedBox(height: NexoSizes.blockGap),
                    NexoEntryHeader(
                      title: l10n.signInTitle,
                      subtitle: sent
                          ? l10n.signInCodeSent(_email.text.trim())
                          : l10n.signInSubtitle,
                    ),
                    const SizedBox(height: 36),
                    NexoGroupedList(
                      children: <Widget>[
                        NexoFormTextField(
                          label: l10n.signInEmail,
                          controller: _email,
                          enabled: !sent && !signIn.loading,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _submit(),
                          validator: (String? value) =>
                              _emailPattern.hasMatch(value?.trim() ?? '')
                              ? null
                              : l10n.signInEmailInvalid,
                        ),
                        if (sent)
                          NexoFormTextField(
                            label: l10n.signInCode,
                            controller: _code,
                            enabled: !signIn.loading,
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.done,
                            inputFormatters: <TextInputFormatter>[
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(_maxCode),
                            ],
                            onSubmitted: (_) => _submit(),
                            validator: (String? value) {
                              final int length = value?.trim().length ?? 0;
                              return length >= _minCode && length <= _maxCode
                                  ? null
                                  : l10n.signInCodeInvalid;
                            },
                          ),
                      ],
                    ),
                    if (signIn.failed) ...<Widget>[
                      const SizedBox(height: NexoSizes.gap * 1.5),
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          sent ? l10n.signInVerifyError : l10n.signInSendError,
                          style: NexoTypography.helper.copyWith(
                            color: colors.error,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: NexoSizes.blockGap),
                    NexoPrimaryButton(
                      label: sent ? l10n.signInVerify : l10n.signInSend,
                      loading: signIn.loading,
                      onPressed: _submit,
                    ),
                    if (sent) ...<Widget>[
                      const SizedBox(height: NexoSizes.gap),
                      TextButton(
                        onPressed: signIn.loading
                            ? null
                            : () {
                                _code.clear();
                                ref
                                    .read(signInControllerProvider.notifier)
                                    .changeEmail();
                              },
                        child: Text(l10n.signInChangeEmail),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
