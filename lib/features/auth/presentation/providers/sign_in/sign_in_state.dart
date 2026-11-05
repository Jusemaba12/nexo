/// Paso del acceso por correo.
class SignInState {
  const SignInState({
    this.codeSent = false,
    this.loading = false,
    this.failed = false,
  });

  /// Ya se envió el código y se espera que lo escriban.
  final bool codeSent;
  final bool loading;

  /// El último envío o comprobación falló.
  final bool failed;

  SignInState copyWith({bool? codeSent, bool? loading, bool? failed}) =>
      SignInState(
        codeSent: codeSent ?? this.codeSent,
        loading: loading ?? this.loading,
        failed: failed ?? this.failed,
      );
}
