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
import 'package:nexo/shared/presentation/widgets/nexo_brand_mark.dart';
import 'package:nexo/shared/presentation/widgets/nexo_button.dart';
import 'package:nexo/shared/presentation/widgets/nexo_form.dart';
import 'package:nexo/shared/presentation/widgets/nexo_grouped_list.dart';
import 'package:nexo/shared/presentation/widgets/nexo_notices.dart';
import 'package:nexo/shared/presentation/widgets/nexo_segmented.dart';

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
              const SizedBox(height: NexoSizes.blockGap),
              NexoEntryHeader(
                title: l10n.householdSetupTitle,
                subtitle: l10n.householdSetupSubtitle,
              ),
              const SizedBox(height: 36),
              NexoSegmented<_Mode>(
                segments: <NexoSegment<_Mode>>[
                  NexoSegment<_Mode>(
                    value: _Mode.create,
                    label: l10n.householdSetupCreate,
                  ),
                  NexoSegment<_Mode>(
                    value: _Mode.join,
                    label: l10n.householdSetupJoin,
                  ),
                ],
                selected: _mode,
                onChanged: (_Mode mode) {
                  if (_busy) return;
                  setState(() {
                    _mode = mode;
                    _error = null;
                  });
                },
              ),
              const SizedBox(height: NexoSizes.blockGap),
              NexoGroupedList(
                children: <Widget>[
                  if (creating)
                    NexoFormTextField(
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
                    NexoFormTextField(
                      key: const ValueKey<String>('invitationCode'),
                      label: l10n.householdCodeLabel,
                      hint: l10n.householdCodeHint,
                      controller: _code,
                      enabled: !_busy,
                      autofocus: true,
                      textInputAction: TextInputAction.done,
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
                ],
              ),
              const SizedBox(height: NexoSizes.small),
              Text(
                creating
                    ? l10n.householdSetupCreateHelp
                    : l10n.householdSetupJoinHelp,
                style: NexoTypography.helper.copyWith(
                  color: colors.textSecondary,
                ),
              ),
              if (_error case final String error?) ...<Widget>[
                const SizedBox(height: NexoSizes.gap),
                NexoInlineError(title: error),
              ],
              const SizedBox(height: NexoSizes.blockGap),
              NexoPrimaryButton(
                label: creating
                    ? l10n.householdSetupCreateAction
                    : l10n.householdSetupJoinAction,
                loading: _busy,
                onPressed: _submit,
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
