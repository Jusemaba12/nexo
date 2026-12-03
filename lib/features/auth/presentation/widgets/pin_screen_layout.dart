import 'package:flutter/material.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/presentation/widgets/nexo_pin_pad.dart';

/// Armazón de las pantallas del PIN (NEXO 3): [child] ocupa todo el alto
/// (el teclado queda abajo), con [top] encima (por ejemplo, cerrar) y
/// [footer] debajo (por ejemplo, «¿Olvidaron el PIN?»). En pantallas bajas
/// o con texto grande se compacta y, si aún no cabe, se desplaza. El texto
/// crece hasta el 160 %: más allá los dígitos no caben en sus teclas.
class PinScreenLayout extends StatelessWidget {
  const PinScreenLayout({
    super.key,
    required this.child,
    this.top,
    this.footer,
  });

  final Widget child;
  final Widget? top;
  final Widget? footer;

  static const double _side = 40;

  @override
  Widget build(BuildContext context) {
    final bool compact = NexoPinPad.isCompact(context);
    final Widget? header = top;
    final Widget? bottom = footer;
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.6,
      child: Scaffold(
        body: SafeArea(
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) =>
                SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: IntrinsicHeight(
                      child: Column(
                        children: <Widget>[
                          ?header,
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.fromLTRB(
                                _side,
                                header != null || compact ? NexoSizes.gap : 64,
                                _side,
                                compact ? NexoSizes.small : NexoSizes.blockGap,
                              ),
                              child: child,
                            ),
                          ),
                          if (bottom != null)
                            Padding(
                              padding: EdgeInsets.only(
                                bottom: compact
                                    ? NexoSizes.small
                                    : NexoSizes.blockGap,
                              ),
                              child: bottom,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
          ),
        ),
      ),
    );
  }
}
