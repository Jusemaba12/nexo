import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'language/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @appName.
  ///
  /// In es, this message translates to:
  /// **'NEXO'**
  String get appName;

  /// No description provided for @tabHome.
  ///
  /// In es, this message translates to:
  /// **'Inicio'**
  String get tabHome;

  /// No description provided for @tabActivity.
  ///
  /// In es, this message translates to:
  /// **'Actividad'**
  String get tabActivity;

  /// No description provided for @tabIntelligence.
  ///
  /// In es, this message translates to:
  /// **'Inteligencia'**
  String get tabIntelligence;

  /// No description provided for @tabGoals.
  ///
  /// In es, this message translates to:
  /// **'Metas'**
  String get tabGoals;

  /// No description provided for @tabSettings.
  ///
  /// In es, this message translates to:
  /// **'Ajustes'**
  String get tabSettings;

  /// No description provided for @openSettings.
  ///
  /// In es, this message translates to:
  /// **'Abrir ajustes'**
  String get openSettings;

  /// No description provided for @profileAvatar.
  ///
  /// In es, this message translates to:
  /// **'Perfil del hogar'**
  String get profileAvatar;

  /// No description provided for @homeGreeting.
  ///
  /// In es, this message translates to:
  /// **'Hola'**
  String get homeGreeting;

  /// No description provided for @homeNoDataSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay datos para resumir su mes'**
  String get homeNoDataSubtitle;

  /// No description provided for @homeSummaryEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Su resumen financiero'**
  String get homeSummaryEmptyTitle;

  /// No description provided for @homeSummaryEmptyMessage.
  ///
  /// In es, this message translates to:
  /// **'Cuando registren el saldo inicial o llegue el primer movimiento del banco, aquí verán cuánto tienen, cuánto está comprometido y cuánto pueden gastar.'**
  String get homeSummaryEmptyMessage;

  /// No description provided for @activityEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay movimientos'**
  String get activityEmptyTitle;

  /// No description provided for @activityEmptyMessage.
  ///
  /// In es, this message translates to:
  /// **'Los ingresos, gastos y transferencias aparecerán aquí cuando conecten el correo del banco o importen un extracto.'**
  String get activityEmptyMessage;

  /// No description provided for @intelligenceEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'NEXO necesita datos para ayudar'**
  String get intelligenceEmptyTitle;

  /// No description provided for @intelligenceEmptyMessage.
  ///
  /// In es, this message translates to:
  /// **'Cuando haya movimientos, aquí encontrarán recomendaciones para aprobar, simulaciones de compra y el chat financiero. NEXO prepara; ustedes deciden.'**
  String get intelligenceEmptyMessage;

  /// No description provided for @goalsEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Sin metas por ahora'**
  String get goalsEmptyTitle;

  /// No description provided for @goalsEmptyMessage.
  ///
  /// In es, this message translates to:
  /// **'Fondo de emergencias, viajes, vivienda, vehículo… Podrán crear metas y ver cuánto aportar cada mes para llegar a tiempo.'**
  String get goalsEmptyMessage;

  /// No description provided for @settingsPreferences.
  ///
  /// In es, this message translates to:
  /// **'Preferencias'**
  String get settingsPreferences;

  /// No description provided for @settingsAppearance.
  ///
  /// In es, this message translates to:
  /// **'Apariencia'**
  String get settingsAppearance;

  /// No description provided for @settingsUpcoming.
  ///
  /// In es, this message translates to:
  /// **'Las cuentas del banco y las notificaciones aparecerán aquí a medida que se activen.'**
  String get settingsUpcoming;

  /// No description provided for @appearanceDark.
  ///
  /// In es, this message translates to:
  /// **'Oscuro'**
  String get appearanceDark;

  /// No description provided for @appearanceLight.
  ///
  /// In es, this message translates to:
  /// **'Claro'**
  String get appearanceLight;

  /// No description provided for @appearanceSystem.
  ///
  /// In es, this message translates to:
  /// **'Como el teléfono'**
  String get appearanceSystem;

  /// No description provided for @loading.
  ///
  /// In es, this message translates to:
  /// **'Cargando'**
  String get loading;

  /// No description provided for @retry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get retry;

  /// No description provided for @genericError.
  ///
  /// In es, this message translates to:
  /// **'Algo salió mal. Inténtenlo de nuevo.'**
  String get genericError;

  /// No description provided for @saveError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar.'**
  String get saveError;

  /// No description provided for @errorNetwork.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión. Revisen su internet e inténtenlo de nuevo.'**
  String get errorNetwork;

  /// No description provided for @aiErrorDailyLimit.
  ///
  /// In es, this message translates to:
  /// **'Hoy ya usaron NEXO Intelligence el máximo de veces. Mañana vuelve a estar disponible.'**
  String get aiErrorDailyLimit;

  /// No description provided for @aiErrorRateLimited.
  ///
  /// In es, this message translates to:
  /// **'Demasiadas consultas seguidas. Esperen un momento.'**
  String get aiErrorRateLimited;

  /// No description provided for @aiErrorBusy.
  ///
  /// In es, this message translates to:
  /// **'La IA está saturada. Inténtenlo en unos minutos.'**
  String get aiErrorBusy;

  /// No description provided for @settingsSecurity.
  ///
  /// In es, this message translates to:
  /// **'Seguridad'**
  String get settingsSecurity;

  /// No description provided for @settingsPinLock.
  ///
  /// In es, this message translates to:
  /// **'Bloqueo con PIN'**
  String get settingsPinLock;

  /// No description provided for @settingsPinLockOn.
  ///
  /// In es, this message translates to:
  /// **'PIN de {length} dígitos. NEXO lo pide al abrirse y tras un minuto fuera.'**
  String settingsPinLockOn(int length);

  /// No description provided for @settingsBiometricUnlock.
  ///
  /// In es, this message translates to:
  /// **'Desbloquear con {method}'**
  String settingsBiometricUnlock(String method);

  /// No description provided for @settingsChangePin.
  ///
  /// In es, this message translates to:
  /// **'Cambiar PIN'**
  String get settingsChangePin;

  /// No description provided for @biometricFaceId.
  ///
  /// In es, this message translates to:
  /// **'Face ID'**
  String get biometricFaceId;

  /// No description provided for @biometricTouchId.
  ///
  /// In es, this message translates to:
  /// **'Touch ID'**
  String get biometricTouchId;

  /// No description provided for @biometricFace.
  ///
  /// In es, this message translates to:
  /// **'rostro'**
  String get biometricFace;

  /// No description provided for @biometricFingerprint.
  ///
  /// In es, this message translates to:
  /// **'huella'**
  String get biometricFingerprint;

  /// No description provided for @biometricOther.
  ///
  /// In es, this message translates to:
  /// **'huella o rostro'**
  String get biometricOther;

  /// No description provided for @lockTitle.
  ///
  /// In es, this message translates to:
  /// **'NEXO está bloqueado'**
  String get lockTitle;

  /// No description provided for @lockSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Escriban su PIN para entrar'**
  String get lockSubtitle;

  /// No description provided for @lockUseBiometrics.
  ///
  /// In es, this message translates to:
  /// **'Usar {method}'**
  String lockUseBiometrics(String method);

  /// No description provided for @lockBiometricReason.
  ///
  /// In es, this message translates to:
  /// **'Desbloquear NEXO'**
  String get lockBiometricReason;

  /// No description provided for @lockBiometricEnableReason.
  ///
  /// In es, this message translates to:
  /// **'Confirmen para usarlo al desbloquear NEXO'**
  String get lockBiometricEnableReason;

  /// No description provided for @lockForgotPin.
  ///
  /// In es, this message translates to:
  /// **'¿Olvidaron el PIN?'**
  String get lockForgotPin;

  /// No description provided for @lockForgotPinTitle.
  ///
  /// In es, this message translates to:
  /// **'Si olvidan el PIN'**
  String get lockForgotPinTitle;

  /// No description provided for @lockForgotPinMessage.
  ///
  /// In es, this message translates to:
  /// **'El PIN solo existe en este teléfono y NEXO no puede recuperarlo. Si lo olvidaron, desvinculen el teléfono: tendrán que entrar otra vez con un código en su correo y crear un PIN nuevo. Los datos del hogar no se pierden.'**
  String get lockForgotPinMessage;

  /// No description provided for @lockLoadError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo leer el bloqueo de este teléfono.'**
  String get lockLoadError;

  /// No description provided for @pinDigits.
  ///
  /// In es, this message translates to:
  /// **'{count} de {total} dígitos'**
  String pinDigits(int count, int total);

  /// No description provided for @pinDelete.
  ///
  /// In es, this message translates to:
  /// **'Borrar'**
  String get pinDelete;

  /// No description provided for @pinWrong.
  ///
  /// In es, this message translates to:
  /// **'{remaining, plural, =1{PIN incorrecto. Queda 1 intento antes de tener que esperar.} other{PIN incorrecto. Quedan {remaining} intentos antes de tener que esperar.}}'**
  String pinWrong(int remaining);

  /// No description provided for @pinWaitSeconds.
  ///
  /// In es, this message translates to:
  /// **'{seconds, plural, =1{Demasiados intentos. Esperen 1 segundo.} other{Demasiados intentos. Esperen {seconds} segundos.}}'**
  String pinWaitSeconds(int seconds);

  /// No description provided for @pinWaitMinutes.
  ///
  /// In es, this message translates to:
  /// **'{minutes, plural, =1{Demasiados intentos. Esperen 1 minuto.} other{Demasiados intentos. Esperen {minutes} minutos.}}'**
  String pinWaitMinutes(int minutes);

  /// No description provided for @pinInvalid.
  ///
  /// In es, this message translates to:
  /// **'El PIN debe tener {length} dígitos.'**
  String pinInvalid(int length);

  /// No description provided for @pinWeak.
  ///
  /// In es, this message translates to:
  /// **'Ese PIN es fácil de adivinar. Eviten los números repetidos o seguidos.'**
  String get pinWeak;

  /// No description provided for @pinMismatch.
  ///
  /// In es, this message translates to:
  /// **'Los PIN no coinciden. Escriban el nuevo otra vez.'**
  String get pinMismatch;

  /// No description provided for @biometricsCancelled.
  ///
  /// In es, this message translates to:
  /// **'No se pudo comprobar. Usen el PIN.'**
  String get biometricsCancelled;

  /// No description provided for @biometricsUnavailable.
  ///
  /// In es, this message translates to:
  /// **'Este teléfono no tiene huella ni rostro configurados.'**
  String get biometricsUnavailable;

  /// No description provided for @pinChangeTitle.
  ///
  /// In es, this message translates to:
  /// **'Cambiar PIN'**
  String get pinChangeTitle;

  /// No description provided for @pinStepCurrent.
  ///
  /// In es, this message translates to:
  /// **'Escriban su PIN actual'**
  String get pinStepCurrent;

  /// No description provided for @pinStepNew.
  ///
  /// In es, this message translates to:
  /// **'Escriban un PIN nuevo de {length} dígitos'**
  String pinStepNew(int length);

  /// No description provided for @pinStepConfirm.
  ///
  /// In es, this message translates to:
  /// **'Repitan el PIN nuevo'**
  String get pinStepConfirm;

  /// No description provided for @pinChanged.
  ///
  /// In es, this message translates to:
  /// **'PIN cambiado'**
  String get pinChanged;

  /// No description provided for @homeGreetingName.
  ///
  /// In es, this message translates to:
  /// **'Hola, {name}'**
  String homeGreetingName(String name);

  /// No description provided for @signInTitle.
  ///
  /// In es, this message translates to:
  /// **'Entrar a NEXO'**
  String get signInTitle;

  /// No description provided for @signInSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Les enviaremos un código al correo. Cada miembro del hogar entra con el suyo.'**
  String get signInSubtitle;

  /// No description provided for @signInCodeSent.
  ///
  /// In es, this message translates to:
  /// **'Escriban el código que llegó a {email}. Si no lo ven, revisen el correo no deseado.'**
  String signInCodeSent(String email);

  /// No description provided for @signInEmail.
  ///
  /// In es, this message translates to:
  /// **'Correo'**
  String get signInEmail;

  /// No description provided for @signInEmailInvalid.
  ///
  /// In es, this message translates to:
  /// **'Escriban un correo válido.'**
  String get signInEmailInvalid;

  /// No description provided for @signInCode.
  ///
  /// In es, this message translates to:
  /// **'Código'**
  String get signInCode;

  /// No description provided for @signInCodeInvalid.
  ///
  /// In es, this message translates to:
  /// **'El código tiene entre 6 y 10 dígitos.'**
  String get signInCodeInvalid;

  /// No description provided for @signInSend.
  ///
  /// In es, this message translates to:
  /// **'Enviar código'**
  String get signInSend;

  /// No description provided for @signInVerify.
  ///
  /// In es, this message translates to:
  /// **'Entrar'**
  String get signInVerify;

  /// No description provided for @signInSendError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo enviar el código. Revisen el correo y la conexión e inténtenlo de nuevo.'**
  String get signInSendError;

  /// No description provided for @signInVerifyError.
  ///
  /// In es, this message translates to:
  /// **'El código no es correcto o caducó. Revísenlo o pidan otro.'**
  String get signInVerifyError;

  /// No description provided for @signInChangeEmail.
  ///
  /// In es, this message translates to:
  /// **'Usar otro correo'**
  String get signInChangeEmail;

  /// No description provided for @signOut.
  ///
  /// In es, this message translates to:
  /// **'Cerrar sesión'**
  String get signOut;

  /// No description provided for @cancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @welcomeTitle.
  ///
  /// In es, this message translates to:
  /// **'Bienvenidos a NEXO'**
  String get welcomeTitle;

  /// No description provided for @welcomeIntro.
  ///
  /// In es, this message translates to:
  /// **'Antes de empezar: con qué nombre los verá su hogar y cómo usa NEXO sus datos.'**
  String get welcomeIntro;

  /// No description provided for @welcomeNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Su nombre'**
  String get welcomeNameLabel;

  /// No description provided for @welcomeNameHint.
  ///
  /// In es, this message translates to:
  /// **'Como los llama su pareja'**
  String get welcomeNameHint;

  /// No description provided for @welcomeNameRequired.
  ///
  /// In es, this message translates to:
  /// **'Escriban su nombre.'**
  String get welcomeNameRequired;

  /// No description provided for @welcomeDataTitle.
  ///
  /// In es, this message translates to:
  /// **'Sus datos en NEXO'**
  String get welcomeDataTitle;

  /// No description provided for @welcomeShared.
  ///
  /// In es, this message translates to:
  /// **'Los movimientos, presupuestos y metas del hogar los ven todos sus miembros. Cada cuenta bancaria conserva su titular.'**
  String get welcomeShared;

  /// No description provided for @welcomeStorage.
  ///
  /// In es, this message translates to:
  /// **'Se guardan en el servidor de NEXO (Supabase), protegidos para que solo los vea su hogar. NEXO nunca pide ni guarda contraseñas del banco.'**
  String get welcomeStorage;

  /// No description provided for @welcomeAi.
  ///
  /// In es, this message translates to:
  /// **'Cuando usen NEXO Intelligence, a la IA solo se envía lo necesario: importes, fechas y categorías, nunca números de cuenta ni documentos.'**
  String get welcomeAi;

  /// No description provided for @welcomeApproval.
  ///
  /// In es, this message translates to:
  /// **'NEXO prepara y ustedes deciden: no mueve dinero ni cambia su plan sin su aprobación.'**
  String get welcomeApproval;

  /// No description provided for @welcomeRights.
  ///
  /// In es, this message translates to:
  /// **'Tienen derecho a conocer, corregir y pedir que se borren sus datos (Ley 1581 de 2012).'**
  String get welcomeRights;

  /// No description provided for @welcomeAccept.
  ///
  /// In es, this message translates to:
  /// **'Acepto y continúo'**
  String get welcomeAccept;

  /// No description provided for @welcomeLeave.
  ///
  /// In es, this message translates to:
  /// **'Salir'**
  String get welcomeLeave;

  /// No description provided for @householdSetupTitle.
  ///
  /// In es, this message translates to:
  /// **'Su hogar'**
  String get householdSetupTitle;

  /// No description provided for @householdSetupSubtitle.
  ///
  /// In es, this message translates to:
  /// **'NEXO organiza el dinero de un hogar. Uno de los dos lo crea e invita al otro con un código.'**
  String get householdSetupSubtitle;

  /// No description provided for @householdSetupCreate.
  ///
  /// In es, this message translates to:
  /// **'Crear'**
  String get householdSetupCreate;

  /// No description provided for @householdSetupJoin.
  ///
  /// In es, this message translates to:
  /// **'Tengo un código'**
  String get householdSetupJoin;

  /// No description provided for @householdSetupCreateHelp.
  ///
  /// In es, this message translates to:
  /// **'Pónganle un nombre. Después podrán invitar a su pareja desde Ajustes.'**
  String get householdSetupCreateHelp;

  /// No description provided for @householdSetupJoinHelp.
  ///
  /// In es, this message translates to:
  /// **'Escriban el código de 8 caracteres que les pasó su pareja. Caduca a las 48 horas.'**
  String get householdSetupJoinHelp;

  /// No description provided for @householdNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre del hogar'**
  String get householdNameLabel;

  /// No description provided for @householdNameHint.
  ///
  /// In es, this message translates to:
  /// **'Casa, Nuestro hogar…'**
  String get householdNameHint;

  /// No description provided for @householdCodeLabel.
  ///
  /// In es, this message translates to:
  /// **'Código de invitación'**
  String get householdCodeLabel;

  /// No description provided for @householdCodeHint.
  ///
  /// In es, this message translates to:
  /// **'ABCD-EFGH'**
  String get householdCodeHint;

  /// No description provided for @householdSetupCreateAction.
  ///
  /// In es, this message translates to:
  /// **'Crear hogar'**
  String get householdSetupCreateAction;

  /// No description provided for @householdSetupJoinAction.
  ///
  /// In es, this message translates to:
  /// **'Unirme'**
  String get householdSetupJoinAction;

  /// No description provided for @householdErrorAlreadyMember.
  ///
  /// In es, this message translates to:
  /// **'Ya pertenecen a un hogar.'**
  String get householdErrorAlreadyMember;

  /// No description provided for @householdErrorFull.
  ///
  /// In es, this message translates to:
  /// **'El hogar ya tiene dos miembros.'**
  String get householdErrorFull;

  /// No description provided for @householdErrorInvalidCode.
  ///
  /// In es, this message translates to:
  /// **'El código no es válido, ya se usó o caducó. Pidan uno nuevo.'**
  String get householdErrorInvalidCode;

  /// No description provided for @householdErrorName.
  ///
  /// In es, this message translates to:
  /// **'Escriban un nombre de hasta 60 caracteres.'**
  String get householdErrorName;

  /// No description provided for @householdErrorNotMember.
  ///
  /// In es, this message translates to:
  /// **'Primero tienen que crear un hogar o unirse a uno.'**
  String get householdErrorNotMember;

  /// No description provided for @settingsHousehold.
  ///
  /// In es, this message translates to:
  /// **'Hogar'**
  String get settingsHousehold;

  /// No description provided for @settingsAccount.
  ///
  /// In es, this message translates to:
  /// **'Cuenta'**
  String get settingsAccount;

  /// No description provided for @householdMembersCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 miembro} other{{count} miembros}}'**
  String householdMembersCount(int count);

  /// No description provided for @householdRoleOwner.
  ///
  /// In es, this message translates to:
  /// **'Creó el hogar'**
  String get householdRoleOwner;

  /// No description provided for @householdRoleMember.
  ///
  /// In es, this message translates to:
  /// **'Miembro'**
  String get householdRoleMember;

  /// No description provided for @householdMemberUnnamed.
  ///
  /// In es, this message translates to:
  /// **'Sin nombre'**
  String get householdMemberUnnamed;

  /// No description provided for @householdMemberYou.
  ///
  /// In es, this message translates to:
  /// **'{name} (tú)'**
  String householdMemberYou(String name);

  /// No description provided for @householdInvite.
  ///
  /// In es, this message translates to:
  /// **'Invitar a su pareja'**
  String get householdInvite;

  /// No description provided for @householdInviteHelp.
  ///
  /// In es, this message translates to:
  /// **'Con un código que vale 48 horas'**
  String get householdInviteHelp;

  /// No description provided for @householdInviteTitle.
  ///
  /// In es, this message translates to:
  /// **'Código de invitación'**
  String get householdInviteTitle;

  /// No description provided for @householdInviteMessage.
  ///
  /// In es, this message translates to:
  /// **'Pásenle este código a su pareja. En su teléfono, después de entrar con su correo, elige «Tengo un código». Solo sirve una vez.'**
  String get householdInviteMessage;

  /// No description provided for @householdInviteCodeLabel.
  ///
  /// In es, this message translates to:
  /// **'Código {code}'**
  String householdInviteCodeLabel(String code);

  /// No description provided for @householdInviteExpires.
  ///
  /// In es, this message translates to:
  /// **'Vale hasta el {date}'**
  String householdInviteExpires(String date);

  /// No description provided for @householdInviteCopy.
  ///
  /// In es, this message translates to:
  /// **'Copiar código'**
  String get householdInviteCopy;

  /// No description provided for @householdInviteCopied.
  ///
  /// In es, this message translates to:
  /// **'Código copiado'**
  String get householdInviteCopied;

  /// No description provided for @accountEmail.
  ///
  /// In es, this message translates to:
  /// **'Correo'**
  String get accountEmail;

  /// No description provided for @save.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get save;

  /// No description provided for @householdRenameTitle.
  ///
  /// In es, this message translates to:
  /// **'Cambiar el nombre del hogar'**
  String get householdRenameTitle;

  /// No description provided for @householdRenamed.
  ///
  /// In es, this message translates to:
  /// **'Nombre del hogar cambiado'**
  String get householdRenamed;

  /// No description provided for @accountNameEdit.
  ///
  /// In es, this message translates to:
  /// **'Cambiar su nombre'**
  String get accountNameEdit;

  /// No description provided for @accountNameSaved.
  ///
  /// In es, this message translates to:
  /// **'Nombre guardado'**
  String get accountNameSaved;

  /// No description provided for @signOutHelp.
  ///
  /// In es, this message translates to:
  /// **'Vuelve a pedir el PIN'**
  String get signOutHelp;

  /// No description provided for @unlinkDevice.
  ///
  /// In es, this message translates to:
  /// **'Desvincular este teléfono'**
  String get unlinkDevice;

  /// No description provided for @unlinkDeviceHelp.
  ///
  /// In es, this message translates to:
  /// **'Cierra la cuenta aquí y borra el PIN'**
  String get unlinkDeviceHelp;

  /// No description provided for @unlinkConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Desvincular este teléfono?'**
  String get unlinkConfirmTitle;

  /// No description provided for @unlinkConfirmMessage.
  ///
  /// In es, this message translates to:
  /// **'Se cierra la cuenta en este teléfono y se borra su PIN. Para volver a usar NEXO tendrán que entrar con un código en su correo y crear un PIN nuevo. Los datos del hogar no se pierden.'**
  String get unlinkConfirmMessage;

  /// No description provided for @unlinkAction.
  ///
  /// In es, this message translates to:
  /// **'Desvincular'**
  String get unlinkAction;

  /// No description provided for @useAnotherAccount.
  ///
  /// In es, this message translates to:
  /// **'Usar otra cuenta'**
  String get useAnotherAccount;

  /// No description provided for @pinSetupTitle.
  ///
  /// In es, this message translates to:
  /// **'Creen su PIN'**
  String get pinSetupTitle;

  /// No description provided for @pinSetupSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Con él se abre NEXO en este teléfono. Escriban {length} dígitos.'**
  String pinSetupSubtitle(int length);

  /// No description provided for @biometricOfferTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Desbloquear con {method}?'**
  String biometricOfferTitle(String method);

  /// No description provided for @biometricOfferMessage.
  ///
  /// In es, this message translates to:
  /// **'Así abren NEXO sin escribir el PIN. Pueden cambiarlo cuando quieran en Ajustes.'**
  String get biometricOfferMessage;

  /// No description provided for @biometricOfferAccept.
  ///
  /// In es, this message translates to:
  /// **'Usar {method}'**
  String biometricOfferAccept(String method);

  /// No description provided for @biometricOfferSkip.
  ///
  /// In es, this message translates to:
  /// **'Ahora no'**
  String get biometricOfferSkip;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
