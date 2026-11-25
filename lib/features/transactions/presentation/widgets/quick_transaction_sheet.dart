import 'package:feather_icons/feather_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/domain/entities/manual_transaction_draft.dart';
import 'package:nexo/features/transactions/domain/entities/transaction_category.dart';
import 'package:nexo/features/transactions/presentation/helpers/bank_identity.dart';
import 'package:nexo/features/transactions/presentation/helpers/finance_helpers.dart';
import 'package:nexo/features/transactions/presentation/providers/finance/finance_provider.dart';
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
import 'package:nexo/shared/presentation/widgets/nexo_button.dart';
import 'package:nexo/shared/presentation/widgets/nexo_choice_pill.dart';

/// Abre el registro rápido (NEXO 2.0) desde el «+» de la barra.
Future<void> showQuickTransactionSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: context.colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(NexoSizes.radiusCard * 1.4),
        ),
      ),
      builder: (BuildContext context) => const QuickTransactionSheet(),
    );

/// Registrar un gasto o un ingreso en pocos toques: el valor con un teclado
/// propio, la categoría (o la automática por el comercio), la cuenta y una
/// descripción opcional. Hoy como fecha. Las transferencias y lo demás
/// (fecha, nota) están en «Más opciones», el formulario completo.
class QuickTransactionSheet extends ConsumerStatefulWidget {
  const QuickTransactionSheet({super.key});

  @override
  ConsumerState<QuickTransactionSheet> createState() =>
      _QuickTransactionSheetState();
}

class _QuickTransactionSheetState extends ConsumerState<QuickTransactionSheet> {
  /// Dígitos como máximo (hasta cien mil millones).
  static const int _maxDigits = 12;

  /// Categorías de gasto que se ofrecen primero; las demás siguen en «Más
  /// opciones».
  static const List<TransactionCategory> _expenseCategories =
      <TransactionCategory>[
        TransactionCategory.food,
        TransactionCategory.restaurants,
        TransactionCategory.transport,
        TransactionCategory.housing,
        TransactionCategory.utilities,
        TransactionCategory.health,
        TransactionCategory.shopping,
        TransactionCategory.entertainment,
      ];

  final TextEditingController _description = TextEditingController();

  /// La misma clave en cada intento: guardar dos veces no duplica.
  late final String _key = ref.read(uniqueKeyProvider)();
  String _digits = '';
  bool _income = false;
  TransactionCategory? _category;
  String? _accountId;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _description.dispose();
    super.dispose();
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

  void _setKind({required bool income}) => setState(() {
    _income = income;
    _category = null;
  });

  /// Cierra la hoja y abre [location] (el formulario completo o añadir
  /// una cuenta).
  void _closeAndOpen(String location) {
    final GoRouter router = GoRouter.of(context);
    Navigator.of(context).pop();
    router.push<void>(location);
  }

  void _moreOptions() => _closeAndOpen(const TransactionNewRoute().location);

  void _addAccount() => _closeAndOpen(const AccountNewRoute().location);

  Future<void> _save({required String accountId}) async {
    final AppLocalizations l10n = context.l10n;
    final DateTime now = ref.read(clockProvider)();
    setState(() {
      _busy = true;
      _error = null;
    });
    final Result<void> result = await ref
        .read(financeControllerProvider.notifier)
        .addTransaction(
          draft: ManualTransactionDraft(
            accountId: accountId,
            isIncome: _income,
            amount: _amount,
            occurredOn: DateTime(now.year, now.month, now.day),
            description: _description.text.trim(),
            category: _category,
            note: '',
          ),
          idempotencyKey: _key,
        );
    if (!mounted) return;
    switch (result) {
      case Ok<void>():
        final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
        Navigator.of(context).pop();
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              _income
                  ? l10n.transactionIncomeSaved
                  : l10n.transactionExpenseSaved,
            ),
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
    final EdgeInsets insets = MediaQuery.viewInsetsOf(context);
    if (accounts.isEmpty) {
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
              style: NexoTypography.cardTitle.copyWith(
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: NexoSizes.gap),
            Text(
              l10n.transactionNeedsAccountMessage,
              textAlign: TextAlign.center,
              style: NexoTypography.text.copyWith(color: colors.textSecondary),
            ),
            const SizedBox(height: NexoSizes.blockGap),
            NexoPrimaryButton(label: l10n.accountAdd, onPressed: _addAccount),
          ],
        ),
      );
    }
    final String accountId =
        accounts.any((FinancialAccount a) => a.id == _accountId)
        ? _accountId!
        : accounts.first.id;
    final List<TransactionCategory?> categories = <TransactionCategory?>[
      null,
      ...(_income
          ? TransactionCategory.forIncome(income: true)
          : _expenseCategories),
    ];
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        NexoSizes.gutter,
        0,
        NexoSizes.gutter,
        NexoSizes.blockGap + insets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: _KindToggle(
                  income: _income,
                  onChanged: (bool income) => _setKind(income: income),
                ),
              ),
              const SizedBox(width: NexoSizes.gap),
              TextButton(
                onPressed: _moreOptions,
                child: Text(l10n.quickMoreOptions),
              ),
            ],
          ),
          const SizedBox(height: NexoSizes.blockGap),
          Semantics(
            liveRegion: true,
            label: l10n.transactionAmountLabel,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                formatMoney(
                  money: _amount,
                  locale: l10n.localeName,
                  showDecimals: false,
                ),
                style: NexoTypography.amountHero.copyWith(
                  color: _digits.isEmpty
                      ? colors.textSecondary
                      : colors.textPrimary,
                ),
              ),
            ),
          ),
          const SizedBox(height: NexoSizes.blockGap),
          NexoChoiceRow(
            children: <Widget>[
              for (final TransactionCategory? c in categories)
                NexoChoicePill(
                  label: c == null
                      ? l10n.quickCategoryAuto
                      : categoryLabel(l10n, c),
                  icon: categoryIcon(c),
                  selected: c == _category,
                  onTap: () => setState(() => _category = c),
                ),
            ],
          ),
          if (accounts.length > 1) ...<Widget>[
            const SizedBox(height: NexoSizes.gap),
            NexoChoiceRow(
              children: <Widget>[
                for (final FinancialAccount a in accounts)
                  NexoChoicePill(
                    label: a.name,
                    leading: BankMark(
                      identity: accountIdentity(account: a, colors: colors),
                      size: 22,
                    ),
                    selected: a.id == accountId,
                    onTap: () => setState(() => _accountId = a.id),
                  ),
              ],
            ),
          ],
          const SizedBox(height: NexoSizes.gap),
          TextField(
            controller: _description,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: l10n.quickDescriptionHint,
              isDense: true,
            ),
          ),
          const SizedBox(height: NexoSizes.gap),
          _Keypad(onKey: _type, onErase: _erase),
          if (_error case final String error) ...<Widget>[
            const SizedBox(height: NexoSizes.gap),
            Text(
              error,
              textAlign: TextAlign.center,
              style: NexoTypography.label.copyWith(color: colors.error),
            ),
          ],
          const SizedBox(height: NexoSizes.gap),
          NexoPrimaryButton(
            label: _income
                ? l10n.transactionSaveIncome
                : l10n.transactionSaveExpense,
            loading: _busy,
            onPressed: _digits.isEmpty || _busy
                ? null
                : () => _save(accountId: accountId),
          ),
        ],
      ),
    );
  }
}

/// Gasto o ingreso, como un control segmentado.
class _KindToggle extends StatelessWidget {
  const _KindToggle({required this.income, required this.onChanged});

  final bool income;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    Widget segment(String label, {required bool value}) {
      final bool selected = value == income;
      return Expanded(
        child: Semantics(
          selected: selected,
          button: true,
          child: Material(
            color: selected ? colors.surfaceElevated : Colors.transparent,
            borderRadius: BorderRadius.circular(NexoSizes.radiusAvatar - 4),
            child: InkWell(
              onTap: () => onChanged(value),
              borderRadius: BorderRadius.circular(NexoSizes.radiusAvatar - 4),
              child: Center(
                child: Text(
                  label,
                  style: NexoTypography.button.copyWith(
                    fontSize: 14,
                    color: selected ? colors.textPrimary : colors.textSecondary,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      height: 46,
      padding: const EdgeInsets.all(NexoSizes.tight),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(NexoSizes.radiusAvatar),
      ),
      child: Row(
        children: <Widget>[
          segment(l10n.transactionKindExpense, value: false),
          segment(l10n.transactionKindIncome, value: true),
        ],
      ),
    );
  }
}

/// Teclado numérico del valor: 1-9, «000», 0 y borrar.
class _Keypad extends StatelessWidget {
  const _Keypad({required this.onKey, required this.onErase});

  final ValueChanged<String> onKey;
  final VoidCallback onErase;

  static const List<List<String>> _rows = <List<String>>[
    <String>['1', '2', '3'],
    <String>['4', '5', '6'],
    <String>['7', '8', '9'],
    <String>['000', '0', ''],
  ];

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    final TextStyle style = NexoTypography.pinDigit.copyWith(
      color: colors.textPrimary,
      fontSize: 24,
    );
    return Column(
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
                            FeatherIcons.delete,
                            color: colors.textPrimary,
                          ),
                          constraints: const BoxConstraints(minHeight: 52),
                        )
                      : InkWell(
                          onTap: () => onKey(key),
                          borderRadius: BorderRadius.circular(
                            NexoSizes.radiusList,
                          ),
                          child: SizedBox(
                            height: 52,
                            child: Center(child: Text(key, style: style)),
                          ),
                        ),
                ),
            ],
          ),
      ],
    );
  }
}
