// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bank_email_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Correo del banco del hogar: estado del script y correos por revisar. Se
/// vuelve a leer cada vez que se leen las finanzas (al volver a la app, al
/// deslizar para actualizar y tras cada cambio). Los correos que esperaban
/// cuenta y cuyos dígitos ya están en una se asignan solos.

@ProviderFor(BankEmailController)
final bankEmailControllerProvider = BankEmailControllerProvider._();

/// Correo del banco del hogar: estado del script y correos por revisar. Se
/// vuelve a leer cada vez que se leen las finanzas (al volver a la app, al
/// deslizar para actualizar y tras cada cambio). Los correos que esperaban
/// cuenta y cuyos dígitos ya están en una se asignan solos.
final class BankEmailControllerProvider
    extends $AsyncNotifierProvider<BankEmailController, BankEmailState> {
  /// Correo del banco del hogar: estado del script y correos por revisar. Se
  /// vuelve a leer cada vez que se leen las finanzas (al volver a la app, al
  /// deslizar para actualizar y tras cada cambio). Los correos que esperaban
  /// cuenta y cuyos dígitos ya están en una se asignan solos.
  BankEmailControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'bankEmailControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$bankEmailControllerHash();

  @$internal
  @override
  BankEmailController create() => BankEmailController();
}

String _$bankEmailControllerHash() =>
    r'7938135e54dcf2c7454f3083ea9dc37c7f708c10';

/// Correo del banco del hogar: estado del script y correos por revisar. Se
/// vuelve a leer cada vez que se leen las finanzas (al volver a la app, al
/// deslizar para actualizar y tras cada cambio). Los correos que esperaban
/// cuenta y cuyos dígitos ya están en una se asignan solos.

abstract class _$BankEmailController extends $AsyncNotifier<BankEmailState> {
  FutureOr<BankEmailState> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<BankEmailState>, BankEmailState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<BankEmailState>, BankEmailState>,
              AsyncValue<BankEmailState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
