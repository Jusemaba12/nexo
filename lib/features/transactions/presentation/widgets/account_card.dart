import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:nexo/features/transactions/domain/entities/financial_account.dart';
import 'package:nexo/features/transactions/presentation/helpers/bank_identity.dart';
import 'package:nexo/features/transactions/presentation/helpers/finance_helpers.dart';
import 'package:nexo/features/transactions/presentation/widgets/bank_mark.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/domain/money.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/helpers/money_format.dart';
import 'package:nexo/shared/presentation/widgets/nexo_amount.dart';

/// Tarjeta de una cuenta con forma de tarjeta bancaria: fondo con el color
/// de su banco y ondas suaves, el saldo (en las de crédito, la deuda), los
/// últimos 4 dígitos, el cupo o el uso de la cuenta, el nombre y la marca
/// del banco. El texto va en el color de contraste del banco.
class AccountCard extends StatelessWidget {
  const AccountCard({super.key, required this.account, this.onTap});

  final FinancialAccount account;
  final VoidCallback? onTap;

  /// Ancho entre alto de la tarjeta.
  static const double aspectRatio = 1.55;

  static const double _minHeight = 205;

  /// Alto para un ancho dado; crece con el tamaño de letra del teléfono.
  static double heightFor(BuildContext context, {required double width}) {
    final double scale = MediaQuery.textScalerOf(context)
        .scale(1)
        .clamp(1.0, 1.6);
    return math.max(width / aspectRatio, _minHeight) * scale;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final BankIdentity identity = accountIdentity(
      account: account,
      colors: context.colors,
    );
    final Color ink = identity.onColor;
    final TextStyle light = NexoTypography.text.copyWith(
      color: ink,
      fontWeight: FontWeight.w400,
    );
    final TextStyle bold = NexoTypography.text.copyWith(
      color: ink,
      fontWeight: FontWeight.w700,
    );
    final String subtitle = <String>[
      if (account.institution.isNotEmpty) account.institution,
      accountKindLabel(l10n, account.kind),
    ].join(' · ');
    final String? digits = account.matchDigits.isEmpty
        ? null
        : account.matchDigits.first;
    final BorderRadius radius = BorderRadius.circular(NexoSizes.radiusCard);
    return Material(
      type: MaterialType.transparency,
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: radius,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              Color.lerp(identity.color, cardHighlightColor, 0.22)!,
              identity.color,
            ],
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: CustomPaint(
            painter: _WavesPainter(color: cardHighlightColor),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                NexoSizes.cardPadding + 2,
                NexoSizes.cardPadding,
                NexoSizes.cardPadding,
                NexoSizes.cardPadding,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              account.isCreditCard
                                  ? l10n.accountDebtLabel
                                  : l10n.accountCardBalance,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: light,
                            ),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: AlignmentDirectional.centerStart,
                              child: NexoAmount(
                                money: account.isCreditCard
                                    ? account.debt
                                    : account.balance,
                                showDecimals: false,
                                color: ink,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: NexoSizes.gap),
                      const _Chip(),
                    ],
                  ),
                  if (digits != null) _MaskedNumber(digits: digits, ink: ink),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: _Details(account: account, light: light, bold: bold),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: light,
                            ),
                            Text(
                              account.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: NexoTypography.cardTitle.copyWith(
                                color: ink,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: NexoSizes.gap),
                      // La marca va al revés (fondo claro, letra del color
                      // del banco) para verse sobre la tarjeta.
                      BankMark(
                        identity: BankIdentity(
                          name: identity.name,
                          color: ink,
                          onColor: identity.color,
                          mark: identity.mark,
                        ),
                        size: 38,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// «•••• •••• •••• 1234» con los últimos dígitos de la cuenta.
class _MaskedNumber extends StatelessWidget {
  const _MaskedNumber({required this.digits, required this.ink});

  final String digits;
  final Color ink;

  static const double _dot = 7;

  @override
  Widget build(BuildContext context) => Semantics(
    label: digits,
    excludeSemantics: true,
    child: Row(
      children: <Widget>[
        for (int group = 0; group < 3; group++) ...<Widget>[
          for (int i = 0; i < 4; i++)
            Container(
              width: _dot,
              height: _dot,
              margin: const EdgeInsetsDirectional.only(end: 4),
              decoration: BoxDecoration(color: ink, shape: BoxShape.circle),
            ),
          const SizedBox(width: NexoSizes.gap),
        ],
        Text(
          digits,
          style: NexoTypography.cardTitle.copyWith(
            color: ink,
            letterSpacing: 1.5,
            height: 1,
          ),
        ),
      ],
    ),
  );
}

/// Fila de datos como «Valid From / Valid Thru»: en las tarjetas de
/// crédito, cupo y disponible; en las demás, el uso (su categoría).
class _Details extends StatelessWidget {
  const _Details({
    required this.account,
    required this.light,
    required this.bold,
  });

  final FinancialAccount account;
  final TextStyle light;
  final TextStyle bold;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    String money(Money value) =>
        formatMoney(money: value, locale: l10n.localeName, showDecimals: false);
    final List<(String, String)> pairs = <(String, String)>[
      if (account.creditLimit case final Money limit?)
        (l10n.accountLimitLabel, money(limit)),
      if (account.availableCredit case final Money available?)
        (l10n.accountCardAvailable, money(available)),
      if (!account.isCreditCard)
        (l10n.accountCardUse, accountCategoryLabel(l10n, account: account)),
    ];
    return Text.rich(
      TextSpan(
        children: <InlineSpan>[
          for (int i = 0; i < pairs.length; i++) ...<InlineSpan>[
            if (i > 0) const TextSpan(text: '      '),
            TextSpan(text: '${pairs[i].$1} ', style: light),
            TextSpan(text: pairs[i].$2, style: bold),
          ],
        ],
      ),
      maxLines: 1,
    );
  }
}

/// Chip dorado de la tarjeta (decorativo).
class _Chip extends StatelessWidget {
  const _Chip();

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      width: 42,
      height: 32,
      child: CustomPaint(painter: _ChipPainter()),
    ),
  );
}

class _ChipPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final RRect body = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(6),
    );
    canvas.drawRRect(body, Paint()..color = cardChipColor);
    final Paint line = Paint()
      ..color = cardChipLineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final double w = size.width;
    final double h = size.height;
    // Contactos: dos columnas verticales y las líneas que salen a los lados.
    canvas
      ..drawLine(Offset(w * 0.36, 0), Offset(w * 0.36, h), line)
      ..drawLine(Offset(w * 0.64, 0), Offset(w * 0.64, h), line);
    for (final double y in <double>[0.33, 0.66]) {
      canvas
        ..drawLine(Offset(0, h * y), Offset(w * 0.36, h * y), line)
        ..drawLine(Offset(w * 0.64, h * y), Offset(w, h * y), line);
    }
    canvas.drawLine(Offset(w * 0.36, h * 0.5), Offset(w * 0.64, h * 0.5), line);
  }

  @override
  bool shouldRepaint(_ChipPainter oldDelegate) => false;
}

/// Ondas translúcidas del fondo, como las de la foto de referencia.
class _WavesPainter extends CustomPainter {
  _WavesPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    canvas.clipRRect(
      RRect.fromRectAndRadius(
        Offset.zero & size,
        const Radius.circular(NexoSizes.radiusCard),
      ),
    );
    // Franja clara que baja en curva desde arriba a la izquierda.
    final Path band = Path()
      ..moveTo(w * 0.12, 0)
      ..lineTo(w * 0.22, 0)
      ..cubicTo(w * 0.38, h * 0.3, w * 0.34, h * 0.75, w * 0.62, h)
      ..lineTo(0, h)
      ..lineTo(0, h * 0.55)
      ..cubicTo(w * 0.1, h * 0.62, w * 0.2, h * 0.5, w * 0.12, 0)
      ..close();
    canvas.drawPath(band, Paint()..color = color.withValues(alpha: 0.12));
    // Onda ancha que cruza la tarjeta.
    final Path wave = Path()
      ..moveTo(0, h * 0.62)
      ..cubicTo(w * 0.35, h * 0.95, w * 0.6, h * 0.2, w, h * 0.38)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(wave, Paint()..color = color.withValues(alpha: 0.07));
  }

  @override
  bool shouldRepaint(_WavesPainter oldDelegate) => oldDelegate.color != color;
}
