import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:nexo/features/sources/domain/entities/email_sync_status.dart';
import 'package:nexo/features/sources/presentation/helpers/bank_email_helpers.dart';
import 'package:nexo/features/sources/presentation/providers/bank_email/bank_email_provider.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/domain/failures/failure.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/widgets/nexo_app_bar.dart';
import 'package:nexo/shared/presentation/widgets/nexo_button.dart';
import 'package:nexo/shared/presentation/widgets/nexo_card.dart';
import 'package:nexo/shared/presentation/widgets/nexo_screen_header.dart';

/// Ajustes → Correo de Bancolombia: generar el script de Gmail que envía las
/// alertas a NEXO (ADR-002), ver si están llegando y desconectarlo.
class BankEmailScreen extends ConsumerStatefulWidget {
  const BankEmailScreen({super.key});

  @override
  ConsumerState<BankEmailScreen> createState() => _BankEmailScreenState();
}

class _BankEmailScreenState extends ConsumerState<BankEmailScreen> {
  /// El script con la clave: solo existe mientras la pantalla está abierta.
  String? _script;
  bool _busy = false;

  Future<void> _generate({required bool replacing}) async {
    final AppLocalizations l10n = context.l10n;
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    if (replacing) {
      final bool? confirmed = await showDialog<bool>(
        context: context,
        builder: (BuildContext context) => AlertDialog(
          title: Text(l10n.bankEmailNewScriptTitle),
          content: Text(l10n.bankEmailNewScriptMessage),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.bankEmailGenerate),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
    }
    setState(() => _busy = true);
    final Result<String> result = await ref
        .read(bankEmailControllerProvider.notifier)
        .createScript();
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (result case Ok<String>(:final String value)) _script = value;
    });
    if (result case Err<String>(:final Failure failure)) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(bankEmailFailureMessage(l10n, failure: failure)),
        ),
      );
    }
  }

  Future<void> _copy(String script) async {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final String copied = context.l10n.bankEmailCopied;
    await Clipboard.setData(ClipboardData(text: script));
    messenger.showSnackBar(SnackBar(content: Text(copied)));
  }

  Future<void> _revoke() async {
    final AppLocalizations l10n = context.l10n;
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text(l10n.bankEmailRevokeTitle),
        content: Text(l10n.bankEmailRevokeMessage),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.bankEmailRevoke),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final Result<void> result = await ref
        .read(bankEmailControllerProvider.notifier)
        .revoke();
    if (!mounted) return;
    setState(() => _script = null);
    messenger.showSnackBar(
      SnackBar(
        content: Text(switch (result) {
          Ok<void>() => l10n.bankEmailRevoked,
          Err<void>(:final Failure failure) => bankEmailFailureMessage(
            l10n,
            failure: failure,
          ),
        }),
      ),
    );
  }

  String _when(AppLocalizations l10n, DateTime at) =>
      DateFormat('d MMM, HH:mm', l10n.localeName).format(at.toLocal());

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    final EmailSyncStatus status =
        ref.watch(bankEmailControllerProvider).value?.status ??
        EmailSyncStatus.none;
    final String? script = _script;
    final TextStyle help = NexoTypography.listRow.copyWith(
      color: colors.textSecondary,
    );
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(NexoSizes.gutter),
          children: <Widget>[
            NexoAppBar(
              leading: NexoHeaderButton(
                icon: Icons.arrow_back_rounded,
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: () => context.pop(),
              ),
              center: const SizedBox.shrink(),
            ),
            const SizedBox(height: NexoSizes.blockGap),
            NexoScreenHeader(
              title: l10n.bankEmailTitle,
              subtitle: l10n.bankEmailSubtitle,
            ),
            const SizedBox(height: NexoSizes.blockGap),
            NexoCard(
              child: Row(
                children: <Widget>[
                  Icon(
                    status.hasKey
                        ? Icons.mark_email_read_outlined
                        : Icons.mail_outline_rounded,
                    color: status.hasKey
                        ? colors.success
                        : colors.textSecondary,
                  ),
                  const SizedBox(width: NexoSizes.gap * 1.5),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          status.hasKey
                              ? l10n.bankEmailConnected
                              : l10n.bankEmailNotConnected,
                          style: NexoTypography.listRow.copyWith(
                            color: colors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: NexoSizes.hairline),
                        Text(
                          switch (status.lastEmailAt) {
                            final DateTime at => l10n.bankEmailLastEmail(
                              _when(l10n, at),
                            ),
                            null => l10n.bankEmailNoEmailsYet,
                          },
                          style: NexoTypography.label.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: NexoSizes.blockGap),
            Text(l10n.bankEmailSteps, style: help),
            const SizedBox(height: NexoSizes.gap),
            Text(l10n.bankEmailDigitsHint, style: help),
            const SizedBox(height: NexoSizes.blockGap),
            if (script != null) ...<Widget>[
              Container(
                constraints: const BoxConstraints(maxHeight: 220),
                padding: const EdgeInsets.all(NexoSizes.gap * 1.5),
                decoration: BoxDecoration(
                  color: colors.surfaceElevated,
                  borderRadius: BorderRadius.circular(NexoSizes.radiusList),
                ),
                child: SingleChildScrollView(
                  child: SelectableText(
                    script,
                    style: NexoTypography.label.copyWith(
                      color: colors.textPrimary,
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
              ),
              const SizedBox(height: NexoSizes.gap),
              Text(
                l10n.bankEmailKeyOnce,
                style: NexoTypography.label.copyWith(color: colors.warning),
              ),
              const SizedBox(height: NexoSizes.gap * 1.5),
              NexoPrimaryButton(
                label: l10n.bankEmailCopy,
                icon: Icons.copy_rounded,
                onPressed: () => _copy(script),
              ),
            ] else
              NexoPrimaryButton(
                label: status.hasKey
                    ? l10n.bankEmailGenerateAgain
                    : l10n.bankEmailGenerate,
                icon: Icons.code_rounded,
                loading: _busy,
                onPressed: () => _generate(replacing: status.hasKey),
              ),
            if (status.hasKey) ...<Widget>[
              const SizedBox(height: NexoSizes.gap * 1.5),
              NexoSecondaryButton(
                label: l10n.bankEmailRevoke,
                icon: Icons.link_off_rounded,
                onPressed: _revoke,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
