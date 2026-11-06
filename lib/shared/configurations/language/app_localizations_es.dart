// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appName => 'NEXO';

  @override
  String get tabHome => 'Inicio';

  @override
  String get tabActivity => 'Actividad';

  @override
  String get tabIntelligence => 'Inteligencia';

  @override
  String get tabGoals => 'Metas';

  @override
  String get tabSettings => 'Ajustes';

  @override
  String get openSettings => 'Abrir ajustes';

  @override
  String get profileAvatar => 'Perfil del hogar';

  @override
  String get homeGreeting => 'Hola';

  @override
  String get homeNoDataSubtitle => 'Aún no hay datos para resumir su mes';

  @override
  String get homeSummaryEmptyTitle => 'Su resumen financiero';

  @override
  String get homeSummaryEmptyMessage =>
      'Cuando registren el saldo inicial o llegue el primer movimiento del banco, aquí verán cuánto tienen, cuánto está comprometido y cuánto pueden gastar.';

  @override
  String get activityEmptyTitle => 'Todavía no hay movimientos';

  @override
  String get activityEmptyMessage =>
      'Los ingresos, gastos y transferencias aparecerán aquí cuando conecten el correo del banco o importen un extracto.';

  @override
  String get intelligenceEmptyTitle => 'NEXO necesita datos para ayudar';

  @override
  String get intelligenceEmptyMessage =>
      'Cuando haya movimientos, aquí encontrarán recomendaciones para aprobar, simulaciones de compra y el chat financiero. NEXO prepara; ustedes deciden.';

  @override
  String get goalsEmptyTitle => 'Sin metas por ahora';

  @override
  String get goalsEmptyMessage =>
      'Fondo de emergencias, viajes, vivienda, vehículo… Podrán crear metas y ver cuánto aportar cada mes para llegar a tiempo.';

  @override
  String get settingsPreferences => 'Preferencias';

  @override
  String get settingsAppearance => 'Apariencia';

  @override
  String get settingsUpcoming =>
      'Las cuentas del banco y las notificaciones aparecerán aquí a medida que se activen.';

  @override
  String get appearanceDark => 'Oscuro';

  @override
  String get appearanceLight => 'Claro';

  @override
  String get appearanceSystem => 'Como el teléfono';

  @override
  String get loading => 'Cargando';

  @override
  String get retry => 'Reintentar';

  @override
  String get genericError => 'Algo salió mal. Inténtenlo de nuevo.';

  @override
  String get saveError => 'No se pudo guardar.';

  @override
  String get errorNetwork =>
      'Sin conexión. Revisen su internet e inténtenlo de nuevo.';

  @override
  String get aiErrorDailyLimit =>
      'Hoy ya usaron NEXO Intelligence el máximo de veces. Mañana vuelve a estar disponible.';

  @override
  String get aiErrorRateLimited =>
      'Demasiadas consultas seguidas. Esperen un momento.';

  @override
  String get aiErrorBusy => 'La IA está saturada. Inténtenlo en unos minutos.';

  @override
  String get settingsSecurity => 'Seguridad';

  @override
  String get settingsPinLock => 'Bloqueo con PIN';

  @override
  String settingsPinLockOn(int length) {
    return 'PIN de $length dígitos. NEXO lo pide al abrirse y tras un minuto fuera.';
  }

  @override
  String settingsBiometricUnlock(String method) {
    return 'Desbloquear con $method';
  }

  @override
  String get settingsChangePin => 'Cambiar PIN';

  @override
  String get biometricFaceId => 'Face ID';

  @override
  String get biometricTouchId => 'Touch ID';

  @override
  String get biometricFace => 'rostro';

  @override
  String get biometricFingerprint => 'huella';

  @override
  String get biometricOther => 'huella o rostro';

  @override
  String get lockTitle => 'NEXO está bloqueado';

  @override
  String get lockSubtitle => 'Escriban su PIN para entrar';

  @override
  String lockUseBiometrics(String method) {
    return 'Usar $method';
  }

  @override
  String get lockBiometricReason => 'Desbloquear NEXO';

  @override
  String get lockBiometricEnableReason =>
      'Confirmen para usarlo al desbloquear NEXO';

  @override
  String get lockForgotPin => '¿Olvidaron el PIN?';

  @override
  String get lockForgotPinTitle => 'Si olvidan el PIN';

  @override
  String get lockForgotPinMessage =>
      'El PIN solo existe en este teléfono y NEXO no puede recuperarlo. Si lo olvidaron, desvinculen el teléfono: tendrán que entrar otra vez con un código en su correo y crear un PIN nuevo. Los datos del hogar no se pierden.';

  @override
  String get lockLoadError => 'No se pudo leer el bloqueo de este teléfono.';

  @override
  String pinDigits(int count, int total) {
    return '$count de $total dígitos';
  }

  @override
  String get pinDelete => 'Borrar';

  @override
  String pinWrong(int remaining) {
    String _temp0 = intl.Intl.pluralLogic(
      remaining,
      locale: localeName,
      other:
          'PIN incorrecto. Quedan $remaining intentos antes de tener que esperar.',
      one: 'PIN incorrecto. Queda 1 intento antes de tener que esperar.',
    );
    return '$_temp0';
  }

  @override
  String pinWaitSeconds(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Demasiados intentos. Esperen $seconds segundos.',
      one: 'Demasiados intentos. Esperen 1 segundo.',
    );
    return '$_temp0';
  }

  @override
  String pinWaitMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Demasiados intentos. Esperen $minutes minutos.',
      one: 'Demasiados intentos. Esperen 1 minuto.',
    );
    return '$_temp0';
  }

  @override
  String pinInvalid(int length) {
    return 'El PIN debe tener $length dígitos.';
  }

  @override
  String get pinWeak =>
      'Ese PIN es fácil de adivinar. Eviten los números repetidos o seguidos.';

  @override
  String get pinMismatch => 'Los PIN no coinciden. Escriban el nuevo otra vez.';

  @override
  String get biometricsCancelled => 'No se pudo comprobar. Usen el PIN.';

  @override
  String get biometricsUnavailable =>
      'Este teléfono no tiene huella ni rostro configurados.';

  @override
  String get pinChangeTitle => 'Cambiar PIN';

  @override
  String get pinStepCurrent => 'Escriban su PIN actual';

  @override
  String pinStepNew(int length) {
    return 'Escriban un PIN nuevo de $length dígitos';
  }

  @override
  String get pinStepConfirm => 'Repitan el PIN nuevo';

  @override
  String get pinChanged => 'PIN cambiado';

  @override
  String homeGreetingName(String name) {
    return 'Hola, $name';
  }

  @override
  String get signInTitle => 'Entrar a NEXO';

  @override
  String get signInSubtitle =>
      'Les enviaremos un código al correo. Cada miembro del hogar entra con el suyo.';

  @override
  String signInCodeSent(String email) {
    return 'Escriban el código que llegó a $email. Si no lo ven, revisen el correo no deseado.';
  }

  @override
  String get signInEmail => 'Correo';

  @override
  String get signInEmailInvalid => 'Escriban un correo válido.';

  @override
  String get signInCode => 'Código';

  @override
  String get signInCodeInvalid => 'El código tiene entre 6 y 10 dígitos.';

  @override
  String get signInSend => 'Enviar código';

  @override
  String get signInVerify => 'Entrar';

  @override
  String get signInSendError =>
      'No se pudo enviar el código. Revisen el correo y la conexión e inténtenlo de nuevo.';

  @override
  String get signInVerifyError =>
      'El código no es correcto o caducó. Revísenlo o pidan otro.';

  @override
  String get signInChangeEmail => 'Usar otro correo';

  @override
  String get signOut => 'Cerrar sesión';

  @override
  String get cancel => 'Cancelar';

  @override
  String get welcomeTitle => 'Bienvenidos a NEXO';

  @override
  String get welcomeIntro =>
      'Antes de empezar: con qué nombre los verá su hogar y cómo usa NEXO sus datos.';

  @override
  String get welcomeNameLabel => 'Su nombre';

  @override
  String get welcomeNameHint => 'Como los llama su pareja';

  @override
  String get welcomeNameRequired => 'Escriban su nombre.';

  @override
  String get welcomeDataTitle => 'Sus datos en NEXO';

  @override
  String get welcomeShared =>
      'Los movimientos, presupuestos y metas del hogar los ven todos sus miembros. Cada cuenta bancaria conserva su titular.';

  @override
  String get welcomeStorage =>
      'Se guardan en el servidor de NEXO (Supabase), protegidos para que solo los vea su hogar. NEXO nunca pide ni guarda contraseñas del banco.';

  @override
  String get welcomeAi =>
      'Cuando usen NEXO Intelligence, a la IA solo se envía lo necesario: importes, fechas y categorías, nunca números de cuenta ni documentos.';

  @override
  String get welcomeApproval =>
      'NEXO prepara y ustedes deciden: no mueve dinero ni cambia su plan sin su aprobación.';

  @override
  String get welcomeRights =>
      'Tienen derecho a conocer, corregir y pedir que se borren sus datos (Ley 1581 de 2012).';

  @override
  String get welcomeAccept => 'Acepto y continúo';

  @override
  String get welcomeLeave => 'Salir';

  @override
  String get householdSetupTitle => 'Su hogar';

  @override
  String get householdSetupSubtitle =>
      'NEXO organiza el dinero de un hogar. Uno de los dos lo crea e invita al otro con un código.';

  @override
  String get householdSetupCreate => 'Crear';

  @override
  String get householdSetupJoin => 'Tengo un código';

  @override
  String get householdSetupCreateHelp =>
      'Pónganle un nombre. Después podrán invitar a su pareja desde Ajustes.';

  @override
  String get householdSetupJoinHelp =>
      'Escriban el código de 8 caracteres que les pasó su pareja. Caduca a las 48 horas.';

  @override
  String get householdNameLabel => 'Nombre del hogar';

  @override
  String get householdNameHint => 'Casa, Nuestro hogar…';

  @override
  String get householdCodeLabel => 'Código de invitación';

  @override
  String get householdCodeHint => 'ABCD-EFGH';

  @override
  String get householdSetupCreateAction => 'Crear hogar';

  @override
  String get householdSetupJoinAction => 'Unirme';

  @override
  String get householdErrorAlreadyMember => 'Ya pertenecen a un hogar.';

  @override
  String get householdErrorFull => 'El hogar ya tiene dos miembros.';

  @override
  String get householdErrorInvalidCode =>
      'El código no es válido, ya se usó o caducó. Pidan uno nuevo.';

  @override
  String get householdErrorName => 'Escriban un nombre de hasta 60 caracteres.';

  @override
  String get householdErrorNotMember =>
      'Primero tienen que crear un hogar o unirse a uno.';

  @override
  String get settingsHousehold => 'Hogar';

  @override
  String get settingsAccount => 'Cuenta';

  @override
  String householdMembersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count miembros',
      one: '1 miembro',
    );
    return '$_temp0';
  }

  @override
  String get householdRoleOwner => 'Creó el hogar';

  @override
  String get householdRoleMember => 'Miembro';

  @override
  String get householdMemberUnnamed => 'Sin nombre';

  @override
  String householdMemberYou(String name) {
    return '$name (tú)';
  }

  @override
  String get householdInvite => 'Invitar a su pareja';

  @override
  String get householdInviteHelp => 'Con un código que vale 48 horas';

  @override
  String get householdInviteTitle => 'Código de invitación';

  @override
  String get householdInviteMessage =>
      'Pásenle este código a su pareja. En su teléfono, después de entrar con su correo, elige «Tengo un código». Solo sirve una vez.';

  @override
  String householdInviteCodeLabel(String code) {
    return 'Código $code';
  }

  @override
  String householdInviteExpires(String date) {
    return 'Vale hasta el $date';
  }

  @override
  String get householdInviteCopy => 'Copiar código';

  @override
  String get householdInviteCopied => 'Código copiado';

  @override
  String get accountEmail => 'Correo';

  @override
  String get save => 'Guardar';

  @override
  String get householdRenameTitle => 'Cambiar el nombre del hogar';

  @override
  String get householdRenamed => 'Nombre del hogar cambiado';

  @override
  String get accountNameEdit => 'Cambiar su nombre';

  @override
  String get accountNameSaved => 'Nombre guardado';

  @override
  String get signOutHelp => 'Vuelve a pedir el PIN';

  @override
  String get unlinkDevice => 'Desvincular este teléfono';

  @override
  String get unlinkDeviceHelp => 'Cierra la cuenta aquí y borra el PIN';

  @override
  String get unlinkConfirmTitle => '¿Desvincular este teléfono?';

  @override
  String get unlinkConfirmMessage =>
      'Se cierra la cuenta en este teléfono y se borra su PIN. Para volver a usar NEXO tendrán que entrar con un código en su correo y crear un PIN nuevo. Los datos del hogar no se pierden.';

  @override
  String get unlinkAction => 'Desvincular';

  @override
  String get useAnotherAccount => 'Usar otra cuenta';

  @override
  String get pinSetupTitle => 'Creen su PIN';

  @override
  String pinSetupSubtitle(int length) {
    return 'Con él se abre NEXO en este teléfono. Escriban $length dígitos.';
  }

  @override
  String biometricOfferTitle(String method) {
    return '¿Desbloquear con $method?';
  }

  @override
  String get biometricOfferMessage =>
      'Así abren NEXO sin escribir el PIN. Pueden cambiarlo cuando quieran en Ajustes.';

  @override
  String biometricOfferAccept(String method) {
    return 'Usar $method';
  }

  @override
  String get biometricOfferSkip => 'Ahora no';
}
