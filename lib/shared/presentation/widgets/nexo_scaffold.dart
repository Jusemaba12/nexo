import 'package:flutter/material.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';

/// Pantalla de NEXO: margen lateral de 25, bloques separados 20 y espacio
/// abajo para la barra flotante (el `Scaffold` de las pestañas usa
/// `extendBody`, así que su alto llega aquí en `MediaQuery.padding`).
///
/// [fill] ocupa el espacio que sobra bajo [children], centrado (estados
/// vacíos, de carga o de error). Con [onRefresh], deslizar hacia abajo
/// actualiza.
class NexoScaffold extends StatelessWidget {
  const NexoScaffold({
    super.key,
    this.header,
    this.children = const <Widget>[],
    this.fill,
    this.onRefresh,
  });

  final Widget? header;
  final List<Widget> children;
  final Widget? fill;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final EdgeInsets safe = MediaQuery.paddingOf(context);
    final List<Widget> blocks = <Widget>[?header, ...children];
    final Widget scroll = CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: <Widget>[
        SliverPadding(
          padding: EdgeInsets.fromLTRB(
            NexoSizes.gutter,
            safe.top + NexoSizes.gap,
            NexoSizes.gutter,
            fill == null ? safe.bottom + NexoSizes.blockGap : 0,
          ),
          sliver: SliverList.separated(
            itemCount: blocks.length,
            itemBuilder: (BuildContext context, int index) => blocks[index],
            separatorBuilder: (BuildContext context, int index) =>
                const SizedBox(height: NexoSizes.blockGap),
          ),
        ),
        if (fill case final Widget fill?)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                NexoSizes.gutter,
                NexoSizes.blockGap,
                NexoSizes.gutter,
                safe.bottom + NexoSizes.blockGap,
              ),
              child: Center(child: fill),
            ),
          ),
      ],
    );
    final Future<void> Function()? refresh = onRefresh;
    return Scaffold(
      body: refresh == null
          ? scroll
          : RefreshIndicator(
              edgeOffset: safe.top,
              onRefresh: refresh,
              child: scroll,
            ),
    );
  }
}
