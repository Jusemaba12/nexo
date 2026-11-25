import 'package:feather_icons/feather_icons.dart';
import 'package:flutter/material.dart';
import 'package:nexo/features/auth/domain/entities/biometric_kind.dart';
import 'package:nexo/features/auth/domain/failures/lock_failures.dart';
import 'package:nexo/features/auth/domain/services/pin_rules.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/domain/failures/failure.dart';
import 'package:nexo/shared/presentation/helpers/failure_message.dart';
import 'package:nexo/shared/presentation/widgets/nexo_figma_icon.dart';

/// Nombre de la biometría como la llama cada sistema: Face ID y Touch ID en
/// iOS; rostro y huella en Android.
String biometricName(
  AppLocalizations l10n, {
  required BiometricKind kind,
  required TargetPlatform platform,
}) {
  final bool apple =
      platform == TargetPlatform.iOS || platform == TargetPlatform.macOS;
  return switch (kind) {
    BiometricKind.face => apple ? l10n.biometricFaceId : l10n.biometricFace,
    BiometricKind.fingerprint =>
      apple ? l10n.biometricTouchId : l10n.biometricFingerprint,
    BiometricKind.other => l10n.biometricOther,
  };
}

IconData biometricIcon(BiometricKind kind) => switch (kind) {
  BiometricKind.face => FeatherIcons.smile,
  BiometricKind.fingerprint || BiometricKind.other => FeatherIcons.unlock,
};

/// Tecla de la biometría en el teclado del PIN: el Face ID del Figma o, con
/// huella, el candado abierto de Feather.
Widget biometricPadIcon(BiometricKind kind) => switch (kind) {
  BiometricKind.face => const NexoFigmaIconView(
    icon: NexoFigmaIcon.faceId,
    size: NexoSizes.icon + NexoSizes.tight,
  ),
  BiometricKind.fingerprint ||
  BiometricKind.other => const Icon(FeatherIcons.unlock, size: NexoSizes.icon),
};

/// Mensaje para los fallos del bloqueo. [now] sirve para decir cuánto falta
/// cuando hay que esperar.
String lockFailureMessage(
  AppLocalizations l10n, {
  required Failure failure,
  required DateTime now,
}) => switch (failure) {
  WrongPinFailure(:final int remaining) => l10n.pinWrong(remaining),
  PinLockedFailure(:final DateTime until) => _waitMessage(
    l10n,
    wait: until.difference(now),
  ),
  InvalidPinFailure() => l10n.pinInvalid(pinLength),
  WeakPinFailure() => l10n.pinWeak,
  PinMismatchFailure() => l10n.pinMismatch,
  BiometricsCancelledFailure() => l10n.biometricsCancelled,
  BiometricsUnavailableFailure() => l10n.biometricsUnavailable,
  _ => failureMessage(
    l10n: l10n,
    failure: failure,
    fallback: l10n.genericError,
  ),
};

String _waitMessage(AppLocalizations l10n, {required Duration wait}) {
  final int seconds = wait.inSeconds < 1 ? 1 : wait.inSeconds;
  return seconds < 60
      ? l10n.pinWaitSeconds(seconds)
      : l10n.pinWaitMinutes((seconds / 60).ceil());
}
