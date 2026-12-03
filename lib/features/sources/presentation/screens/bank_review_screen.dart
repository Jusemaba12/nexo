import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nexo/features/sources/domain/entities/pending_bank_email.dart';
import 'package:nexo/features/sources/presentation/helpers/bank_email_helpers.dart';
import 'package:nexo/features/sources/presentation/providers/bank_email/bank_email_provider.dart';
import 'package:nexo/features/sources/presentation/providers/bank_email/bank_email_state.dart';
import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/presentation/helpers/finance_helpers.dart';
import 'package:nexo/features/transactions/presentation/providers/finance/finance_provider.dart';
import 'package:nexo/features/transactions/presentation/widgets/quick_transaction_sheet.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/domain/failures/failure.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/widgets/nexo_amount.dart';
import 'package:nexo/shared/presentation/widgets/nexo_app_bar.dart';
import 'package:nexo/shared/presentation/widgets/nexo_bottom_sheet.dart';
import 'package:nexo/shared/presentation/widgets/nexo_card.dart';
import 'package:nexo/shared/presentation/widgets/nexo_empty_state.dart';
import 'package:nexo/shared/presentation/widgets/nexo_screen_header.dart';
import 'package:nexo/shared/presentation/widgets/nexo_status_views.dart';

/// Correos del banco que no se volvieron movimiento solos: los entendidos
/// sin cuenta se asignan (NEXO aprende los dígitos) y el resto se registra a
/// mano o se ignora. Nada se descarta sin que el hogar lo decida (§12.1).
class BankReviewScreen extends ConsumerWidget {
  const BankReviewScreen({super.key});

  Future<void> _assign(
    BuildContext context,
    WidgetRef ref, {
    required PendingBankEmail email,
  }) async {
    final AppLocalizations l10n = context.l10n;
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final List<FinancialAccount> accounts =
        ref.read(financeControllerProvider).value?.snapshot.accounts ??
        const <FinancialAccount>[];
    final FinancialAccount? account =
        await showNexoBottomSheet<FinancialAccount>(
          context: context,
          title: l10n.bankReviewAssignTitle,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (email.digits case final String digits?)
                Text(
                  l10n.bankReviewAssignDigits(digits),
                  style: NexoTypography.listRow.copyWith(
                    color: context.colors.textSecondary,
                  ),
                ),
              for (final FinancialAccount a in accounts)
                Builder(
                  builder: (BuildContext context) => ListTile(
                    leading: Icon(accountIcon(a.kind)),
                    title: Text(a.name),
                    onTap: () => Navigator.of(context).pop(a),
                  ),
                ),
            ],
          ),
        );
    if (account == null || !context.mounted) return;
    final Result<void> result = await ref
        .read(bankEmailControllerProvider.notifier)
        .assign(email: email, accountId: account.id);
    messenger.showSnackBar(
      SnackBar(
        content: Text(switch (result) {
          Ok<void>() => l10n.bankReviewAssigned,
          Err<void>(:final Failure failure) => bankEmailFailureMessage(
            l10n,
            failure: failure,
          ),
        }),
      ),
    );
  }

  Future<void> _ignore(
    BuildContext context,
    WidgetRef ref, {
    required PendingBankEmail email,
  }) async {
    final AppLocalizations l10n = context.l10n;
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final Result<void> result = await ref
        .read(bankEmailControllerProvider.notifier)
        .ignore(email);
    messenger.showSnackBar(
      SnackBar(
        content: Text(switch (result) {
          Ok<void>() => l10n.bankReviewIgnored,
          Err<void>(:final Failure failure) => bankEmailFailureMessage(
            l10n,
            failure: failure,
          ),
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final AsyncValue<BankEmailState> state = ref.watch(
      bankEmailControllerProvider,
    );
    final Widget body = switch (state) {
      AsyncValue<BankEmailState>(:final BankEmailState value?)
          when value.pending.isEmpty =>
        ListView(
          padding: const EdgeInsets.symmetric(vertical: NexoSizes.blockGap),
          children: <Widget>[
            NexoEmptyState(
              icon: LucideIcons.mail,
              title: l10n.bankReviewEmptyTitle,
              message: l10n.bankReviewEmptyMessage,
            ),
          ],
        ),
      AsyncValue<BankEmailState>(:final BankEmailState value?) => ListView(
        padding: const EdgeInsets.symmetric(vertical: NexoSizes.blockGap),
        children: <Widget>[
          NexoScreenHeader(
            title: l10n.bankReviewTitle,
            subtitle: l10n.bankReviewSubtitle,
          ),
          for (final PendingBankEmail email in value.pending)
            Padding(
              padding: const EdgeInsets.only(top: NexoSizes.blockGap),
              child: _PendingCard(
                email: email,
                onAssign: () => _assign(context, ref, email: email),
                onIgnore: () => _ignore(context, ref, email: email),
              ),
            ),
        ],
      ),
      AsyncError<BankEmailState>() => Center(
        child: NexoErrorView(
          onRetry: () =>
              ref.read(bankEmailControllerProvider.notifier).refresh(),
        ),
      ),
      _ => const NexoLoadingView(),
    };
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: NexoSizes.gutter),
          child: Column(
            children: <Widget>[
              const SizedBox(height: NexoSizes.gap),
              NexoAppBar(
                leading: NexoHeaderButton(
                  icon: LucideIcons.arrowLeft,
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  onPressed: () => context.pop(),
                ),
                center: const SizedBox.shrink(),
              ),
              Expanded(child: body),
            ],
          ),
        ),
      ),
    );
  }
}

class _PendingCard extends StatelessWidget {
  const _PendingCard({
    required this.email,
    required this.onAssign,
    required this.onIgnore,
  });

  final PendingBankEmail email;
  final VoidCallback onAssign;
  final VoidCallback onIgnore;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    final String when = DateFormat(
      'd MMM, HH:mm',
      l10n.localeName,
    ).format(email.receivedAt.toLocal());
    return NexoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  email.description ?? l10n.bankReviewUnreadable,
                  style: NexoTypography.listRow.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
              ),
              if (email.amount case final Money amount?)
                NexoAmount(
                  money: email.incoming ?? false ? amount : -amount,
                  size: NexoAmountSize.list,
                  signed: true,
                  showDecimals: false,
                ),
            ],
          ),
          const SizedBox(height: NexoSizes.tight),
          Text(
            email.canAssign
                ? l10n.bankReviewNoAccount(when)
                : l10n.bankReviewUnreadableHelp(when),
            style: NexoTypography.label.copyWith(color: colors.textSecondary),
          ),
          if (email.sentence.isNotEmpty) ...<Widget>[
            const SizedBox(height: NexoSizes.gap),
            Text(
              email.sentence,
              style: NexoTypography.label.copyWith(color: colors.textSecondary),
            ),
          ],
          const SizedBox(height: NexoSizes.gap),
          Wrap(
            spacing: NexoSizes.gap,
            children: <Widget>[
              if (email.canAssign)
                TextButton.icon(
                  onPressed: onAssign,
                  icon: const Icon(LucideIcons.wallet, size: 18),
                  label: Text(l10n.bankReviewAssign),
                )
              else
                TextButton.icon(
                  onPressed: () => showQuickTransactionSheet(context),
                  icon: const Icon(LucideIcons.pencil, size: 18),
                  label: Text(l10n.bankReviewRecordManually),
                ),
              TextButton(
                onPressed: onIgnore,
                child: Text(l10n.bankReviewIgnore),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
