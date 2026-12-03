import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nexo/features/sources/application/use_cases/statement_import_use_case.dart';
import 'package:nexo/features/sources/domain/entities/statement_preview.dart';
import 'package:nexo/features/sources/infrastructure/di/statement_providers.dart';
import 'package:nexo/features/sources/presentation/helpers/bank_email_helpers.dart';
import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/presentation/providers/finance/finance_provider.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/domain/failures/failure.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/helpers/money_format.dart';
import 'package:nexo/shared/presentation/widgets/nexo_amount.dart';
import 'package:nexo/shared/presentation/widgets/nexo_app_bar.dart';
import 'package:nexo/shared/presentation/widgets/nexo_button.dart';
import 'package:nexo/shared/presentation/widgets/nexo_card.dart';
import 'package:nexo/shared/presentation/widgets/nexo_screen_header.dart';

/// Importar el extracto en PDF de una cuenta (§12.2): el servidor lo lee,
/// aquí se ve la vista previa con su cuadre y solo se guarda si cuadra y el
/// hogar confirma.
class StatementImportScreen extends ConsumerStatefulWidget {
  const StatementImportScreen({super.key, required this.accountId});

  final String accountId;

  @override
  ConsumerState<StatementImportScreen> createState() =>
      _StatementImportScreenState();
}

class _StatementImportScreenState extends ConsumerState<StatementImportScreen> {
  StatementPreview? _preview;
  bool _busy = false;
  String? _error;

  Future<void> _pick() async {
    final AppLocalizations l10n = context.l10n;
    final Uint8List? pdf = await ref
        .read(statementFilePickerProvider)
        .pickPdf();
    if (pdf == null || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final Result<StatementPreview> result = await ref
        .read(statementImportUseCaseProvider)
        .preview(pdf);
    if (!mounted) return;
    setState(() {
      _busy = false;
      switch (result) {
        case Ok<StatementPreview>(:final StatementPreview value):
          _preview = value;
        case Err<StatementPreview>(:final Failure failure):
          _preview = null;
          _error = statementFailureMessage(l10n, failure: failure);
      }
    });
  }

  Future<void> _import(StatementPreview preview) async {
    final AppLocalizations l10n = context.l10n;
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    final Result<StatementImportResult> result = await ref
        .read(statementImportUseCaseProvider)
        .import(accountId: widget.accountId, preview: preview);
    if (!mounted) return;
    switch (result) {
      case Ok<StatementImportResult>(:final StatementImportResult value):
        await ref.read(financeControllerProvider.notifier).refresh();
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              l10n.statementImported(
                value.created,
                value.matched + value.repeated,
              ),
            ),
          ),
        );
        if (mounted) context.pop();
      case Err<StatementImportResult>(:final Failure failure):
        setState(() {
          _busy = false;
          _error = statementFailureMessage(l10n, failure: failure);
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    final bool available = ref
        .watch(statementImportUseCaseProvider)
        .isAvailable;
    final FinancialAccount? account = ref
        .watch(financeControllerProvider)
        .value
        ?.snapshot
        .accounts
        .where((FinancialAccount a) => a.id == widget.accountId)
        .firstOrNull;
    final StatementPreview? preview = _preview;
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
                icon: LucideIcons.arrowLeft,
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: () => context.pop(),
              ),
              center: const SizedBox.shrink(),
            ),
            const SizedBox(height: NexoSizes.blockGap),
            NexoScreenHeader(
              title: l10n.statementTitle,
              subtitle: account?.name,
            ),
            const SizedBox(height: NexoSizes.blockGap),
            if (!available)
              Text(l10n.statementUnavailable, style: help)
            else if (preview == null) ...<Widget>[
              Text(l10n.statementHelp, style: help),
              const SizedBox(height: NexoSizes.blockGap),
              NexoPrimaryButton(
                label: l10n.statementPick,
                icon: LucideIcons.upload,
                loading: _busy,
                onPressed: _pick,
              ),
            ] else
              ..._previewBlocks(context, preview: preview),
            if (_error case final String error?) ...<Widget>[
              const SizedBox(height: NexoSizes.gap * 1.5),
              Semantics(
                liveRegion: true,
                child: Text(
                  error,
                  style: NexoTypography.listRow.copyWith(color: colors.error),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _previewBlocks(
    BuildContext context, {
    required StatementPreview preview,
  }) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    String money(StatementPreview p, {required bool closing}) => formatMoney(
      money: closing ? p.closing : p.opening,
      locale: l10n.localeName,
    );
    final DateFormat day = DateFormat('d MMM', l10n.localeName);
    return <Widget>[
      NexoCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              l10n.statementPeriod(
                DateFormat('MMMM y', l10n.localeName).format(preview.periodEnd),
              ),
              style: NexoTypography.cardTitle.copyWith(
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: NexoSizes.gap),
            Row(
              children: <Widget>[
                Icon(
                  preview.balanced
                      ? LucideIcons.circleCheck
                      : LucideIcons.circleAlert,
                  color: preview.balanced ? colors.success : colors.error,
                ),
                const SizedBox(width: NexoSizes.gap),
                Expanded(
                  child: Text(
                    preview.balanced
                        ? l10n.statementBalanced(
                            money(preview, closing: false),
                            money(preview, closing: true),
                          )
                        : l10n.statementNotBalanced,
                    style: NexoTypography.listRow.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      const SizedBox(height: NexoSizes.blockGap),
      NexoCard(
        padding: EdgeInsets.zero,
        child: Column(
          children: <Widget>[
            for (final StatementMovement m in preview.movements)
              ListTile(
                title: Text(m.description),
                subtitle: Text(day.format(m.date)),
                trailing: NexoAmount(
                  money: m.signedAmount,
                  size: NexoAmountSize.list,
                  signed: true,
                ),
              ),
          ],
        ),
      ),
      if (preview.unknown.isNotEmpty) ...<Widget>[
        const SizedBox(height: NexoSizes.blockGap),
        Text(
          l10n.statementUnknown(preview.unknown.length),
          style: NexoTypography.listRow.copyWith(color: colors.warning),
        ),
        for (final String line in preview.unknown)
          Padding(
            padding: const EdgeInsets.only(top: NexoSizes.tight),
            child: Text(
              line,
              style: NexoTypography.label.copyWith(color: colors.textSecondary),
            ),
          ),
      ],
      const SizedBox(height: NexoSizes.blockGap),
      Text(
        l10n.statementDuplicatesHelp,
        style: NexoTypography.label.copyWith(color: colors.textSecondary),
      ),
      const SizedBox(height: NexoSizes.gap * 1.5),
      NexoPrimaryButton(
        label: l10n.statementImport(preview.movements.length),
        icon: LucideIcons.download,
        loading: _busy,
        onPressed: preview.balanced ? () => _import(preview) : null,
      ),
      const SizedBox(height: NexoSizes.gap * 1.5),
      NexoSecondaryButton(
        label: l10n.statementPickAnother,
        icon: LucideIcons.upload,
        onPressed: _busy ? null : _pick,
      ),
    ];
  }
}
