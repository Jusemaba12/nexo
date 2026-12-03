import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nexo/features/auth/domain/services/pin_rules.dart';
import 'package:nexo/features/auth/presentation/providers/app_lock/app_lock_provider.dart';
import 'package:nexo/features/auth/presentation/providers/app_lock/app_lock_state.dart';
import 'package:nexo/features/auth/presentation/screens/lock_screen.dart';
import 'package:nexo/shared/application/services/clock.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/widgets/nexo_status_views.dart';

/// Envuelve toda la app (`MaterialApp.builder`):
///
/// - Con PIN, la app queda oculta tras [LockScreen] al abrirla y al volver
///   de segundo plano tras `relockAfter`.
/// - Mientras la app no está activa (selector de apps, diálogo de Face ID)
///   tapa las cifras con una portada.
///
/// La app sigue montada debajo (`Offstage`), así que al desbloquear se
/// vuelve a la misma pantalla.
class AppLockGate extends ConsumerStatefulWidget {
  const AppLockGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends ConsumerState<AppLockGate> {
  late final AppLifecycleListener _lifecycle;
  AppLifecycleState? _state = WidgetsBinding.instance.lifecycleState;
  DateTime? _hiddenAt;

  void _onShow() {
    final DateTime? hiddenAt = _hiddenAt;
    _hiddenAt = null;
    if (hiddenAt == null) return;
    if (shouldRelock(ref.read(clockProvider)().difference(hiddenAt))) {
      ref.read(appLockControllerProvider.notifier).lock();
    }
  }

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onStateChange: (AppLifecycleState state) =>
          setState(() => _state = state),
      onHide: () => _hiddenAt = ref.read(clockProvider)(),
      onShow: _onShow,
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<AppLockState> lock = ref.watch(appLockControllerProvider);
    final Widget? overlay = switch (lock) {
      AsyncData<AppLockState>(:final AppLockState value) =>
        value.locked ? const LockScreen() : null,
      AsyncError<AppLockState>() => _LockError(
        onRetry: () => ref.invalidate(appLockControllerProvider),
      ),
      // Mientras se lee el bloqueo no se enseña nada.
      AsyncLoading<AppLockState>() => const _PrivacyCover(),
    };
    final bool covered =
        _state != null && _state != AppLifecycleState.resumed && lock.hasValue;
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        TickerMode(
          enabled: overlay == null,
          child: Offstage(offstage: overlay != null, child: widget.child),
        ),
        // Navigator propio: MaterialApp.builder queda por encima del de la
        // app, y la pantalla del PIN abre hojas inferiores.
        if (overlay != null)
          HeroControllerScope.none(
            child: Navigator(
              pages: <Page<void>>[MaterialPage<void>(child: overlay)],
              onDidRemovePage: (Page<Object?> page) {},
            ),
          ),
        if (covered) const _PrivacyCover(),
      ],
    );
  }
}

/// Portada lisa con el nombre de la app.
class _PrivacyCover extends StatelessWidget {
  const _PrivacyCover();

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    // Material: la portada está fuera del navegador de la app y, sin él, el
    // texto no tendría estilo (subrayado amarillo de depuración).
    return Material(
      color: colors.background,
      child: Center(
        child: Text(
          context.l10n.appName,
          style: NexoTypography.greeting.copyWith(color: colors.textPrimary),
        ),
      ),
    );
  }
}

class _LockError extends StatelessWidget {
  const _LockError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(NexoSizes.gutter),
        child: NexoErrorView(
          message: context.l10n.lockLoadError,
          onRetry: onRetry,
        ),
      ),
    ),
  );
}
