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
  String get tabActivity => 'Movimientos';

  @override
  String get tabIntelligence => 'Análisis';

  @override
  String get tabPlan => 'Plan';

  @override
  String get tabGoals => 'Metas';

  @override
  String get tabSettings => 'Ajustes';

  @override
  String get profileAvatar => 'Perfil del hogar';

  @override
  String get homeGreeting => 'Hola';

  @override
  String get homeSummaryEmptyTitle => 'Su resumen financiero';

  @override
  String get homeSummaryEmptyMessage =>
      'Añadan la cuenta del hogar con lo que tiene hoy. Desde ahí NEXO sabrá cuánto tienen, cuánto entra y cuánto sale.';

  @override
  String get activityEmptyTitle => 'Todavía no hay movimientos';

  @override
  String get activityEmptyMessage =>
      'Registren aquí sus ingresos y gastos. Más adelante llegarán solos desde los correos del banco.';

  @override
  String get goalsEmptyTitle => 'Sin metas por ahora';

  @override
  String get goalsEmptyMessage =>
      'Fondo de emergencias, viajes, vivienda, vehículo… Creen una meta y NEXO les dice cuánto aportar cada mes para llegar a tiempo.';

  @override
  String get settingsAppearance => 'Apariencia';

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
  String get settingsPinLock => 'Bloqueo con PIN';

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
  String get lockTitle => 'Hola de nuevo';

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

  @override
  String get accountAdd => 'Añadir cuenta';

  @override
  String get accountBalanceHelp =>
      'Es el punto de partida: desde aquí NEXO suma los ingresos y resta los gastos que registren.';

  @override
  String get accountBalanceLabel => 'Saldo actual';

  @override
  String get accountCreate => 'Guardar cuenta';

  @override
  String get accountCreated => 'Cuenta guardada';

  @override
  String get accountFormTitle => 'Nueva cuenta';

  @override
  String get accountInstitutionHint => 'Opcional';

  @override
  String get accountInstitutionLabel => 'Banco';

  @override
  String get accountKindCash => 'Efectivo';

  @override
  String get accountKindChecking => 'Cuenta corriente';

  @override
  String get accountKindCreditCard => 'Tarjeta de crédito';

  @override
  String get accountKindLabel => 'Tipo';

  @override
  String get accountKindOther => 'Otra';

  @override
  String get accountKindSavings => 'Cuenta de ahorros';

  @override
  String get accountNameHint => 'Cuenta del hogar';

  @override
  String get accountNameLabel => 'Nombre';

  @override
  String get activityNoResultsMessage =>
      'Prueben con otro texto o quiten los filtros.';

  @override
  String get activityNoResultsTitle => 'Nada coincide';

  @override
  String get activitySearchHint => 'Buscar por descripción o nota';

  @override
  String get amountHint => '\$ 0';

  @override
  String get balanceUpdate => 'Actualizar con el saldo del banco';

  @override
  String get balanceUpdateMessage =>
      'Escriban el saldo y a qué fecha corresponde: hoy, si es el que muestra el banco ahora, o una fecha anterior si es el saldo con el que empezaron. NEXO suma y resta los movimientos desde esa fecha.';

  @override
  String balanceUpdateTitle(String account) {
    return 'Saldo de $account';
  }

  @override
  String get balanceUpdated => 'Saldo actualizado';

  @override
  String get categoryAutomatic => 'Automática (por el comercio)';

  @override
  String get categoryChoose => 'Elegir categoría';

  @override
  String get categoryDebt => 'Deudas';

  @override
  String get categoryEducation => 'Educación';

  @override
  String get categoryEntertainment => 'Entretenimiento';

  @override
  String get categoryFood => 'Alimentación';

  @override
  String get categoryHealth => 'Salud';

  @override
  String get categoryHousing => 'Vivienda';

  @override
  String get categoryInvestments => 'Inversiones';

  @override
  String get categoryNone => 'Sin categoría';

  @override
  String get categoryOtherExpense => 'Otros gastos';

  @override
  String get categoryOtherIncome => 'Otros ingresos';

  @override
  String get categoryRestaurants => 'Restaurantes y domicilios';

  @override
  String get categorySalary => 'Ingresos laborales';

  @override
  String get categorySavings => 'Ahorro';

  @override
  String get categoryShopping => 'Compras';

  @override
  String get categorySubscriptions => 'Suscripciones';

  @override
  String get categoryTransport => 'Transporte';

  @override
  String get categoryUtilities => 'Servicios';

  @override
  String get classificationAi => 'la puso la IA';

  @override
  String get classificationHistory => 'aprendida de ustedes';

  @override
  String get classificationRule => 'la puso NEXO';

  @override
  String get classificationUser => 'la eligieron ustedes';

  @override
  String get dayToday => 'Hoy';

  @override
  String get dayYesterday => 'Ayer';

  @override
  String get filterAll => 'Todos';

  @override
  String get filterExpense => 'Gastos';

  @override
  String get filterIncome => 'Ingresos';

  @override
  String get financeErrorAccount => 'Esa cuenta ya no existe.';

  @override
  String get financeErrorAccountName =>
      'Escriban un nombre de hasta 60 caracteres.';

  @override
  String get financeErrorAmount => 'Escriban un valor mayor que cero.';

  @override
  String get financeErrorAmountEmpty => 'Escriban el valor.';

  @override
  String get financeErrorCategory =>
      'Esa categoría no sirve para este tipo de movimiento.';

  @override
  String get financeErrorDate => 'La fecha no puede ser futura.';

  @override
  String get financeErrorNotReversible =>
      'Solo se pueden anular los movimientos registrados a mano.';

  @override
  String get financeErrorTransaction => 'Ese movimiento ya no existe.';

  @override
  String get homeAddTransaction => 'Registrar un movimiento';

  @override
  String get homeMonthExpense => 'Salió';

  @override
  String get homeMonthIncome => 'Entró';

  @override
  String get homeRecentAll => 'Ver todos';

  @override
  String get homeRecentEmpty =>
      'Cuando registren ingresos o gastos, aparecerán aquí.';

  @override
  String get homeRecentTitle => 'Últimos movimientos';

  @override
  String get sourceEmail => 'Correo del banco';

  @override
  String get sourceManual => 'Registrado a mano';

  @override
  String get sourceNotification => 'Notificación del banco';

  @override
  String get sourceOpenFinance => 'Conexión con el banco';

  @override
  String get sourceStatement => 'Extracto importado';

  @override
  String get transactionAdd => 'Registrar movimiento';

  @override
  String get transactionAmountLabel => 'Valor';

  @override
  String get transactionCategoryLabel => 'Categoría';

  @override
  String get transactionCategoryLearned =>
      'Categoría cambiada. NEXO la usará para este comercio.';

  @override
  String get transactionDateLabel => 'Fecha';

  @override
  String get transactionDescriptionExpenseHint => 'Mercado, arriendo, taxi…';

  @override
  String get transactionDescriptionIncomeHint =>
      'Nómina, venta, transferencia…';

  @override
  String get transactionDescriptionLabel => 'Descripción';

  @override
  String get transactionExpenseSaved => 'Gasto registrado';

  @override
  String get transactionIncomeSaved => 'Ingreso registrado';

  @override
  String get transactionKindExpense => 'Gasto';

  @override
  String get transactionKindIncome => 'Ingreso';

  @override
  String get transactionNeedsAccountMessage =>
      'Para registrar movimientos, primero añadan la cuenta con su saldo de hoy.';

  @override
  String get transactionNeedsAccountTitle => 'Falta la cuenta';

  @override
  String get transactionNoDescription => 'Sin descripción';

  @override
  String get transactionNoteLabel => 'Nota (opcional)';

  @override
  String get transactionReversed => 'Anulado';

  @override
  String get transactionReversedHelp =>
      'Anulado: no cuenta en el saldo ni en el resumen.';

  @override
  String get transactionSaveExpense => 'Guardar gasto';

  @override
  String get transactionSaveIncome => 'Guardar ingreso';

  @override
  String get transactionSourceLabel => 'Origen';

  @override
  String accountAvailableCredit(String amount) {
    return 'Disponible: $amount';
  }

  @override
  String get accountDebtHelp =>
      'Escriban lo que deben hoy en la tarjeta (0 si está al día). Las compras con la tarjeta suben la deuda y los pagos desde otra cuenta la bajan.';

  @override
  String get accountDebtLabel => 'Deuda actual';

  @override
  String get accountDebtShort => 'debe';

  @override
  String get accountLimitHint => 'Opcional';

  @override
  String get accountLimitLabel => 'Cupo';

  @override
  String get creditLimitEdit => 'Cambiar el cupo';

  @override
  String get creditLimitMessage =>
      'El cupo total que les da el banco. Con él NEXO calcula cuánto les queda disponible.';

  @override
  String get creditLimitSaved => 'Cupo guardado';

  @override
  String creditLimitTitle(String account) {
    return 'Cupo de $account';
  }

  @override
  String get debtUpdate => 'Actualizar con la deuda del banco';

  @override
  String get debtUpdateMessage =>
      'Escriban lo que deben y a qué fecha corresponde: hoy, si es lo que dice el banco ahora, o una fecha anterior si es la deuda con la que empezaron. NEXO suma las compras y resta los pagos desde esa fecha.';

  @override
  String debtUpdateTitle(String account) {
    return 'Deuda de $account';
  }

  @override
  String get financeErrorSameAccount => 'Elijan dos cuentas distintas.';

  @override
  String get transactionKindTransfer => 'Transferencia';

  @override
  String get transferDescriptionHint => 'Ej.: Pago tarjeta Davivienda';

  @override
  String get transferFromLabel => 'Desde';

  @override
  String get transferHelp =>
      'Movimiento entre sus cuentas: no cuenta como ingreso ni como gasto.';

  @override
  String get transferSave => 'Guardar transferencia';

  @override
  String get transferSaved => 'Transferencia guardada';

  @override
  String get transferToLabel => 'Hacia';

  @override
  String get financeErrorDigits =>
      'Escriban grupos de 4 números separados por comas (máximo 10).';

  @override
  String get financeErrorDigitsInUse => 'Esos dígitos ya son de otra cuenta.';

  @override
  String get financeErrorNotConvertible =>
      'Solo un ingreso o un gasto vigente se puede marcar como transferencia.';

  @override
  String get digitsEdit => 'Últimos 4 dígitos';

  @override
  String digitsTitle(String account) {
    return 'Dígitos de $account';
  }

  @override
  String get digitsLabel => 'Cuenta y tarjetas débito, separados por comas';

  @override
  String get digitsSaved => 'Dígitos guardados';

  @override
  String digitsShort(String digits) {
    return '•••• $digits';
  }

  @override
  String get convertTransfer => 'Fue entre nuestras cuentas';

  @override
  String get convertTransferTitle => '¿Con qué cuenta fue?';

  @override
  String get convertTransferMessageIn =>
      'Elijan la cuenta de donde salió la plata. Dejará de contar como ingreso y quedará como transferencia.';

  @override
  String get convertTransferMessageOut =>
      'Elijan la cuenta a la que llegó la plata. Dejará de contar como gasto y quedará como transferencia.';

  @override
  String get convertTransferDone =>
      'Ahora es una transferencia entre sus cuentas';

  @override
  String get bankEmailTitle => 'Correo de Bancolombia';

  @override
  String get bankEmailSubtitle =>
      'Un script en su Gmail envía a NEXO las alertas de movimientos del banco. Solo lee esos correos.';

  @override
  String get bankEmailConnected => 'Script instalado';

  @override
  String get bankEmailNotConnected => 'Sin conectar';

  @override
  String bankEmailLastEmail(String when) {
    return 'Último correo: $when';
  }

  @override
  String get bankEmailNoEmailsYet => 'Todavía no ha llegado ningún correo';

  @override
  String get bankEmailSteps =>
      '1. Generen el script y cópienlo.\n2. Abran script.google.com con la cuenta de Gmail que recibe las alertas y creen un proyecto nuevo.\n3. Peguen el script, elijan la función «instalar» y pulsen Ejecutar. Acepten los permisos.\nDesde ahí revisa el correo cada 5 minutos.';

  @override
  String get bankEmailDigitsHint =>
      'Para que NEXO sepa a qué cuenta va cada alerta, escriban en Ajustes → Cuentas los últimos 4 dígitos de la cuenta y de la tarjeta débito.';

  @override
  String get bankEmailKeyOnce =>
      'El script lleva una clave que no se vuelve a mostrar. Si lo pierden, generen otro.';

  @override
  String get bankEmailCopy => 'Copiar script';

  @override
  String get bankEmailCopied => 'Script copiado';

  @override
  String get bankEmailGenerate => 'Generar script';

  @override
  String get bankEmailGenerateAgain => 'Generar un script nuevo';

  @override
  String get bankEmailNewScriptTitle => '¿Generar un script nuevo?';

  @override
  String get bankEmailNewScriptMessage =>
      'El script que tienen instalado dejará de funcionar. Tendrán que pegar el nuevo en script.google.com.';

  @override
  String get bankEmailRevoke => 'Desconectar';

  @override
  String get bankEmailRevokeTitle => '¿Desconectar el correo?';

  @override
  String get bankEmailRevokeMessage =>
      'El script dejará de enviar alertas. Los movimientos que ya llegaron se quedan.';

  @override
  String get bankEmailRevoked => 'Correo desconectado';

  @override
  String bankEmailStale(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Hace $days días',
      one: 'Hace 1 día',
    );
    return '$_temp0 que no llegan correos del banco. Revisen el script.';
  }

  @override
  String get bankEmailErrorNotPending => 'Ese correo ya se revisó.';

  @override
  String get bankReviewTitle => 'Correos por revisar';

  @override
  String get bankReviewSubtitle =>
      'Alertas del banco que NEXO no pudo registrar solo.';

  @override
  String bankReviewBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count correos del banco por revisar',
      one: '1 correo del banco por revisar',
    );
    return '$_temp0';
  }

  @override
  String get bankReviewEmptyTitle => 'Nada por revisar';

  @override
  String get bankReviewEmptyMessage =>
      'Todas las alertas del banco quedaron registradas.';

  @override
  String get bankReviewUnreadable => 'Correo sin entender';

  @override
  String bankReviewNoAccount(String when) {
    return 'Llegó el $when. No sabemos a qué cuenta va.';
  }

  @override
  String bankReviewUnreadableHelp(String when) {
    return 'Llegó el $when. Si es un movimiento, regístrenlo a mano.';
  }

  @override
  String get bankReviewAssign => 'Elegir cuenta';

  @override
  String get bankReviewAssignTitle => '¿A qué cuenta va?';

  @override
  String bankReviewAssignDigits(String digits) {
    return 'El correo menciona los dígitos $digits. NEXO los recordará para esa cuenta.';
  }

  @override
  String get bankReviewAssigned => 'Movimiento registrado';

  @override
  String get bankReviewRecordManually => 'Registrar a mano';

  @override
  String get bankReviewIgnore => 'Ignorar';

  @override
  String get bankReviewIgnored => 'Correo ignorado';

  @override
  String get statementTitle => 'Importar extracto';

  @override
  String get statementHelp =>
      'Elijan el extracto mensual en PDF tal como lo descargan del banco. Por ahora NEXO lee los extractos de la cuenta de Nu. Antes de guardar nada verán los movimientos y si el extracto cuadra.';

  @override
  String get statementPick => 'Elegir PDF';

  @override
  String get statementPickAnother => 'Elegir otro PDF';

  @override
  String statementPeriod(String month) {
    return 'Extracto de $month';
  }

  @override
  String statementBalanced(String opening, String closing) {
    return 'Cuadra: empezó en $opening y terminó en $closing.';
  }

  @override
  String get statementNotBalanced =>
      'El extracto no cuadra, así que no se importa. Puede que tenga un tipo de movimiento que NEXO todavía no conoce.';

  @override
  String statementUnknown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count filas no se entendieron y no se importan:',
      one: '1 fila no se entendió y no se importa:',
    );
    return '$_temp0';
  }

  @override
  String get statementDuplicatesHelp =>
      'Lo que ya registraron a mano o por correo el mismo día y por el mismo valor no se repite. Importar el mismo extracto otra vez tampoco duplica nada.';

  @override
  String statementImport(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importar $count movimientos',
      one: 'Importar 1 movimiento',
    );
    return '$_temp0';
  }

  @override
  String statementImported(int created, int existing) {
    return 'Importados: $created. Ya estaban: $existing.';
  }

  @override
  String get statementUnavailable =>
      'Importar extractos necesita conexión con el servidor.';

  @override
  String get statementErrorUnsupported =>
      'NEXO no reconoce ese PDF. Por ahora solo lee los extractos de la cuenta de Nu.';

  @override
  String get statementErrorUnreadable =>
      'No se pudo leer el PDF. Descárguenlo otra vez del banco.';

  @override
  String get statementErrorTooLarge => 'El archivo pesa más de 5 MB.';

  @override
  String get statementErrorInvalid =>
      'El extracto tiene datos que no se pueden guardar.';

  @override
  String get budgetsTitle => 'Presupuestos';

  @override
  String get budgetsEmpty =>
      'Todavía no tienen presupuestos. Empiecen por las categorías donde más gastan.';

  @override
  String budgetSpentOf(String spent, String limit) {
    return '$spent de $limit';
  }

  @override
  String budgetPercent(int percent) {
    return '$percent % del presupuesto';
  }

  @override
  String budgetLeft(String amount) {
    return 'Quedan $amount';
  }

  @override
  String budgetOver(String amount) {
    return 'Se pasaron por $amount';
  }

  @override
  String budgetsUnbudgeted(String amount) {
    return 'En categorías sin presupuesto: $amount';
  }

  @override
  String get budgetAdd => 'Añadir presupuesto';

  @override
  String get budgetRemoveHelp =>
      'Para quitar un presupuesto, tóquenlo y escriban 0.';

  @override
  String budgetEditTitle(String category) {
    return 'Presupuesto de $category';
  }

  @override
  String get budgetNewMessage =>
      '¿Cuánto quieren gastar al mes en esta categoría? Vale desde este mes.';

  @override
  String get budgetEditMessage =>
      'El límite nuevo vale desde este mes; los meses anteriores conservan el suyo. Escriban 0 para quitarlo.';

  @override
  String get budgetLimitLabel => 'Límite mensual';

  @override
  String get budgetSaved => 'Presupuesto guardado';

  @override
  String get frequencyOnce => 'Una vez';

  @override
  String get frequencyWeekly => 'Semanal';

  @override
  String get frequencyBiweekly => 'Quincenal';

  @override
  String get frequencyMonthly => 'Mensual';

  @override
  String get frequencyQuarterly => 'Trimestral';

  @override
  String get frequencyYearly => 'Anual';

  @override
  String get templateRent => 'Arriendo';

  @override
  String get templateAdministration => 'Administración';

  @override
  String get templateUtilities => 'Servicios públicos';

  @override
  String get templateInternet => 'Internet';

  @override
  String get templatePhone => 'Celular';

  @override
  String get templateCreditCard => 'Cuota de la tarjeta';

  @override
  String get templateSoat => 'SOAT';

  @override
  String get templateVehicleTax => 'Impuesto vehicular';

  @override
  String get templatePropertyTax => 'Impuesto predial';

  @override
  String get templateIncomeTax => 'Declaración de renta';

  @override
  String get obligationDueToday => 'Vence hoy';

  @override
  String obligationDueIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Vence en $days días',
      one: 'Vence mañana',
    );
    return '$_temp0';
  }

  @override
  String obligationOverdue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Venció hace $days días',
      one: 'Venció ayer',
    );
    return '$_temp0';
  }

  @override
  String obligationDueOn(String date) {
    return 'Vence el $date';
  }

  @override
  String get obligationErrorNotFound => 'Ese pago ya no existe.';

  @override
  String get obligationErrorName =>
      'Escriban un nombre de hasta 60 caracteres.';

  @override
  String get obligationErrorNotPayable =>
      'Ese movimiento no puede ser el pago: no sale dinero o ya paga otra obligación.';

  @override
  String obligationPayTitle(String name) {
    return '¿Ya pagaron $name?';
  }

  @override
  String get obligationPayMessage =>
      'Se marca como pagado el vencimiento actual y pasa al siguiente.';

  @override
  String get obligationMarkPaid => 'Marcar como pagado';

  @override
  String get obligationPaid => 'Pago registrado';

  @override
  String obligationSuggestion(String description, String amount, String date) {
    return '¿Es este el pago? $description · $amount · $date';
  }

  @override
  String get obligationConfirmSuggestion => 'Sí, es el pago';

  @override
  String get obligationsTitle => 'Pagos fijos';

  @override
  String get obligationsSubtitle =>
      'Arriendo, servicios, cuotas e impuestos con su próximo vencimiento.';

  @override
  String get obligationsEmpty => 'Todavía no tienen pagos fijos.';

  @override
  String get obligationAdd => 'Añadir pago fijo';

  @override
  String get obligationNewTitle => 'Nuevo pago fijo';

  @override
  String get obligationEditTitle => 'Editar pago fijo';

  @override
  String get obligationTemplates => 'Plantillas';

  @override
  String get obligationNameLabel => 'Nombre';

  @override
  String get obligationAmountLabel => 'Valor';

  @override
  String get obligationFrequencyLabel => 'Se repite';

  @override
  String get obligationDueLabel => 'Vence';

  @override
  String get obligationAccountLabel => 'Se paga de';

  @override
  String get obligationAnyAccount => 'Cualquier cuenta';

  @override
  String get obligationMatchHelp =>
      'Cuando llegue un movimiento parecido cerca del vencimiento, NEXO les preguntará si es el pago. Nada se marca como pagado sin que lo confirmen.';

  @override
  String get obligationSave => 'Guardar';

  @override
  String get obligationSaved => 'Pago fijo guardado';

  @override
  String get obligationArchive => 'Dejar de seguir';

  @override
  String obligationArchiveTitle(String name) {
    return '¿Dejar de seguir $name?';
  }

  @override
  String get obligationArchiveMessage =>
      'Deja de aparecer en Próximos pagos. Los pagos ya registrados se conservan.';

  @override
  String get obligationArchived => 'Pago fijo archivado';

  @override
  String get goalAdd => 'Nueva meta';

  @override
  String get goalKindEmergency => 'Fondo de emergencias';

  @override
  String get goalKindTravel => 'Viaje';

  @override
  String get goalKindHousing => 'Vivienda';

  @override
  String get goalKindVehicle => 'Vehículo';

  @override
  String get goalKindPurchase => 'Compra importante';

  @override
  String get goalKindCustom => 'Otra';

  @override
  String get goalErrorNotFound => 'Esa meta ya no existe.';

  @override
  String get goalErrorInsufficient => 'No pueden retirar más de lo ahorrado.';

  @override
  String get goalErrorName => 'Escriban un nombre de hasta 60 caracteres.';

  @override
  String get goalContribute => 'Aportar';

  @override
  String get goalWithdraw => 'Retirar';

  @override
  String goalContributeTitle(String name) {
    return 'Aportar a $name';
  }

  @override
  String goalWithdrawTitle(String name) {
    return 'Retirar de $name';
  }

  @override
  String get goalContributeMessage =>
      '¿Cuánto apartan para esta meta? Es un apartado en NEXO: la plata sigue en su cuenta.';

  @override
  String get goalWithdrawMessage =>
      '¿Cuánto sacan de esta meta para usarlo en otra cosa?';

  @override
  String get goalAmountLabel => 'Valor';

  @override
  String get goalContributed => 'Aporte registrado';

  @override
  String get goalWithdrawn => 'Retiro registrado';

  @override
  String get goalAchieved => '¡Meta alcanzada!';

  @override
  String goalMissing(String amount) {
    return 'Faltan $amount';
  }

  @override
  String goalBy(String date) {
    return 'para $date';
  }

  @override
  String goalMonthly(String amount) {
    return 'Aporten $amount al mes para llegar a tiempo';
  }

  @override
  String goalProgress(int percent) {
    return '$percent % de la meta';
  }

  @override
  String get goalNewTitle => 'Nueva meta';

  @override
  String get goalEditTitle => 'Editar meta';

  @override
  String get goalNameLabel => 'Nombre';

  @override
  String get goalTargetLabel => '¿Cuánto necesitan?';

  @override
  String goalEmergencySuggestion(String amount) {
    return 'Sugerido: 6 meses de gasto, unos $amount.';
  }

  @override
  String get goalUseSuggestion => 'Usar la sugerencia';

  @override
  String get goalDateLabel => '¿Para cuándo?';

  @override
  String get goalNoDate => 'Sin fecha';

  @override
  String get goalClearDate => 'Quitar la fecha';

  @override
  String get goalVirtualHelp =>
      'Con fecha, NEXO calcula cuánto aportar cada mes. Los aportes son apartados en NEXO: la plata no se mueve de sus cuentas.';

  @override
  String get goalSave => 'Guardar';

  @override
  String get goalSaved => 'Meta guardada';

  @override
  String get goalArchive => 'Dejar de seguir';

  @override
  String goalArchiveTitle(String name) {
    return '¿Dejar de seguir $name?';
  }

  @override
  String get goalArchiveMessage =>
      'Deja de aparecer en Metas. Lo aportado queda registrado.';

  @override
  String get goalArchived => 'Meta archivada';

  @override
  String get gmfMarkExempt => 'Marcar exenta del 4x1000';

  @override
  String get gmfUnmarkExempt => 'Quitar la exención del 4x1000';

  @override
  String get gmfMarked => 'Cuenta marcada como exenta del 4x1000';

  @override
  String get gmfUnmarked => 'La cuenta ya no está exenta del 4x1000';

  @override
  String get gmfExemptShort => 'Exenta 4x1000';

  @override
  String get availableTitle => 'Pueden gastar';

  @override
  String availableUntil(String date, String income) {
    return 'hasta el $date ($income)';
  }

  @override
  String get availableNext30 => 'en los próximos 30 días';

  @override
  String get availableShort => 'No alcanza para los pagos fijos y lo reservado';

  @override
  String get availableBalance => 'En las cuentas';

  @override
  String get availableCommitted => 'Pagos fijos (con 4x1000)';

  @override
  String get availableReserved => 'Reservado en metas';

  @override
  String availableCommittedTitle(String date) {
    return 'Pagos que se cuentan hasta el $date';
  }

  @override
  String get availableNoCommitted =>
      'Ningún pago fijo vence antes del próximo ingreso.';

  @override
  String availableItemGmf(String date, String gmf) {
    return '$date · incluye $gmf de 4x1000';
  }

  @override
  String get availableHelp =>
      'El disponible es lo que hay en las cuentas de Presupuesto mensual (en todas si no marcaron ninguna; sin tarjetas), menos sus pagos fijos que vencen antes del próximo ingreso esperado, menos lo reservado en metas que no alcanzan a cubrir las demás cuentas. La deuda de las tarjetas cuenta a través de su pago fijo.';

  @override
  String get incomesTitle => 'Ingresos esperados';

  @override
  String get incomesEmpty =>
      'Añadan sus ingresos (sueldo, quincena, prima) para saber hasta cuándo tiene que alcanzar la plata. Sin ingresos se cuentan 30 días.';

  @override
  String get incomeAdd => 'Añadir ingreso esperado';

  @override
  String get incomeNewTitle => 'Nuevo ingreso esperado';

  @override
  String get incomeEditTitle => 'Editar ingreso esperado';

  @override
  String get incomeDateLabel => 'Llega el';

  @override
  String get incomeAccountLabel => 'Llega a';

  @override
  String get incomeHelp =>
      'Cuando llegue un movimiento parecido cerca de la fecha, NEXO les preguntará si es este ingreso.';

  @override
  String get incomeSaved => 'Ingreso esperado guardado';

  @override
  String get incomeArchived => 'Ingreso esperado archivado';

  @override
  String incomeNext(String date) {
    return 'Próximo: $date';
  }

  @override
  String incomeSuggestion(String description, String amount, String date) {
    return '¿Es este? $description · $amount · $date';
  }

  @override
  String get incomeConfirmSuggestion => 'Sí, es este ingreso';

  @override
  String get incomeMarkReceived => 'Marcar como recibido';

  @override
  String get incomeReceived => 'Ingreso registrado';

  @override
  String get incomeErrorNotFound => 'Ese ingreso ya no existe.';

  @override
  String get incomeErrorNotReceivable =>
      'Ese movimiento no puede ser el ingreso: no entra dinero o ya está asignado.';

  @override
  String get incomeTemplateSalary => 'Sueldo';

  @override
  String get incomeTemplateBiweekly => 'Quincena';

  @override
  String get incomeTemplateJuneBonus => 'Prima de junio';

  @override
  String get incomeTemplateDecemberBonus => 'Prima de diciembre';

  @override
  String get incomeTemplateSeverance => 'Cesantías (si las retiran)';

  @override
  String get distributionTitle => 'Reparto del ingreso';

  @override
  String distributionSubtitle(String description, String date) {
    return '$description · $date';
  }

  @override
  String get distributionObligations => 'Pagos fijos';

  @override
  String get distributionVariable => 'Gastos del mes';

  @override
  String get distributionGoal => 'Meta';

  @override
  String distributionPersonal(String name) {
    return 'Libre de $name';
  }

  @override
  String get distributionMember => 'un miembro';

  @override
  String get distributionFlexible => 'Flexible';

  @override
  String distributionWhyObligations(String amount, String date) {
    return 'Pagos fijos hasta el $date: $amount con 4x1000';
  }

  @override
  String distributionWhyVariable(String amount) {
    return 'Lo que queda de los presupuestos del mes: $amount';
  }

  @override
  String distributionWhyGoalMonthly(String amount) {
    return 'Su aporte mensual para llegar a tiempo es $amount';
  }

  @override
  String get distributionWhyGoalEmergency =>
      'El 10 % del ingreso para el fondo de emergencias';

  @override
  String get distributionWhyPersonal =>
      'El 5 % del ingreso para usar sin dar explicaciones';

  @override
  String get distributionWhyFlexible =>
      'Lo que queda, para imprevistos o para más ahorro';

  @override
  String get distributionInformative => 'ya se cuenta en el disponible';

  @override
  String get distributionEditMessage =>
      'Cambien el valor de esta partida. La suma no puede pasar del ingreso.';

  @override
  String distributionAssigned(String assigned, String income) {
    return 'Asignado: $assigned de $income';
  }

  @override
  String distributionOver(String amount) {
    return 'Se pasan del ingreso por $amount';
  }

  @override
  String get distributionHelp =>
      'Al aprobar, los aportes a metas se registran y los montos libres quedan reservados: bajan del disponible. No se mueve plata de las cuentas. Basta con que uno de los dos apruebe.';

  @override
  String distributionWasApproved(String name) {
    return 'Aprobado por $name.';
  }

  @override
  String get distributionWasRejected => 'Rechazado.';

  @override
  String get distributionApprove => 'Aprobar reparto';

  @override
  String get distributionReject => 'Rechazar';

  @override
  String get distributionApproved => 'Reparto aprobado';

  @override
  String get distributionRejected => 'Reparto rechazado';

  @override
  String get distributionPrepare => 'Repartir este ingreso';

  @override
  String get distributionHomeTitle => 'NEXO preparó un reparto';

  @override
  String distributionHomeMessage(String description, String amount) {
    return 'Para $description ($amount). Revísenlo y apruébenlo.';
  }

  @override
  String get distributionErrorNotDistributable =>
      'Solo se reparte un ingreso vigente.';

  @override
  String get distributionErrorNotPending =>
      'Ese reparto ya se aprobó o se rechazó.';

  @override
  String get distributionErrorOverIncome =>
      'Las partidas suman más que el ingreso.';

  @override
  String get distributionErrorOverAvailable =>
      'Lo que se reserva pasa del dinero disponible. Bajen las metas o los montos libres.';

  @override
  String get reservationErrorNotFound => 'Ese monto ya se usó.';

  @override
  String get reservationsTitle => 'Montos libres reservados';

  @override
  String get reservationRelease => 'Ya lo usé';

  @override
  String get availableReservedAll => 'Reservado (metas y montos libres)';

  @override
  String get forecastUnavailable =>
      'La proyección y el simulador necesitan conexión con el servidor.';

  @override
  String get projectionTitle => 'Proyección';

  @override
  String get projectionEntry =>
      'Cómo quedaría la plata en los próximos días y meses.';

  @override
  String horizonDays(int days) {
    return '$days días';
  }

  @override
  String get horizon12Months => '12 meses';

  @override
  String projectionEnd(String date) {
    return 'Saldo proyectado al $date';
  }

  @override
  String projectionChartLabel(String amount, String date) {
    return 'Gráfica del saldo proyectado; el punto más bajo es $amount el $date';
  }

  @override
  String projectionLowest(String amount, String date) {
    return 'Punto más bajo: $amount el $date';
  }

  @override
  String get riskOk => 'No toca lo reservado.';

  @override
  String get riskTight =>
      'Justo: tocaría lo reservado para metas y montos libres.';

  @override
  String get riskShort => 'No alcanza: el saldo quedaría en negativo.';

  @override
  String projectionVariableHistory(String amount) {
    return 'Gasto variable estimado: $amount al día (promedio de los últimos días).';
  }

  @override
  String projectionVariableBudgets(String amount) {
    return 'Gasto variable estimado: $amount al día (según sus presupuestos; aún hay poca historia).';
  }

  @override
  String get projectionVariableNone =>
      'Todavía no hay gastos para estimar el gasto variable.';

  @override
  String projectionCapacity(String amount) {
    return 'Capacidad de ahorro: $amount al mes';
  }

  @override
  String projectionMonthDetail(
    String incomes,
    String obligations,
    String variable,
  ) {
    return 'Entra $incomes · pagos fijos $obligations · variable estimado $variable';
  }

  @override
  String get projectionUpcoming => 'Lo que viene';

  @override
  String get projectionNoEvents =>
      'Ningún pago fijo ni ingreso esperado en este periodo.';

  @override
  String get projectionHelp =>
      'Parte del saldo de hoy en sus cuentas (sin tarjetas), suma los ingresos esperados, resta los pagos fijos con su 4x1000 y un gasto variable estimado cada día. Lo programado y lo esperado son datos suyos; el gasto variable es una estimación.';

  @override
  String get certaintyScheduled => 'Programado';

  @override
  String get certaintyExpected => 'Esperado';

  @override
  String get certaintyEstimated => 'Estimado';

  @override
  String get certaintyPurchase => 'Compra';

  @override
  String get simulatorTitle => 'Simulador de compras';

  @override
  String get simulatorSubtitle =>
      'NEXO mira el año completo, no solo el saldo de hoy.';

  @override
  String get simulatorNameLabel => '¿Qué quieren comprar?';

  @override
  String get simulatorDefaultName => 'Compra';

  @override
  String get simulatorAmountLabel => 'Valor';

  @override
  String get simulatorFromAccount => 'Desde una cuenta';

  @override
  String get simulatorWithCard => 'Con tarjeta';

  @override
  String get simulatorInstallments => 'Cuotas';

  @override
  String get simulatorRate => 'Interés mensual %';

  @override
  String get simulatorExtraLabel => 'Gastos asociados (envío, instalación…)';

  @override
  String get simulatorDateLabel => '¿Cuándo?';

  @override
  String get simulatorRun => 'Simular';

  @override
  String get simulatorErrorInvalid =>
      'Revisen el valor, las cuotas (1 a 48) y el interés (0 a 10 %).';

  @override
  String get simulatorErrorInstallments => 'Entre 1 y 48';

  @override
  String get simulatorErrorRate => 'Entre 0 y 10';

  @override
  String simulatorTotal(String amount) {
    return 'Costo total: $amount';
  }

  @override
  String simulatorMonthly(String amount) {
    return 'cuota de $amount';
  }

  @override
  String simulatorInterest(String amount) {
    return '$amount de intereses';
  }

  @override
  String get simulatorNowTitle => 'Comprar en la fecha elegida';

  @override
  String simulatorTouchesReserved(String amount) {
    return 'Tocaría $amount de lo reservado para metas y montos libres.';
  }

  @override
  String get simulatorLaterTitle => 'Comprar más adelante';

  @override
  String get simulatorLaterNotNeeded => 'No hace falta esperar.';

  @override
  String simulatorLaterDate(String date) {
    return 'Desde el $date se puede sin tocar lo reservado.';
  }

  @override
  String get simulatorLaterNone =>
      'En el próximo año no hay una fecha en que alcance sin tocar lo reservado.';

  @override
  String get simulatorAdjustTitle => 'Ajustando otros gastos';

  @override
  String get simulatorAdjustNotNeeded => 'No hace falta ajustar nada.';

  @override
  String simulatorAdjustCut(String amount, int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: 'Gastar $amount menos al mes durante $months meses:',
      one: 'Gastar $amount menos este mes:',
    );
    return '$_temp0';
  }

  @override
  String simulatorAdjustCategory(String category, String amount) {
    return '$category: $amount menos al mes';
  }

  @override
  String get simulatorAdjustNotEnough =>
      'Ni recortando a la mitad lo flexible alcanza.';

  @override
  String get simulatorHelp =>
      'Es una simulación con sus datos de hoy; no compra ni reserva nada.';

  @override
  String get accountCategoryMonthlyBudget => 'Presupuesto mensual';

  @override
  String get accountCategorySavings => 'Ahorros';

  @override
  String get accountCategoryOther => 'Otras';

  @override
  String get accountCategoryLabel => 'Categoría';

  @override
  String get accountCategoryHelp =>
      'Ordena tus cuentas: primero el presupuesto mensual, luego los ahorros y después las demás.';

  @override
  String get accountCategoryNameLabel => 'Nombre de la categoría (opcional)';

  @override
  String get accountCategoryNameHint => 'Por ejemplo, Viajes';

  @override
  String get financeErrorAccountCategory =>
      'Elige una categoría válida; el nombre puede tener hasta 30 caracteres.';

  @override
  String get accountEdit => 'Editar cuenta';

  @override
  String get accountEditTitle => 'Editar cuenta';

  @override
  String get accountEditSubtitle =>
      'Cambia el nombre, el banco o la categoría.';

  @override
  String get accountEditHelp =>
      'El saldo y los movimientos no cambian. Para corregir el saldo usa «Actualizar saldo».';

  @override
  String get accountSave => 'Guardar cambios';

  @override
  String get accountSaved => 'Cuenta actualizada';

  @override
  String get homeAccountsTitle => 'Cuentas';

  @override
  String get profileOpen => 'Ver su perfil';

  @override
  String get profileNoName => 'Su perfil';

  @override
  String appVersionLabel(String version) {
    return 'NEXO · versión $version';
  }

  @override
  String get profileTitle => 'Perfil';

  @override
  String get profileSubtitle => 'Así los ven en el hogar.';

  @override
  String get profileLocal =>
      'Están usando NEXO sin cuenta, solo en este teléfono.';

  @override
  String get profilePhotoAdd => 'Elegir foto';

  @override
  String get profilePhotoChange => 'Cambiar foto';

  @override
  String get profilePhotoRemove => 'Quitar foto';

  @override
  String get profilePhotoSaved => 'Foto actualizada';

  @override
  String get profilePhotoRemoved => 'Foto quitada';

  @override
  String get profilePhotoInvalid =>
      'No se pudo leer esa imagen. Prueben con otra foto.';

  @override
  String get profilePhotoError =>
      'No se pudo guardar la foto. Inténtenlo de nuevo.';

  @override
  String get profilePhotoLoadError => 'No se pudo cargar la foto.';

  @override
  String get loansTitle => 'Préstamos';

  @override
  String get loansSubtitle =>
      'Dinero que prestaron y lo que falta por recuperar.';

  @override
  String get loansAdd => 'Registrar préstamo';

  @override
  String get loansEmptyTitle => 'Sin préstamos';

  @override
  String get loansEmptyMessage =>
      'Cuando presten dinero, regístrenlo aquí: NEXO lo cuenta como dinero por cobrar, no como gasto.';

  @override
  String get loansLent => 'Prestado';

  @override
  String get loansPending => 'Por recuperar';

  @override
  String get loansRecovered => 'Recuperado';

  @override
  String loansOverdueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vencidos',
      one: '1 vencido',
      zero: 'Ninguno vencido',
    );
    return '$_temp0';
  }

  @override
  String get loansSectionOverdue => 'Vencidos';

  @override
  String get loansSectionActive => 'Activos';

  @override
  String get loansSectionFinished => 'Finalizados';

  @override
  String get loanStatusActive => 'Activo';

  @override
  String get loanStatusPartial => 'Parcialmente recuperado';

  @override
  String get loanStatusOverdue => 'Vencido';

  @override
  String get loanStatusRepaid => 'Recuperado';

  @override
  String get loanStatusCancelled => 'Cancelado';

  @override
  String get loanInitial => 'Valor inicial';

  @override
  String loanLentOn(String date) {
    return 'Prestado: $date';
  }

  @override
  String loanDueOn(String date) {
    return 'Devolución: $date';
  }

  @override
  String get loanNoDue => 'Sin fecha de devolución';

  @override
  String get loanFormTitle => 'Nuevo préstamo';

  @override
  String get loanFormSubtitle =>
      'El dinero sale de la cuenta que elijan y queda como dinero por cobrar.';

  @override
  String get loanEditTitle => 'Editar préstamo';

  @override
  String get loanEditSubtitle =>
      'El valor y la fecha no cambian: para corregirlos, cancelen el préstamo y regístrenlo de nuevo. Si el dinero salió de otra cuenta, cámbienla en «Sale de».';

  @override
  String get loanBorrowerLabel => 'Persona';

  @override
  String get loanBorrowerHint => '¿A quién le prestaron?';

  @override
  String get loanAmountLabel => 'Valor prestado';

  @override
  String get loanSourceLabel => 'Sale de';

  @override
  String get loanLentOnLabel => 'Prestado el';

  @override
  String get loanDueLabel => 'Devolución';

  @override
  String get loanDueClear => 'Quitar fecha';

  @override
  String get loanDescriptionLabel => 'Descripción';

  @override
  String get loanDescriptionHint => 'Por ejemplo, arreglo del carro';

  @override
  String get loanNotesLabel => 'Notas';

  @override
  String get loanSave => 'Registrar préstamo';

  @override
  String get loanSaveChanges => 'Guardar cambios';

  @override
  String get loanCreated => 'Préstamo registrado';

  @override
  String get loanUpdated => 'Préstamo actualizado';

  @override
  String loanFromTransaction(String description, String amount, String date) {
    return 'Se usa el movimiento «$description» ($amount, $date): deja de contar como gasto.';
  }

  @override
  String get loanRepay => 'Registrar abono';

  @override
  String loanRepayTitle(String name) {
    return 'Abono de $name';
  }

  @override
  String loanRepaySubtitle(String amount) {
    return 'Falta $amount. El dinero vuelve a la cuenta de la que salió el préstamo y no cuenta como ingreso del mes.';
  }

  @override
  String get loanRepayAmountLabel => 'Valor recibido';

  @override
  String get loanRepayAll => 'Pagó todo';

  @override
  String get loanRepayAccountLabel => 'Vuelve a';

  @override
  String get loanRepayDateLabel => 'Fecha';

  @override
  String get loanRepaySave => 'Guardar abono';

  @override
  String get loanRepaid => 'Abono registrado';

  @override
  String get loanEdit => 'Editar';

  @override
  String get loanCancel => 'Cancelar préstamo';

  @override
  String get loanCancelConfirmTitle => '¿Cancelar este préstamo?';

  @override
  String loanCancelConfirmMessage(String account) {
    return 'Úsenlo si lo registraron por error: se anula el desembolso y el dinero vuelve al saldo de $account. Queda en el historial.';
  }

  @override
  String get loanCancelled => 'Préstamo cancelado';

  @override
  String get loanHistory => 'Historial';

  @override
  String get loanEventCreated => 'Préstamo registrado';

  @override
  String get loanEventDisbursed => 'Desembolso';

  @override
  String get loanEventRepayment => 'Abono';

  @override
  String get loanEventRepaymentReversed => 'Abono anulado';

  @override
  String get loanEventUpdated => 'Datos cambiados';

  @override
  String get loanEventCancelled => 'Préstamo cancelado';

  @override
  String get loanEventReversed => 'Anulado';

  @override
  String get loanReverseConfirmTitle => '¿Anular este abono?';

  @override
  String get loanReverseConfirmMessage =>
      'Se anula su movimiento y lo pendiente vuelve a subir. Queda en el historial.';

  @override
  String get loanReverseAction => 'Anular abono';

  @override
  String get loanReversed => 'Abono anulado';

  @override
  String get loanSourceAccount => 'Cuenta de origen';

  @override
  String get loanNotes => 'Notas';

  @override
  String get loanErrorBorrower =>
      'Escriban el nombre de la persona (hasta 60 caracteres).';

  @override
  String get loanErrorDueDate =>
      'La devolución no puede ser antes del préstamo.';

  @override
  String get loanErrorOverPending =>
      'El abono no puede ser mayor a lo que falta.';

  @override
  String get loanErrorNotActive =>
      'Este préstamo ya está recuperado o cancelado.';

  @override
  String get loanErrorHasRepayments =>
      'Tiene abonos: anúlenlos antes de cancelarlo.';

  @override
  String get loanErrorNotFound => 'No se encontró el préstamo.';

  @override
  String get loanErrorText =>
      'La descripción o las notas son demasiado largas.';

  @override
  String get loanErrorNoAccounts => 'Primero añadan una cuenta.';

  @override
  String get transactionToLoan => 'Fue un préstamo';

  @override
  String get transactionToRepayment => 'Es la devolución de un préstamo';

  @override
  String transactionLoanLink(String name) {
    return 'Préstamo de $name';
  }

  @override
  String get transactionKindLoanOut => 'Préstamo';

  @override
  String get transactionKindLoanIn => 'Abono de préstamo';

  @override
  String get loansNoneOpen => 'No hay préstamos con dinero por recuperar.';

  @override
  String projectionReceivables(
    String total,
    String probable,
    String unconfirmed,
  ) {
    return 'Por recuperar: $total. $probable tiene fecha de devolución; $unconfirmed está vencido o sin fecha. No se suma al saldo.';
  }

  @override
  String get loanErrorPickAccount => 'Elijan una cuenta.';

  @override
  String homeSpendUntil(String date) {
    return 'Pueden gastar hasta el $date';
  }

  @override
  String get homeSpendNext30 => 'Pueden gastar en los próximos 30 días';

  @override
  String homeSpendPerDay(String amount, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days días',
      one: '1 día',
    );
    return 'Unos $amount por día durante $_temp0';
  }

  @override
  String get homeTodayTitle => 'Para hoy';

  @override
  String get homeTodayEmpty => 'Todo al día: nada pendiente por hoy';

  @override
  String get homeTodayBankHint => 'Confirmen o descarten los movimientos';

  @override
  String homeTodayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pendientes',
      one: '1 pendiente',
    );
    return '$_temp0';
  }

  @override
  String get quickCategoryAuto => 'Automática';

  @override
  String get quickErase => 'Borrar';

  @override
  String activityMonthIn(String month) {
    return 'Entró en $month';
  }

  @override
  String activityMonthOut(String month) {
    return 'Salió en $month';
  }

  @override
  String get filterCategory => 'Categoría';

  @override
  String get analysisProjectionTitle => 'Próximos 30 días';

  @override
  String get analysisAskTitle => 'Pregúntenle a NEXO';

  @override
  String get analysisSoon => 'Pronto';

  @override
  String get amountHidden => 'Cifra oculta';

  @override
  String get homeHideAmounts => 'Ocultar cifras';

  @override
  String get homeShowAmounts => 'Mostrar cifras';

  @override
  String get homeAvatarsLabel => 'Ajustes y perfil';

  @override
  String get homePaceGood => 'Van a buen ritmo';

  @override
  String get homePaceAhead => 'Van más rápido que el mes';

  @override
  String get homePaceOver => 'Se pasaron del presupuesto';

  @override
  String homeBudgetSpent(String spent, String limit) {
    return 'Gastado $spent de $limit';
  }

  @override
  String homeCardsLine(String available, String debt) {
    return 'Disponible $available · Deuda de tarjetas $debt';
  }

  @override
  String accountDigitsShort(String digits) {
    return '•• $digits';
  }

  @override
  String get quickCurrencyCop => 'Pesos colombianos';

  @override
  String get quickChooseAccount => 'Elegir cuenta';

  @override
  String get quickOptional => 'Opcional';

  @override
  String get quickAddNote => '+ Nota';

  @override
  String get quickNoteTitle => 'Nota';

  @override
  String get quickTransferNeedsAccount => 'Añadan otra cuenta';

  @override
  String get filterAccount => 'Cuenta';

  @override
  String get filterAllCategories => 'Todas las categorías';

  @override
  String get filterAllAccounts => 'Todas las cuentas';

  @override
  String get activityChooseMonth => 'Elegir mes';

  @override
  String get bankReviewOpen => 'Revisar';

  @override
  String get detailDistributeHelp =>
      'Reparte el ingreso entre pagos, metas y gastos';

  @override
  String get detailTransferHelp => 'Movieron plata entre sus propias cuentas';

  @override
  String get detailLoanHelp => 'Se registra como dinero por recuperar';

  @override
  String get detailRepaymentHelp => 'Les devolvieron uno o varios préstamos';

  @override
  String get detailAddNote => 'Añadir';

  @override
  String get planTabPayments => 'Pagos';

  @override
  String planMonthLeft(String month, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'quedan $days días',
      one: 'queda 1 día',
      zero: 'último día',
    );
    return '$month · $_temp0';
  }

  @override
  String get planBudgetSpent => 'Gastado del presupuesto';

  @override
  String planOf(String amount) {
    return 'de $amount';
  }

  @override
  String planBudgetCanSpend(String amount) {
    return 'Pueden gastar $amount más este mes';
  }

  @override
  String get planPaymentsMonthly => 'Pagos fijos al mes';

  @override
  String planNextPayment(String name, String when) {
    return 'Próximo: $name · $when';
  }

  @override
  String get planGoalsSaved => 'Ahorrado en metas';

  @override
  String get analysisLeft => 'Quedó';

  @override
  String analysisComparison(String amount, String month) {
    return 'Gastaron $amount que en $month.';
  }

  @override
  String analysisLess(int percent) {
    return '$percent % menos';
  }

  @override
  String analysisMore(int percent) {
    return '$percent % más';
  }

  @override
  String analysisSame(String month) {
    return 'Gastaron lo mismo que en $month.';
  }

  @override
  String get analysisWhereTitle => 'En qué se fue';

  @override
  String get analysisNoSpending => 'Este mes no tiene gastos registrados.';

  @override
  String analysisCategoryShare(String amount, int percent) {
    return '$amount · $percent %';
  }

  @override
  String analysisLowestOn(String date, String amount) {
    return 'El $date quedarían en $amount';
  }

  @override
  String get analysisSimulatorTitle => '¿Nos alcanza?';

  @override
  String get analysisSimulatorEntry => 'Simular una compra';

  @override
  String get analysisAskSoon => 'Llega más adelante';

  @override
  String get settingsMoney => 'Dinero';

  @override
  String get settingsApp => 'App';

  @override
  String get profileCardHelp => 'Nombre, foto y correo';

  @override
  String get settingsPinActive => 'Activo';

  @override
  String get bankEmailRow => 'Correo del banco';

  @override
  String get accountMoreDetails => 'Más detalles (cupo)';

  @override
  String get formMoreDetails => 'Más detalles';

  @override
  String get loanMoreDetails => 'Más detalles (descripción y notas)';

  @override
  String get formTemplates => 'Plantillas';

  @override
  String get transactionSourceAccountLabel => 'Cuenta de origen';

  @override
  String get transactionIncomeAccountLabel => 'Entró a';

  @override
  String get transactionEdit => 'Editar movimiento';

  @override
  String get transactionEditTitle => 'Editar movimiento';

  @override
  String get transactionEditSave => 'Guardar cambios';

  @override
  String get transactionEdited => 'Movimiento actualizado';

  @override
  String get transactionBankLocked =>
      'Llegó del banco: el valor y la fecha no cambian, solo la cuenta.';

  @override
  String get financeErrorNotEditable =>
      'Solo se pueden editar ingresos y gastos vigentes.';

  @override
  String get financeErrorImportedLocked =>
      'Este movimiento llegó del banco: solo se puede cambiar su cuenta.';

  @override
  String get financeErrorLinkedMovement =>
      'Este movimiento está ligado a un pago fijo, un ingreso esperado o un reparto: su valor no se puede cambiar.';

  @override
  String get availableBalanceBudget => 'En el presupuesto mensual';

  @override
  String get availableScopeNote =>
      'Solo cuentan las cuentas de Presupuesto mensual. Lo ahorrado en metas se cubre primero con las demás cuentas.';

  @override
  String get analysisByAccountTitle => 'De dónde salió';

  @override
  String analysisAccountShare(String category, int percent) {
    return '$category · $percent %';
  }

  @override
  String get balanceAsOfLabel => 'Saldo al';

  @override
  String transactionBeforeConfirmed(String account, String date) {
    return 'Esta fecha es anterior al saldo confirmado de $account ($date): NEXO la da por incluida y no cambiará ese saldo. Si era el saldo inicial, cambien su fecha en «Actualizar saldo».';
  }

  @override
  String transactionInConfirmedBalance(String account, String date) {
    return 'Es anterior al saldo confirmado de $account ($date), así que ya está incluido en ese saldo y no lo cambia. Si era el saldo inicial, cambien su fecha en «Actualizar saldo».';
  }

  @override
  String get loanErrorNotSourceAccount =>
      'El abono tiene que volver a la cuenta de la que salió el préstamo.';

  @override
  String get loanErrorAmountMismatch =>
      'Lo repartido tiene que sumar el valor del ingreso.';

  @override
  String get loanIncomeTitle => 'Devolución de préstamos';

  @override
  String get loanIncomeSave => 'Guardar devolución';

  @override
  String loanIncomeSubtitle(String description, String amount, String date) {
    return 'Repartan «$description» ($amount, $date) entre los préstamos que les pagaron. Deja de contar como ingreso y cada parte vuelve a la cuenta de la que salió su préstamo.';
  }

  @override
  String loanIncomeLoanInfo(String pending, String account) {
    return 'Falta $pending · vuelve a $account';
  }

  @override
  String loanIncomeShareMessage(String pending) {
    return 'Cuánto de este ingreso es para este préstamo. Falta $pending; con 0 se quita.';
  }

  @override
  String loanIncomeLeft(String amount) {
    return 'Falta repartir $amount.';
  }

  @override
  String loanIncomeOver(String amount) {
    return 'Se pasaron por $amount: quiten de algún préstamo.';
  }

  @override
  String get loanIncomeComplete => 'Ya está repartido todo el ingreso.';

  @override
  String loanIncomeDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count abonos registrados',
      one: 'Abono registrado',
    );
    return '$_temp0';
  }

  @override
  String get financeErrorLoanMovement =>
      'Es un movimiento de un préstamo: se corrige desde el préstamo (anulando el abono o cancelando el préstamo).';

  @override
  String get financeErrorHasDistribution =>
      'Este ingreso tiene un reparto aprobado: no se puede eliminar.';

  @override
  String get financeErrorHasLaterPayment =>
      'Este movimiento pagó un pago fijo que ya tiene pagos posteriores: no se puede eliminar.';

  @override
  String get financeErrorNotSplittable =>
      'Solo se dividen ingresos o gastos vigentes que no pagaron un pago fijo ni tienen un reparto.';

  @override
  String get financeErrorSplitMismatch =>
      'Las partes tienen que sumar exactamente el valor del movimiento.';

  @override
  String get financeErrorInvalidParts =>
      'Revisen las cuentas: hasta 10 y sin repetir (al dividir, al menos 2).';

  @override
  String get financeErrorSplitLocked =>
      'Es una parte de un movimiento dividido: cambien la división.';

  @override
  String get transactionDelete => 'Eliminar movimiento';

  @override
  String get transactionDeleteConfirmTitle => '¿Eliminar este movimiento?';

  @override
  String transactionDeleteConfirmMessage(String description, String amount) {
    return '«$description» por $amount deja de contar en los saldos, el presupuesto y las estadísticas, y sale de Actividad.';
  }

  @override
  String get transactionDeleteTransfer =>
      'Se eliminan todas las partes de la transferencia.';

  @override
  String transactionDeleteSplit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se eliminan sus $count partes.',
      one: 'Se elimina su parte.',
    );
    return '$_temp0';
  }

  @override
  String get transactionDeleteBank =>
      'Vino del banco: no vuelve a aparecer al sincronizar.';

  @override
  String get transactionDeleteAction => 'Eliminar';

  @override
  String get transactionDeleteDone => 'Movimiento eliminado';

  @override
  String get transactionLoanDeleteHelp =>
      'Es de un préstamo: para corregirlo, ábranlo desde el préstamo.';

  @override
  String get transactionDateTimeLabel => 'Fecha y hora';

  @override
  String transactionDateTimeValue(String day, String time) {
    return '$day, $time';
  }

  @override
  String get transactionArrivedLabel => 'Llegó a NEXO';

  @override
  String get splitAction => 'Dividir entre cuentas';

  @override
  String get splitChange => 'Cambiar división';

  @override
  String get splitHelp => 'Que varias cuentas pongan parte de este valor.';

  @override
  String splitMessage(String total) {
    return 'Toquen cada cuenta que pone plata: toma lo que falta y luego pueden cambiar el valor (0 la quita). Total: $total.';
  }

  @override
  String splitShareTitle(String account) {
    return 'Lo que pone $account';
  }

  @override
  String get splitShareLabel => 'Valor';

  @override
  String splitLeft(String amount) {
    return 'Falta repartir $amount.';
  }

  @override
  String splitOver(String amount) {
    return 'Se pasaron por $amount: quiten de alguna cuenta.';
  }

  @override
  String get splitComplete => 'Ya está repartido todo el valor.';

  @override
  String splitMinimum(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Elijan al menos $count cuentas.',
      one: 'Elijan al menos una cuenta.',
    );
    return '$_temp0';
  }

  @override
  String get splitDone => 'Listo';

  @override
  String get splitSaved => 'División guardada';

  @override
  String splitPartsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dividido entre $count cuentas',
      one: 'De una cuenta',
    );
    return '$_temp0';
  }

  @override
  String splitAccounts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cuentas',
      one: '1 cuenta',
    );
    return '$_temp0';
  }

  @override
  String get quickSplit => 'Dividir';

  @override
  String get quickSplitMismatch =>
      'Las partes no suman el valor: vuelvan a dividir.';

  @override
  String transferFromManyLabel(String account) {
    return 'Desde $account';
  }
}
