import 'package:feather_icons/feather_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nexo/features/auth/presentation/providers/app_lock/app_lock_provider.dart';
import 'package:nexo/features/household/domain/services/household_name.dart';
import 'package:nexo/features/household/domain/services/invitation_code.dart';
import 'package:nexo/features/household/presentation/helpers/household_messages.dart';
import 'package:nexo/features/household/presentation/providers/household/household_provider.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/domain/failures/failure.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/widgets/nexo_button.dart';
import 'package:nexo/shared/presentation/widgets/nexo_card.dart';
import 'package:nexo/shared/presentation/widgets/nexo_input.dart';
import 'package:nexo/shared/presentation/widgets/nexo_screen_header.dart';

enum _Mode { create, join }

/// Después del aviso, cada cuenta crea su hogar o se une al de su pareja
/// con el código que ella le pasó.
class HouseholdSetupScreen extends ConsumerStatefulWidget {
  const HouseholdSetupScreen({super.key});

  @override
  ConsumerState<HouseholdSetupScreen> createState() =>
      _HouseholdSetupScreenState();
}

class _HouseholdSetupScreenState extends ConsumerState<HouseholdSetupScreen> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _code = TextEditingController();
  _Mode _mode = _Mode.create;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final AppLocalizations l10n = context.l10n;
    setState(() {
      _busy = true;
      _error = null;
    });
    final HouseholdController household = ref.read(
      householdControllerProvider.notifier,
    );
    final Result<void> result = _mode == _Mode.create
        ? await household.create(_name.text)
        : await household.join(_code.text);
    if (!mounted) return;
    // Si salió bien, el router lleva a Inicio.
    if (result case Err<void>(:final Failure failure)) {
      setState(() {
        _busy = false;
        _error = householdFailureMessage(l10n, failure: failure);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    final bool creating = _mode == _Mode.create;
    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(NexoSizes.gutter),
            children: <Widget>[
              NexoScreenHeader(
                title: l10n.householdSetupTitle,
                subtitle: l10n.householdSetupSubtitle,
              ),
              const SizedBox(height: NexoSizes.blockGap),
              SegmentedButton<_Mode>(
                segments: <ButtonSegment<_Mode>>[
                  ButtonSegment<_Mode>(
                    value: _Mode.create,
                    icon: const Icon(FeatherIcons.plusSquare),
                    label: Text(l10n.householdSetupCreate),
                  ),
                  ButtonSegment<_Mode>(
                    value: _Mode.join,
                    icon: const Icon(FeatherIcons.key),
                    label: Text(l10n.householdSetupJoin),
                  ),
                ],
                selected: <_Mode>{_mode},
                onSelectionChanged: _busy
                    ? null
                    : (Set<_Mode> selected) => setState(() {
                        _mode = selected.single;
                        _error = null;
                      }),
              ),
              const SizedBox(height: NexoSizes.blockGap),
              NexoCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Text(
                      creating
                          ? l10n.householdSetupCreateHelp
                          : l10n.householdSetupJoinHelp,
                      style: NexoTypography.listRow.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: NexoSizes.blockGap),
                    if (creating)
                      NexoInput(
                        key: const ValueKey<String>('householdName'),
                        label: l10n.householdNameLabel,
                        hint: l10n.householdNameHint,
                        controller: _name,
                        enabled: !_busy,
                        textInputAction: TextInputAction.done,
                        inputFormatters: <TextInputFormatter>[
                          LengthLimitingTextInputFormatter(
                            householdNameMaxLength,
                          ),
                        ],
                        onSubmitted: (_) => _submit(),
                        validator: (String? value) =>
                            (value?.trim().isEmpty ?? true)
                            ? l10n.householdErrorName
                            : null,
                      )
                    else
                      NexoInput(
                        key: const ValueKey<String>('invitationCode'),
                        label: l10n.householdCodeLabel,
                        hint: l10n.householdCodeHint,
                        controller: _code,
                        enabled: !_busy,
                        textInputAction: TextInputAction.done,
                        autofocus: true,
                        inputFormatters: <TextInputFormatter>[
                          LengthLimitingTextInputFormatter(
                            invitationCodeLength + 2,
                          ),
                        ],
                        onSubmitted: (_) => _submit(),
                        validator: (String? value) =>
                            isWellFormedInvitationCode(value ?? '')
                            ? null
                            : l10n.householdErrorInvalidCode,
                      ),
                    if (_error case final String error?) ...<Widget>[
                      const SizedBox(height: NexoSizes.gap * 1.5),
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          error,
                          style: NexoTypography.listRow.copyWith(
                            color: colors.error,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: NexoSizes.blockGap),
                    NexoPrimaryButton(
                      label: creating
                          ? l10n.householdSetupCreateAction
                          : l10n.householdSetupJoinAction,
                      loading: _busy,
                      onPressed: _submit,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: NexoSizes.gap),
              TextButton(
                // Ya hay PIN: salir es desvincular el teléfono.
                onPressed: _busy
                    ? null
                    : () =>
                          ref.read(appLockControllerProvider.notifier).unlink(),
                child: Text(l10n.useAnotherAccount),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
