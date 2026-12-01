import 'package:feather_icons/feather_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/domain/entities/financial_snapshot.dart';
import 'package:nexo/features/transactions/presentation/widgets/account_actions.dart';
import 'package:nexo/features/transactions/presentation/widgets/account_card.dart';
import 'package:nexo/features/transactions/presentation/widgets/home_finance.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/navigation/routes.dart';
import 'package:nexo/shared/presentation/widgets/nexo_section_header.dart';

/// Inicio → «Cuentas»: el total del hogar (o el neto con tarjetas) y cada
/// cuenta en su tarjeta, en un carrusel que se desliza de lado, en el orden
/// de su categoría (presupuesto mensual, ahorros, lo demás). Tocar una
/// abre sus acciones.
class HomeAccounts extends ConsumerWidget {
  const HomeAccounts({super.key, required this.snapshot});

  /// Sus cuentas ya vienen ordenadas (`sortAccounts`).
  final FinancialSnapshot snapshot;

  static bool _showsTotal(List<FinancialAccount> accounts) =>
      accounts.length > 1 ||
      accounts.any((FinancialAccount a) => a.isCreditCard);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        NexoSectionHeader(
          title: l10n.homeAccountsTitle,
          trailing: TextButton.icon(
            onPressed: () => const AccountNewRoute().push<void>(context),
            icon: const Icon(FeatherIcons.plus, size: 18),
            label: Text(l10n.accountAdd),
          ),
        ),
        // Con una sola cuenta y sin tarjetas el total repetiría la cifra de
        // la tarjeta: solo se muestra cuando suma algo.
        if (_showsTotal(snapshot.accounts)) ...<Widget>[
          HomeBalanceCard(snapshot: snapshot),
          const SizedBox(height: NexoSizes.gap),
        ] else
          const SizedBox(height: NexoSizes.small),
        _AccountCarousel(
          accounts: snapshot.accounts,
          onTap: (FinancialAccount account) =>
              showAccountActions(context, ref, account: account),
        ),
      ],
    );
  }
}

/// Tarjetas una al lado de otra: se ve un borde de la siguiente, el
/// deslizamiento se detiene en cada una y los puntos de abajo marcan cuál
/// se ve. Se construyen todas (no es perezoso): son pocas cuentas.
class _AccountCarousel extends StatefulWidget {
  const _AccountCarousel({required this.accounts, required this.onTap});

  final List<FinancialAccount> accounts;
  final ValueChanged<FinancialAccount> onTap;

  @override
  State<_AccountCarousel> createState() => _AccountCarouselState();
}

class _AccountCarouselState extends State<_AccountCarousel> {
  /// Parte del ancho que ocupa cada tarjeta cuando hay más de una.
  static const double _cardFraction = 0.88;

  final ScrollController _controller = ScrollController();
  double _extent = 1;
  int _page = 0;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onScroll);
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    final int last = widget.accounts.length - 1;
    final int page = (_controller.offset / _extent).round().clamp(0, last);
    if (page != _page) setState(() => _page = page);
  }

  @override
  Widget build(BuildContext context) {
    final int count = widget.accounts.length;
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth;
        final double cardWidth = count == 1 ? width : width * _cardFraction;
        _extent = cardWidth + NexoSizes.gap;
        final double height = AccountCard.heightFor(context, width: cardWidth);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SizedBox(
              height: height,
              child: SingleChildScrollView(
                controller: _controller,
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                physics: _SnapPhysics(extent: _extent),
                child: Row(
                  children: <Widget>[
                    for (int i = 0; i < count; i++)
                      Padding(
                        padding: EdgeInsetsDirectional.only(
                          end: i == count - 1 ? 0 : NexoSizes.gap,
                        ),
                        child: SizedBox(
                          width: cardWidth,
                          height: height,
                          child: AccountCard(
                            account: widget.accounts[i],
                            onTap: () => widget.onTap(widget.accounts[i]),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (count > 1) ...<Widget>[
              const SizedBox(height: NexoSizes.gap * 1.2),
              _PageDots(count: count, current: _page),
            ],
          ],
        );
      },
    );
  }
}

/// Puntos bajo el carrusel: el de la tarjeta visible es una píldora.
class _PageDots extends StatelessWidget {
  const _PageDots({required this.count, required this.current});

  final int count;
  final int current;

  static const double _size = 7;

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    return ExcludeSemantics(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          for (int i = 0; i < count; i++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 2.5),
              width: i == current ? _size * 3 : _size,
              height: _size,
              decoration: BoxDecoration(
                color: i == current
                    ? colors.avatarBackground
                    : colors.surfaceElevated,
                borderRadius: BorderRadius.circular(_size),
              ),
            ),
        ],
      ),
    );
  }
}

/// Deslizamiento que se detiene al principio de cada tarjeta ([extent] =
/// ancho de una tarjeta más el espacio entre ellas).
class _SnapPhysics extends ScrollPhysics {
  const _SnapPhysics({required this.extent, super.parent});

  final double extent;

  @override
  _SnapPhysics applyTo(ScrollPhysics? ancestor) =>
      _SnapPhysics(extent: extent, parent: buildParent(ancestor));

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    final bool atStart =
        velocity <= 0 && position.pixels <= position.minScrollExtent;
    final bool atEnd =
        velocity >= 0 && position.pixels >= position.maxScrollExtent;
    if (atStart || atEnd) {
      return super.createBallisticSimulation(position, velocity);
    }
    final Tolerance tolerance = toleranceFor(position);
    double page = position.pixels / extent;
    if (velocity < -tolerance.velocity) {
      page -= 0.5;
    } else if (velocity > tolerance.velocity) {
      page += 0.5;
    }
    final double target = (page.roundToDouble() * extent).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    if ((target - position.pixels).abs() < tolerance.distance) return null;
    return ScrollSpringSimulation(
      spring,
      position.pixels,
      target,
      velocity,
      tolerance: tolerance,
    );
  }
}
