import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nexo/features/transactions/application/use_cases/annotate_transaction_use_case.dart';
import 'package:nexo/features/transactions/domain/entities/account_share.dart';
import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/domain/entities/manual_transaction_draft.dart';
import 'package:nexo/features/transactions/domain/entities/transaction.dart';
import 'package:nexo/features/transactions/domain/entities/transaction_category.dart';
import 'package:nexo/features/transactions/domain/services/account_shares.dart';
import 'package:nexo/features/transactions/domain/services/budget_scope.dart';
import 'package:nexo/features/transactions/domain/services/confirmed_balance.dart';
import 'package:nexo/features/transactions/presentation/helpers/bank_identity.dart';
import 'package:nexo/features/transactions/presentation/helpers/finance_helpers.dart';
import 'package:nexo/features/transactions/presentation/providers/finance/finance_provider.dart';
import 'package:nexo/features/transactions/presentation/widgets/account_split_sheet.dart';
import 'package:nexo/features/transactions/presentation/widgets/bank_mark.dart';
import 'package:nexo/shared/application/services/clock.dart';
import 'package:nexo/shared/application/services/unique_key.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/domain/failures/failure.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/helpers/money_format.dart';
import 'package:nexo/shared/presentation/navigation/routes.dart';
import 'package:nexo/shared/presentation/widgets/digit_keys.dart';
import 'package:nexo/shared/presentation/widgets/nexo_bottom_sheet.dart';
import 'package:nexo/shared/presentation/widgets/nexo_button.dart';
import 'package:nexo/shared/presentation/widgets/nexo_grouped_list.dart';
import 'package:nexo/shared/presentation/widgets/nexo_segmented.dart';
import 'package:nexo/shared/presentation/widgets/nexo_text_edit_sheet.dart';

/// Abre el registro (NEXO 3) desde el «+» de la barra o desde donde haga
/// falta registrar a mano. Con [editing], la misma hoja corrige ese
/// movimiento (ADR-022).
Future<void> showQuickTransactionSheet(
  BuildContext context, {
  Transaction? editing,
}) => showModalBottomSheet<void>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  backgroundColor: context.colors.surface,
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
  ),
  builder: (BuildContext context) => QuickTransactionSheet(editing: editing),
);

/// Qué se registra.
enum QuickKind { expense, income, transfer }

/// Registro unificado (NEXO 3): gasto, ingreso o transferencia en la misma
/// hoja. Arriba el tipo y el valor grande; debajo una lista con la
/// categoría (o la automática por el comercio), la cuenta (desde y hacia en
/// una transferencia), la descripción y la fecha con «+ Nota», cada fila
/// abre su selector; luego el teclado propio y el botón de guardar. Al
/// registrar, «Dividir» reparte el valor entre varias cuentas de origen
/// (ADR-026).
///
/// La cuenta de origen propuesta es la de presupuesto mensual
/// ([defaultSourceAccount]). Con [editing] no se elige el tipo ni la
/// categoría (esta se cambia en el detalle): se corrigen valor, cuenta,
/// descripción y fecha; si llegó del banco, solo la cuenta.
class QuickTransactionSheet extends ConsumerStatefulWidget {
  const QuickTransactionSheet({super.key, this.editing});

  final Transaction? editing;

  @override
  ConsumerState<QuickTransactionSheet> createState() =>
      _QuickTransactionSheetState();
}

class _QuickTransactionSheetState extends ConsumerState<QuickTransactionSheet> {
  /// Dígitos como máximo (hasta cien mil millones).
  static const int _maxDigits = 12;
  static const int _descriptionMaxLength = 120;

  /// La misma clave en cada intento: guardar dos veces no duplica.
  late final String _key = ref.read(uniqueKeyProvider)();
  late DateTime _day = _today;
  QuickKind _kind = QuickKind.expense;
  String _digits = '';
  TransactionCategory? _category;
  String? _accountId;
  String? _toAccountId;

  /// Reparto entre cuentas de origen; nulo, todo sale de una.
  List<AccountShare>? _shares;
  String _description = '';
  String _note = '';
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final Transaction? t = widget.editing;
    if (t == null) return;
    _kind = t.type == TransactionType.income
        ? QuickKind.income
        : QuickKind.expense;
    _digits = (t.amount.minor ~/ t.amount.currency.minorUnits).toString();
    _accountId = t.accountId;
    _description = t.description;
    _day = t.occurredOn;
  }

  /// Valor, descripción y fecha se pueden cambiar (nuevo o registrado a
  /// mano); lo del banco solo cambia de cuenta.
  bool get _detailsEditable => widget.editing?.canEditDetails ?? true;

  DateTime get _today {
    final DateTime now = ref.read(clockProvider)();
    return DateTime(now.year, now.month, now.day);
  }

  Money get _amount => Money.units(
    units: _digits.isEmpty ? 0 : int.parse(_digits),
    currency: Currency.cop,
  );

  void _type(String key) {
    final String next = (_digits + key).replaceFirst(RegExp('^0+'), '');
    if (next.length > _maxDigits) return;
    setState(() {
      _digits = next;
      _error = null;
    });
  }

  void _erase() {
    if (_digits.isEmpty) return;
    setState(() => _digits = _digits.substring(0, _digits.length - 1));
  }

  void _setKind(QuickKind kind) => setState(() {
    _kind = kind;
    _category = null;
    _shares = null;
    _error = null;
  });

  void _addAccount() {
    final GoRouter router = GoRouter.of(context);
    Navigator.of(context).pop();
    router.push<void>(const AccountNewRoute().location);
  }

  Future<void> _pickCategory() async {
    final AppLocalizations l10n = context.l10n;
    final bool income = _kind == QuickKind.income;
    final ({TransactionCategory? value})? picked =
        await showNexoBottomSheet<({TransactionCategory? value})>(
          context: context,
          title: l10n.categoryChoose,
          child: Builder(
            builder: (BuildContext context) => NexoGroupedList(
              children: <Widget>[
                for (final TransactionCategory? c in <TransactionCategory?>[
                  null,
                  ...TransactionCategory.forIncome(income: income),
                ])
                  NexoListRow(
                    title: c == null
                        ? l10n.categoryAutomatic
                        : categoryLabel(l10n, c),
                    icon: categoryIcon(c),
                    showChevron: false,
                    trailing: c == _category
                        ? Icon(
                            LucideIcons.check,
                            size: 18,
                            color: context.colors.secondary,
                          )
                        : null,
                    onTap: () => Navigator.of(context).pop((value: c)),
                  ),
              ],
            ),
          ),
        );
    if (picked != null) setState(() => _category = picked.value);
  }

  Future<void> _split({
    required List<FinancialAccount> accounts,
    required FinancialAccount account,
    required FinancialAccount? destination,
  }) async {
    final AppLocalizations l10n = context.l10n;
    final List<AccountShare>? shares = await showAccountSplitSheet(
      context: context,
      title: l10n.splitAction,
      total: _amount,
      accounts: accounts,
      initial:
          _shares ??
          <AccountShare>[
            if (_amount.isPositive)
              AccountShare(accountId: account.id, amount: _amount),
          ],
      excluded: <String>{
        if (_kind == QuickKind.transfer && destination != null) destination.id,
      },
    );
    if (shares != null) {
      setState(() {
        _shares = shares;
        _error = null;
      });
    }
  }

  Future<void> _pickAccount({
    required List<FinancialAccount> accounts,
    required String? selected,
    required ValueChanged<String> onPicked,
  }) async {
    final AppLocalizations l10n = context.l10n;
    final String? picked = await showNexoBottomSheet<String>(
      context: context,
      title: l10n.quickChooseAccount,
      child: Builder(
        builder: (BuildContext context) => NexoGroupedList(
          children: <Widget>[
            for (final FinancialAccount a in accounts)
              _AccountOption(
                account: a,
                selected: a.id == selected,
                onTap: () => Navigator.of(context).pop(a.id),
              ),
          ],
        ),
      ),
    );
    if (picked != null) setState(() => onPicked(picked));
  }

  Future<void> _pickDay() async {
    final DateTime today = _today;
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _day,
      firstDate: DateTime(today.year - 5),
      lastDate: today,
    );
    if (picked != null) setState(() => _day = picked);
  }

  Future<void> _editText({
    required String title,
    required String label,
    required String initial,
    required int maxLength,
    required ValueChanged<String> onSaved,
  }) => showTextEditSheet(
    context: context,
    title: title,
    label: label,
    initialValue: initial,
    maxLength: maxLength,
    onSave: (String value) async {
      setState(() => onSaved(value.trim()));
      return null;
    },
  );

  Future<void> _save({required String accountId, String? toAccountId}) async {
    final AppLocalizations l10n = context.l10n;
    setState(() {
      _busy = true;
      _error = null;
    });
    final FinanceController finance = ref.read(
      financeControllerProvider.notifier,
    );
    final Transaction? editing = widget.editing;
    final Result<void> result = switch (_kind) {
      _ when editing != null => await finance.editTransaction(
        transaction: editing,
        accountId: accountId,
        amount: _amount,
        occurredOn: _day,
        description: _description,
      ),
      QuickKind.transfer when _shares != null =>
        await finance.addTransferFromMany(
          sources: _shares!,
          toAccountId: toAccountId!,
          occurredOn: _day,
          description: _description,
          note: _note,
          idempotencyKey: _key,
        ),
      QuickKind.transfer => await finance.addTransfer(
        fromAccountId: accountId,
        toAccountId: toAccountId!,
        amount: _amount,
        occurredOn: _day,
        description: _description,
        note: _note,
        idempotencyKey: _key,
      ),
      _ => await finance.addTransaction(
        draft: ManualTransactionDraft(
          accountId: accountId,
          isIncome: _kind == QuickKind.income,
          amount: _amount,
          occurredOn: _day,
          description: _description,
          category: _category,
          note: _note,
        ),
        idempotencyKey: _key,
        shares: _shares,
      ),
    };
    if (!mounted) return;
    switch (result) {
      case Ok<void>():
        final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
        Navigator.of(context).pop();
        messenger.showSnackBar(
          SnackBar(
            content: Text(switch (_kind) {
              _ when editing != null => l10n.transactionEdited,
              QuickKind.expense => l10n.transactionExpenseSaved,
              QuickKind.income => l10n.transactionIncomeSaved,
              QuickKind.transfer => l10n.transferSaved,
            }),
          ),
        );
      case Err<void>(:final Failure failure):
        setState(() {
          _busy = false;
          _error = financeFailureMessage(l10n, failure: failure);
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    final List<FinancialAccount> accounts =
        ref.watch(financeControllerProvider).value?.snapshot.accounts ??
        const <FinancialAccount>[];
    if (accounts.isEmpty) return _NeedsAccount(onAdd: _addAccount);
    final FinancialAccount account = accounts.firstWhere(
      (FinancialAccount a) => a.id == _accountId,
      orElse: () => defaultSourceAccount(accounts)!,
    );
    final bool editing = widget.editing != null;
    final bool details = _detailsEditable;
    final List<AccountShare>? shares = _shares;
    final Set<String> sourceIds = <String>{
      account.id,
      ...?shares?.map((AccountShare s) => s.accountId),
    };
    final List<FinancialAccount> destinations = accounts
        .where((FinancialAccount a) => !sourceIds.contains(a.id))
        .toList();
    // Dividir solo al registrar y con más de una cuenta; si el valor cambió
    // después de dividir, hay que volver a dividir.
    final bool splittable = !editing && accounts.length > 1;
    final bool splitMismatch =
        shares != null &&
        sharesTotal(shares, currency: _amount.currency) != _amount;
    final FinancialAccount? destination = destinations.isEmpty
        ? null
        : destinations.firstWhere(
            (FinancialAccount a) => a.id == _toAccountId,
            orElse: () => destinations.first,
          );
    final bool transfer = _kind == QuickKind.transfer;
    // Una fecha anterior al saldo confirmado de la cuenta no lo cambia
    // (ADR-023): se avisa en lugar de dejar que parezca que no descontó.
    final FinancialAccount? coveredBy =
        <FinancialAccount?>[
          account,
          if (transfer) destination,
        ].whereType<FinancialAccount>().where((FinancialAccount a) {
          final DateTime? confirmed = confirmedDay(a);
          return confirmed != null && _day.isBefore(confirmed);
        }).firstOrNull;
    final bool canSave =
        _digits.isNotEmpty &&
        !_busy &&
        !splitMismatch &&
        (!transfer || destination != null);
    Future<void> split() =>
        _split(accounts: accounts, account: account, destination: destination);
    final Widget? splitAction = splittable && shares == null
        ? TextButton(
            onPressed: _amount.isPositive ? split : null,
            child: Text(l10n.quickSplit),
          )
        : null;
    final TextStyle hint = NexoTypography.helper.copyWith(
      color: colors.textSecondary,
    );
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        NexoSizes.gutter,
        0,
        NexoSizes.gutter,
        NexoSizes.blockGap,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (editing)
            Semantics(
              header: true,
              child: Text(
                l10n.transactionEditTitle,
                textAlign: TextAlign.center,
                style: NexoTypography.cardTitle.copyWith(
                  color: colors.textPrimary,
                ),
              ),
            )
          else
            NexoSegmented<QuickKind>(
              segments: <NexoSegment<QuickKind>>[
                NexoSegment<QuickKind>(
                  value: QuickKind.expense,
                  label: l10n.transactionKindExpense,
                ),
                NexoSegment<QuickKind>(
                  value: QuickKind.income,
                  label: l10n.transactionKindIncome,
                ),
                NexoSegment<QuickKind>(
                  value: QuickKind.transfer,
                  label: l10n.transactionKindTransfer,
                ),
              ],
              selected: _kind,
              onChanged: _setKind,
            ),
          const SizedBox(height: NexoSizes.gap),
          _AmountDisplay(amount: _amount, empty: _digits.isEmpty),
          const SizedBox(height: NexoSizes.gap),
          _FieldGroup(
            children: <Widget>[
              if (transfer) ...<Widget>[
                _FieldRow(
                  label: l10n.transferFromLabel,
                  leading: shares == null ? _mark(account) : null,
                  value: shares == null
                      ? account.name
                      : l10n.splitAccounts(shares.length),
                  action: splitAction,
                  onTap: shares != null
                      ? split
                      : () => _pickAccount(
                          accounts: accounts,
                          selected: account.id,
                          onPicked: (String id) => _accountId = id,
                        ),
                ),
                _FieldRow(
                  label: l10n.transferToLabel,
                  leading: destination == null ? null : _mark(destination),
                  value: destination?.name ?? l10n.quickTransferNeedsAccount,
                  muted: destination == null,
                  onTap: destination == null
                      ? _addAccount
                      : () => _pickAccount(
                          accounts: destinations,
                          selected: destination.id,
                          onPicked: (String id) => _toAccountId = id,
                        ),
                ),
              ] else ...<Widget>[
                if (!editing)
                  _FieldRow(
                    label: l10n.transactionCategoryLabel,
                    value: _category == null
                        ? l10n.quickCategoryAuto
                        : categoryLabel(l10n, _category!),
                    onTap: _pickCategory,
                  ),
                _FieldRow(
                  label: _kind == QuickKind.income
                      ? l10n.transactionIncomeAccountLabel
                      : l10n.transactionSourceAccountLabel,
                  leading: shares == null ? _mark(account) : null,
                  value: shares == null
                      ? account.name
                      : l10n.splitAccounts(shares.length),
                  action: splitAction,
                  onTap: shares != null
                      ? split
                      : accounts.length < 2
                      ? null
                      : () => _pickAccount(
                          accounts: accounts,
                          selected: account.id,
                          onPicked: (String id) => _accountId = id,
                        ),
                ),
              ],
              _FieldRow(
                label: l10n.transactionDescriptionLabel,
                value: _description.isEmpty ? l10n.quickOptional : _description,
                muted: _description.isEmpty,
                onTap: !details
                    ? null
                    : () => _editText(
                        title: l10n.transactionDescriptionLabel,
                        label: switch (_kind) {
                          QuickKind.expense =>
                            l10n.transactionDescriptionExpenseHint,
                          QuickKind.income =>
                            l10n.transactionDescriptionIncomeHint,
                          QuickKind.transfer => l10n.transferDescriptionHint,
                        },
                        initial: _description,
                        maxLength: _descriptionMaxLength,
                        onSaved: (String value) => _description = value,
                      ),
              ),
              _FieldRow(
                label: l10n.transactionDateLabel,
                value: dayLabel(l10n, day: _day, today: _today),
                onTap: details ? _pickDay : null,
                action: _note.isEmpty && !editing
                    ? TextButton(
                        onPressed: _addNote,
                        child: Text(l10n.quickAddNote),
                      )
                    : null,
              ),
              if (_note.isNotEmpty)
                _FieldRow(
                  label: l10n.quickNoteTitle,
                  value: _note,
                  onTap: _addNote,
                ),
            ],
          ),
          if (splitMismatch) ...<Widget>[
            const SizedBox(height: NexoSizes.small),
            Text(
              l10n.quickSplitMismatch,
              style: hint.copyWith(color: colors.warning),
            ),
          ],
          if (coveredBy != null) ...<Widget>[
            const SizedBox(height: NexoSizes.small),
            Text(
              l10n.transactionBeforeConfirmed(
                coveredBy.name,
                DateFormat(
                  'd MMM',
                  l10n.localeName,
                ).format(confirmedDay(coveredBy)!),
              ),
              style: hint.copyWith(color: colors.warning),
            ),
          ],
          const SizedBox(height: NexoSizes.small),
          if (details)
            _Keypad(onKey: _type, onErase: _erase)
          else
            Padding(
              padding: const EdgeInsets.symmetric(vertical: NexoSizes.small),
              child: Text(
                l10n.transactionBankLocked,
                textAlign: TextAlign.center,
                style: hint,
              ),
            ),
          if (_error case final String error) ...<Widget>[
            const SizedBox(height: NexoSizes.small),
            Semantics(
              liveRegion: true,
              child: Text(
                error,
                textAlign: TextAlign.center,
                style: hint.copyWith(color: colors.error),
              ),
            ),
          ],
          const SizedBox(height: NexoSizes.gap),
          NexoPrimaryButton(
            label: switch (_kind) {
              _ when editing => l10n.transactionEditSave,
              QuickKind.expense => l10n.transactionSaveExpense,
              QuickKind.income => l10n.transactionSaveIncome,
              QuickKind.transfer => l10n.transferSave,
            },
            loading: _busy,
            onPressed: canSave
                ? () =>
                      _save(accountId: account.id, toAccountId: destination?.id)
                : null,
          ),
        ],
      ),
    );
  }

  void _addNote() {
    final AppLocalizations l10n = context.l10n;
    _editText(
      title: l10n.quickNoteTitle,
      label: l10n.transactionNoteLabel,
      initial: _note,
      maxLength: AnnotateTransactionUseCase.maxNoteLength,
      onSaved: (String value) => _note = value,
    );
  }

  Widget _mark(FinancialAccount account) => BankMark(
    identity: accountIdentity(account: account, colors: context.colors),
    size: 20,
  );
}

/// Sin cuentas no se puede registrar: lo dice y ofrece añadir una.
class _NeedsAccount extends StatelessWidget {
  const _NeedsAccount({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        NexoSizes.gutter,
        0,
        NexoSizes.gutter,
        NexoSizes.blockGap * 2,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            l10n.transactionNeedsAccountTitle,
            textAlign: TextAlign.center,
            style: NexoTypography.cardTitle.copyWith(color: colors.textPrimary),
          ),
          const SizedBox(height: NexoSizes.gap),
          Text(
            l10n.transactionNeedsAccountMessage,
            textAlign: TextAlign.center,
            style: NexoTypography.text.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: NexoSizes.blockGap),
          NexoPrimaryButton(label: l10n.accountAdd, onPressed: onAdd),
        ],
      ),
    );
  }
}

/// El valor grande con un cursor lavanda y la moneda debajo.
class _AmountDisplay extends StatelessWidget {
  const _AmountDisplay({required this.amount, required this.empty});

  final Money amount;
  final bool empty;

  static const double _size = 52;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    final TextStyle style = NexoTypography.amountHero.copyWith(
      fontSize: _size,
      letterSpacing: -1.6,
      color: empty ? colors.textSecondary : colors.textPrimary,
    );
    return Column(
      children: <Widget>[
        Semantics(
          liveRegion: true,
          label: l10n.transactionAmountLabel,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text.rich(
              TextSpan(
                children: <InlineSpan>[
                  TextSpan(
                    text: formatMoney(
                      money: amount,
                      locale: l10n.localeName,
                      showDecimals: false,
                    ),
                  ),
                  TextSpan(
                    text: '|',
                    semanticsLabel: '',
                    // Más pequeño que la cifra para no sobresalir de ella.
                    style: TextStyle(
                      color: colors.avatarBackground,
                      fontSize: _size * 0.8,
                      fontWeight: FontWeight.w300,
                    ),
                  ),
                ],
              ),
              style: style,
            ),
          ),
        ),
        Text(
          l10n.quickCurrencyCop,
          style: NexoTypography.label.copyWith(
            fontWeight: FontWeight.w400,
            color: colors.textSecondary,
          ),
        ),
      ],
    );
  }
}

/// Lista de campos sobre la superficie de control, con separadores que
/// empiezan después de la etiqueta.
class _FieldGroup extends StatelessWidget {
  const _FieldGroup({required this.children});

  final List<Widget> children;

  static const double _radius = 18;

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    return Material(
      color: colors.surfaceElevated,
      clipBehavior: Clip.antiAlias,
      borderRadius: BorderRadius.circular(_radius),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (final (int i, Widget child) in children.indexed) ...<Widget>[
            if (i > 0)
              Divider(
                height: 1,
                thickness: 1,
                indent: _FieldRow.labelWidth + 26,
                color: colors.controlSelected,
              ),
            child,
          ],
        ],
      ),
    );
  }
}

/// Un campo de la hoja: etiqueta a la izquierda, valor (con la marca del
/// banco si es una cuenta) y la flecha; [action] va en lugar de la flecha
/// (por ejemplo «+ Nota»). Sin [onTap] no se puede cambiar.
class _FieldRow extends StatelessWidget {
  const _FieldRow({
    required this.label,
    required this.value,
    required this.onTap,
    this.leading,
    this.action,
    this.muted = false,
  });

  final String label;
  final String value;
  final VoidCallback? onTap;
  final Widget? leading;
  final Widget? action;
  final bool muted;

  static const double labelWidth = 84;

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    return Semantics(
      button: onTap != null,
      label: label,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 46),
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: 14, end: 8),
            child: Row(
              children: <Widget>[
                SizedBox(
                  width: labelWidth,
                  child: Text(
                    label,
                    style: NexoTypography.helper.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(width: NexoSizes.gap),
                if (leading case final Widget leading?) ...<Widget>[
                  leading,
                  const SizedBox(width: NexoSizes.small),
                ],
                Expanded(
                  child: Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: NexoTypography.listRow.copyWith(
                      fontWeight: muted ? FontWeight.w400 : FontWeight.w600,
                      color: muted ? colors.textSecondary : colors.textPrimary,
                    ),
                  ),
                ),
                if (action case final Widget action?)
                  action
                else if (onTap != null)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 6),
                    child: Icon(
                      LucideIcons.chevronRight,
                      size: NexoSizes.iconSmall,
                      color: colors.textSecondary,
                    ),
                  )
                else
                  const SizedBox(width: 22),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Una cuenta en el selector: su marca, el nombre y el banco, y un visto si
/// es la elegida.
class _AccountOption extends StatelessWidget {
  const _AccountOption({
    required this.account,
    required this.selected,
    required this.onTap,
  });

  final FinancialAccount account;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: NexoSizes.cardPadding,
          vertical: NexoSizes.gap,
        ),
        child: Row(
          children: <Widget>[
            BankMark(
              identity: accountIdentity(account: account, colors: colors),
              size: NexoIconBox.size,
            ),
            const SizedBox(width: NexoSizes.gap),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    account.name,
                    style: NexoTypography.listRow.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                  ),
                  Text(
                    accountKindLabel(l10n, account.kind),
                    style: NexoTypography.helper.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (selected)
              Icon(LucideIcons.check, size: 18, color: colors.secondary),
          ],
        ),
      ),
    );
  }
}

/// Teclado numérico del valor: 1-9, «000», 0 y borrar.
class _Keypad extends StatelessWidget {
  const _Keypad({required this.onKey, required this.onErase});

  final ValueChanged<String> onKey;
  final VoidCallback onErase;

  static const double _keyHeight = 50;

  static const List<List<String>> _rows = <List<String>>[
    <String>['1', '2', '3'],
    <String>['4', '5', '6'],
    <String>['7', '8', '9'],
    <String>['000', '0', ''],
  ];

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    final TextStyle style = NexoTypography.cardTitle.copyWith(
      fontSize: 24,
      color: colors.textPrimary,
    );
    return DigitKeys(
      onDigit: onKey,
      onDelete: onErase,
      child: Column(
        children: <Widget>[
          for (final List<String> row in _rows)
            Row(
              children: <Widget>[
                for (final String key in row)
                  Expanded(
                    child: key.isEmpty
                        ? IconButton(
                            tooltip: context.l10n.quickErase,
                            onPressed: onErase,
                            icon: Icon(
                              LucideIcons.delete,
                              color: colors.textPrimary,
                            ),
                            constraints: const BoxConstraints(
                              minHeight: _keyHeight,
                            ),
                          )
                        : InkWell(
                            onTap: () => onKey(key),
                            borderRadius: BorderRadius.circular(
                              NexoSizes.radiusList,
                            ),
                            child: SizedBox(
                              height: _keyHeight,
                              child: Center(
                                child: Text(
                                  key,
                                  style: key.length > 1
                                      ? style.copyWith(fontSize: 22)
                                      : style,
                                ),
                              ),
                            ),
                          ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
