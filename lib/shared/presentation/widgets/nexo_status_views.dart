import 'package:flutter/material.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/widgets/nexo_notices.dart';
import 'package:nexo/shared/presentation/widgets/nexo_skeleton.dart';

/// Mientras se cargan los datos (NEXO 3): el esqueleto con la forma de una
/// lista, arriba, nunca una rueda en el centro de la pantalla.
class NexoLoadingView extends StatelessWidget {
  const NexoLoadingView({super.key, this.rows = 4});

  final int rows;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: NexoSkeletonList(rows: rows),
  );
}

/// No se pudieron cargar los datos (NEXO 3): el error en línea arriba, con
/// «Reintentar». [message] explica qué pasó (por defecto, un error
/// genérico).
class NexoErrorView extends StatelessWidget {
  const NexoErrorView({super.key, this.message, this.onRetry});

  final String? message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: NexoInlineError(
      title: message ?? context.l10n.genericError,
      onRetry: onRetry,
    ),
  );
}
