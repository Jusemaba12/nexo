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
  /// **'Movimientos'**
  String get tabActivity;

  /// No description provided for @tabIntelligence.
  ///
  /// In es, this message translates to:
  /// **'Análisis'**
  String get tabIntelligence;

  /// No description provided for @tabPlan.
  ///
  /// In es, this message translates to:
  /// **'Plan'**
  String get tabPlan;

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

  /// No description provided for @homeSummaryEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Su resumen financiero'**
  String get homeSummaryEmptyTitle;

  /// No description provided for @homeSummaryEmptyMessage.
  ///
  /// In es, this message translates to:
  /// **'Añadan la cuenta del hogar con lo que tiene hoy. Desde ahí NEXO sabrá cuánto tienen, cuánto entra y cuánto sale.'**
  String get homeSummaryEmptyMessage;

  /// No description provided for @activityEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay movimientos'**
  String get activityEmptyTitle;

  /// No description provided for @activityEmptyMessage.
  ///
  /// In es, this message translates to:
  /// **'Registren aquí sus ingresos y gastos. Más adelante llegarán solos desde los correos del banco.'**
  String get activityEmptyMessage;

  /// No description provided for @goalsEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Sin metas por ahora'**
  String get goalsEmptyTitle;

  /// No description provided for @goalsEmptyMessage.
  ///
  /// In es, this message translates to:
  /// **'Fondo de emergencias, viajes, vivienda, vehículo… Creen una meta y NEXO les dice cuánto aportar cada mes para llegar a tiempo.'**
  String get goalsEmptyMessage;

  /// No description provided for @settingsAppearance.
  ///
  /// In es, this message translates to:
  /// **'Apariencia'**
  String get settingsAppearance;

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

  /// No description provided for @settingsPinLock.
  ///
  /// In es, this message translates to:
  /// **'Bloqueo con PIN'**
  String get settingsPinLock;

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
  /// **'Hola de nuevo'**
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

  /// No description provided for @accountAdd.
  ///
  /// In es, this message translates to:
  /// **'Añadir cuenta'**
  String get accountAdd;

  /// No description provided for @accountBalanceHelp.
  ///
  /// In es, this message translates to:
  /// **'Es el punto de partida: desde aquí NEXO suma los ingresos y resta los gastos que registren.'**
  String get accountBalanceHelp;

  /// No description provided for @accountBalanceLabel.
  ///
  /// In es, this message translates to:
  /// **'Saldo actual'**
  String get accountBalanceLabel;

  /// No description provided for @accountCreate.
  ///
  /// In es, this message translates to:
  /// **'Guardar cuenta'**
  String get accountCreate;

  /// No description provided for @accountCreated.
  ///
  /// In es, this message translates to:
  /// **'Cuenta guardada'**
  String get accountCreated;

  /// No description provided for @accountFormTitle.
  ///
  /// In es, this message translates to:
  /// **'Nueva cuenta'**
  String get accountFormTitle;

  /// No description provided for @accountInstitutionHint.
  ///
  /// In es, this message translates to:
  /// **'Opcional'**
  String get accountInstitutionHint;

  /// No description provided for @accountInstitutionLabel.
  ///
  /// In es, this message translates to:
  /// **'Banco'**
  String get accountInstitutionLabel;

  /// No description provided for @accountKindCash.
  ///
  /// In es, this message translates to:
  /// **'Efectivo'**
  String get accountKindCash;

  /// No description provided for @accountKindChecking.
  ///
  /// In es, this message translates to:
  /// **'Cuenta corriente'**
  String get accountKindChecking;

  /// No description provided for @accountKindCreditCard.
  ///
  /// In es, this message translates to:
  /// **'Tarjeta de crédito'**
  String get accountKindCreditCard;

  /// No description provided for @accountKindLabel.
  ///
  /// In es, this message translates to:
  /// **'Tipo'**
  String get accountKindLabel;

  /// No description provided for @accountKindOther.
  ///
  /// In es, this message translates to:
  /// **'Otra'**
  String get accountKindOther;

  /// No description provided for @accountKindSavings.
  ///
  /// In es, this message translates to:
  /// **'Cuenta de ahorros'**
  String get accountKindSavings;

  /// No description provided for @accountNameHint.
  ///
  /// In es, this message translates to:
  /// **'Cuenta del hogar'**
  String get accountNameHint;

  /// No description provided for @accountNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get accountNameLabel;

  /// No description provided for @activityNoResultsMessage.
  ///
  /// In es, this message translates to:
  /// **'Prueben con otro texto o quiten los filtros.'**
  String get activityNoResultsMessage;

  /// No description provided for @activityNoResultsTitle.
  ///
  /// In es, this message translates to:
  /// **'Nada coincide'**
  String get activityNoResultsTitle;

  /// No description provided for @activitySearchHint.
  ///
  /// In es, this message translates to:
  /// **'Buscar por descripción o nota'**
  String get activitySearchHint;

  /// No description provided for @amountHint.
  ///
  /// In es, this message translates to:
  /// **'\$ 0'**
  String get amountHint;

  /// No description provided for @balanceUpdate.
  ///
  /// In es, this message translates to:
  /// **'Actualizar con el saldo del banco'**
  String get balanceUpdate;

  /// No description provided for @balanceUpdateMessage.
  ///
  /// In es, this message translates to:
  /// **'Escriban el saldo y a qué fecha corresponde: hoy, si es el que muestra el banco ahora, o una fecha anterior si es el saldo con el que empezaron. NEXO suma y resta los movimientos desde esa fecha.'**
  String get balanceUpdateMessage;

  /// No description provided for @balanceUpdateTitle.
  ///
  /// In es, this message translates to:
  /// **'Saldo de {account}'**
  String balanceUpdateTitle(String account);

  /// No description provided for @balanceUpdated.
  ///
  /// In es, this message translates to:
  /// **'Saldo actualizado'**
  String get balanceUpdated;

  /// No description provided for @categoryAutomatic.
  ///
  /// In es, this message translates to:
  /// **'Automática (por el comercio)'**
  String get categoryAutomatic;

  /// No description provided for @categoryChoose.
  ///
  /// In es, this message translates to:
  /// **'Elegir categoría'**
  String get categoryChoose;

  /// No description provided for @categoryDebt.
  ///
  /// In es, this message translates to:
  /// **'Deudas'**
  String get categoryDebt;

  /// No description provided for @categoryEducation.
  ///
  /// In es, this message translates to:
  /// **'Educación'**
  String get categoryEducation;

  /// No description provided for @categoryEntertainment.
  ///
  /// In es, this message translates to:
  /// **'Entretenimiento'**
  String get categoryEntertainment;

  /// No description provided for @categoryFood.
  ///
  /// In es, this message translates to:
  /// **'Alimentación'**
  String get categoryFood;

  /// No description provided for @categoryHealth.
  ///
  /// In es, this message translates to:
  /// **'Salud'**
  String get categoryHealth;

  /// No description provided for @categoryHousing.
  ///
  /// In es, this message translates to:
  /// **'Vivienda'**
  String get categoryHousing;

  /// No description provided for @categoryInvestments.
  ///
  /// In es, this message translates to:
  /// **'Inversiones'**
  String get categoryInvestments;

  /// No description provided for @categoryNone.
  ///
  /// In es, this message translates to:
  /// **'Sin categoría'**
  String get categoryNone;

  /// No description provided for @categoryOtherExpense.
  ///
  /// In es, this message translates to:
  /// **'Otros gastos'**
  String get categoryOtherExpense;

  /// No description provided for @categoryOtherIncome.
  ///
  /// In es, this message translates to:
  /// **'Otros ingresos'**
  String get categoryOtherIncome;

  /// No description provided for @categoryRestaurants.
  ///
  /// In es, this message translates to:
  /// **'Restaurantes y domicilios'**
  String get categoryRestaurants;

  /// No description provided for @categorySalary.
  ///
  /// In es, this message translates to:
  /// **'Ingresos laborales'**
  String get categorySalary;

  /// No description provided for @categorySavings.
  ///
  /// In es, this message translates to:
  /// **'Ahorro'**
  String get categorySavings;

  /// No description provided for @categoryShopping.
  ///
  /// In es, this message translates to:
  /// **'Compras'**
  String get categoryShopping;

  /// No description provided for @categorySubscriptions.
  ///
  /// In es, this message translates to:
  /// **'Suscripciones'**
  String get categorySubscriptions;

  /// No description provided for @categoryTransport.
  ///
  /// In es, this message translates to:
  /// **'Transporte'**
  String get categoryTransport;

  /// No description provided for @categoryUtilities.
  ///
  /// In es, this message translates to:
  /// **'Servicios'**
  String get categoryUtilities;

  /// No description provided for @classificationAi.
  ///
  /// In es, this message translates to:
  /// **'la puso la IA'**
  String get classificationAi;

  /// No description provided for @classificationHistory.
  ///
  /// In es, this message translates to:
  /// **'aprendida de ustedes'**
  String get classificationHistory;

  /// No description provided for @classificationRule.
  ///
  /// In es, this message translates to:
  /// **'la puso NEXO'**
  String get classificationRule;

  /// No description provided for @classificationUser.
  ///
  /// In es, this message translates to:
  /// **'la eligieron ustedes'**
  String get classificationUser;

  /// No description provided for @dayToday.
  ///
  /// In es, this message translates to:
  /// **'Hoy'**
  String get dayToday;

  /// No description provided for @dayYesterday.
  ///
  /// In es, this message translates to:
  /// **'Ayer'**
  String get dayYesterday;

  /// No description provided for @filterAll.
  ///
  /// In es, this message translates to:
  /// **'Todos'**
  String get filterAll;

  /// No description provided for @filterExpense.
  ///
  /// In es, this message translates to:
  /// **'Gastos'**
  String get filterExpense;

  /// No description provided for @filterIncome.
  ///
  /// In es, this message translates to:
  /// **'Ingresos'**
  String get filterIncome;

  /// No description provided for @financeErrorAccount.
  ///
  /// In es, this message translates to:
  /// **'Esa cuenta ya no existe.'**
  String get financeErrorAccount;

  /// No description provided for @financeErrorAccountName.
  ///
  /// In es, this message translates to:
  /// **'Escriban un nombre de hasta 60 caracteres.'**
  String get financeErrorAccountName;

  /// No description provided for @financeErrorAmount.
  ///
  /// In es, this message translates to:
  /// **'Escriban un valor mayor que cero.'**
  String get financeErrorAmount;

  /// No description provided for @financeErrorAmountEmpty.
  ///
  /// In es, this message translates to:
  /// **'Escriban el valor.'**
  String get financeErrorAmountEmpty;

  /// No description provided for @financeErrorCategory.
  ///
  /// In es, this message translates to:
  /// **'Esa categoría no sirve para este tipo de movimiento.'**
  String get financeErrorCategory;

  /// No description provided for @financeErrorDate.
  ///
  /// In es, this message translates to:
  /// **'La fecha no puede ser futura.'**
  String get financeErrorDate;

  /// No description provided for @financeErrorNotReversible.
  ///
  /// In es, this message translates to:
  /// **'Solo se pueden anular los movimientos registrados a mano.'**
  String get financeErrorNotReversible;

  /// No description provided for @financeErrorTransaction.
  ///
  /// In es, this message translates to:
  /// **'Ese movimiento ya no existe.'**
  String get financeErrorTransaction;

  /// No description provided for @homeAddTransaction.
  ///
  /// In es, this message translates to:
  /// **'Registrar un movimiento'**
  String get homeAddTransaction;

  /// No description provided for @homeMonthExpense.
  ///
  /// In es, this message translates to:
  /// **'Salió'**
  String get homeMonthExpense;

  /// No description provided for @homeMonthIncome.
  ///
  /// In es, this message translates to:
  /// **'Entró'**
  String get homeMonthIncome;

  /// No description provided for @homeRecentAll.
  ///
  /// In es, this message translates to:
  /// **'Ver todos'**
  String get homeRecentAll;

  /// No description provided for @homeRecentEmpty.
  ///
  /// In es, this message translates to:
  /// **'Cuando registren ingresos o gastos, aparecerán aquí.'**
  String get homeRecentEmpty;

  /// No description provided for @homeRecentTitle.
  ///
  /// In es, this message translates to:
  /// **'Últimos movimientos'**
  String get homeRecentTitle;

  /// No description provided for @sourceEmail.
  ///
  /// In es, this message translates to:
  /// **'Correo del banco'**
  String get sourceEmail;

  /// No description provided for @sourceManual.
  ///
  /// In es, this message translates to:
  /// **'Registrado a mano'**
  String get sourceManual;

  /// No description provided for @sourceNotification.
  ///
  /// In es, this message translates to:
  /// **'Notificación del banco'**
  String get sourceNotification;

  /// No description provided for @sourceOpenFinance.
  ///
  /// In es, this message translates to:
  /// **'Conexión con el banco'**
  String get sourceOpenFinance;

  /// No description provided for @sourceStatement.
  ///
  /// In es, this message translates to:
  /// **'Extracto importado'**
  String get sourceStatement;

  /// No description provided for @transactionAdd.
  ///
  /// In es, this message translates to:
  /// **'Registrar movimiento'**
  String get transactionAdd;

  /// No description provided for @transactionAmountLabel.
  ///
  /// In es, this message translates to:
  /// **'Valor'**
  String get transactionAmountLabel;

  /// No description provided for @transactionCategoryLabel.
  ///
  /// In es, this message translates to:
  /// **'Categoría'**
  String get transactionCategoryLabel;

  /// No description provided for @transactionCategoryLearned.
  ///
  /// In es, this message translates to:
  /// **'Categoría cambiada. NEXO la usará para este comercio.'**
  String get transactionCategoryLearned;

  /// No description provided for @transactionDateLabel.
  ///
  /// In es, this message translates to:
  /// **'Fecha'**
  String get transactionDateLabel;

  /// No description provided for @transactionDescriptionExpenseHint.
  ///
  /// In es, this message translates to:
  /// **'Mercado, arriendo, taxi…'**
  String get transactionDescriptionExpenseHint;

  /// No description provided for @transactionDescriptionIncomeHint.
  ///
  /// In es, this message translates to:
  /// **'Nómina, venta, transferencia…'**
  String get transactionDescriptionIncomeHint;

  /// No description provided for @transactionDescriptionLabel.
  ///
  /// In es, this message translates to:
  /// **'Descripción'**
  String get transactionDescriptionLabel;

  /// No description provided for @transactionExpenseSaved.
  ///
  /// In es, this message translates to:
  /// **'Gasto registrado'**
  String get transactionExpenseSaved;

  /// No description provided for @transactionIncomeSaved.
  ///
  /// In es, this message translates to:
  /// **'Ingreso registrado'**
  String get transactionIncomeSaved;

  /// No description provided for @transactionKindExpense.
  ///
  /// In es, this message translates to:
  /// **'Gasto'**
  String get transactionKindExpense;

  /// No description provided for @transactionKindIncome.
  ///
  /// In es, this message translates to:
  /// **'Ingreso'**
  String get transactionKindIncome;

  /// No description provided for @transactionNeedsAccountMessage.
  ///
  /// In es, this message translates to:
  /// **'Para registrar movimientos, primero añadan la cuenta con su saldo de hoy.'**
  String get transactionNeedsAccountMessage;

  /// No description provided for @transactionNeedsAccountTitle.
  ///
  /// In es, this message translates to:
  /// **'Falta la cuenta'**
  String get transactionNeedsAccountTitle;

  /// No description provided for @transactionNoDescription.
  ///
  /// In es, this message translates to:
  /// **'Sin descripción'**
  String get transactionNoDescription;

  /// No description provided for @transactionNoteLabel.
  ///
  /// In es, this message translates to:
  /// **'Nota (opcional)'**
  String get transactionNoteLabel;

  /// No description provided for @transactionReversed.
  ///
  /// In es, this message translates to:
  /// **'Anulado'**
  String get transactionReversed;

  /// No description provided for @transactionReversedHelp.
  ///
  /// In es, this message translates to:
  /// **'Anulado: no cuenta en el saldo ni en el resumen.'**
  String get transactionReversedHelp;

  /// No description provided for @transactionSaveExpense.
  ///
  /// In es, this message translates to:
  /// **'Guardar gasto'**
  String get transactionSaveExpense;

  /// No description provided for @transactionSaveIncome.
  ///
  /// In es, this message translates to:
  /// **'Guardar ingreso'**
  String get transactionSaveIncome;

  /// No description provided for @transactionSourceLabel.
  ///
  /// In es, this message translates to:
  /// **'Origen'**
  String get transactionSourceLabel;

  /// No description provided for @accountAvailableCredit.
  ///
  /// In es, this message translates to:
  /// **'Disponible: {amount}'**
  String accountAvailableCredit(String amount);

  /// No description provided for @accountDebtHelp.
  ///
  /// In es, this message translates to:
  /// **'Escriban lo que deben hoy en la tarjeta (0 si está al día). Las compras con la tarjeta suben la deuda y los pagos desde otra cuenta la bajan.'**
  String get accountDebtHelp;

  /// No description provided for @accountDebtLabel.
  ///
  /// In es, this message translates to:
  /// **'Deuda actual'**
  String get accountDebtLabel;

  /// No description provided for @accountDebtShort.
  ///
  /// In es, this message translates to:
  /// **'debe'**
  String get accountDebtShort;

  /// No description provided for @accountLimitHint.
  ///
  /// In es, this message translates to:
  /// **'Opcional'**
  String get accountLimitHint;

  /// No description provided for @accountLimitLabel.
  ///
  /// In es, this message translates to:
  /// **'Cupo'**
  String get accountLimitLabel;

  /// No description provided for @creditLimitEdit.
  ///
  /// In es, this message translates to:
  /// **'Cambiar el cupo'**
  String get creditLimitEdit;

  /// No description provided for @creditLimitMessage.
  ///
  /// In es, this message translates to:
  /// **'El cupo total que les da el banco. Con él NEXO calcula cuánto les queda disponible.'**
  String get creditLimitMessage;

  /// No description provided for @creditLimitSaved.
  ///
  /// In es, this message translates to:
  /// **'Cupo guardado'**
  String get creditLimitSaved;

  /// No description provided for @creditLimitTitle.
  ///
  /// In es, this message translates to:
  /// **'Cupo de {account}'**
  String creditLimitTitle(String account);

  /// No description provided for @debtUpdate.
  ///
  /// In es, this message translates to:
  /// **'Actualizar con la deuda del banco'**
  String get debtUpdate;

  /// No description provided for @debtUpdateMessage.
  ///
  /// In es, this message translates to:
  /// **'Escriban lo que deben y a qué fecha corresponde: hoy, si es lo que dice el banco ahora, o una fecha anterior si es la deuda con la que empezaron. NEXO suma las compras y resta los pagos desde esa fecha.'**
  String get debtUpdateMessage;

  /// No description provided for @debtUpdateTitle.
  ///
  /// In es, this message translates to:
  /// **'Deuda de {account}'**
  String debtUpdateTitle(String account);

  /// No description provided for @financeErrorSameAccount.
  ///
  /// In es, this message translates to:
  /// **'Elijan dos cuentas distintas.'**
  String get financeErrorSameAccount;

  /// No description provided for @transactionKindTransfer.
  ///
  /// In es, this message translates to:
  /// **'Transferencia'**
  String get transactionKindTransfer;

  /// No description provided for @transferDescriptionHint.
  ///
  /// In es, this message translates to:
  /// **'Ej.: Pago tarjeta Davivienda'**
  String get transferDescriptionHint;

  /// No description provided for @transferFromLabel.
  ///
  /// In es, this message translates to:
  /// **'Desde'**
  String get transferFromLabel;

  /// No description provided for @transferHelp.
  ///
  /// In es, this message translates to:
  /// **'Movimiento entre sus cuentas: no cuenta como ingreso ni como gasto.'**
  String get transferHelp;

  /// No description provided for @transferSave.
  ///
  /// In es, this message translates to:
  /// **'Guardar transferencia'**
  String get transferSave;

  /// No description provided for @transferSaved.
  ///
  /// In es, this message translates to:
  /// **'Transferencia guardada'**
  String get transferSaved;

  /// No description provided for @transferToLabel.
  ///
  /// In es, this message translates to:
  /// **'Hacia'**
  String get transferToLabel;

  /// No description provided for @financeErrorDigits.
  ///
  /// In es, this message translates to:
  /// **'Escriban grupos de 4 números separados por comas (máximo 10).'**
  String get financeErrorDigits;

  /// No description provided for @financeErrorDigitsInUse.
  ///
  /// In es, this message translates to:
  /// **'Esos dígitos ya son de otra cuenta.'**
  String get financeErrorDigitsInUse;

  /// No description provided for @financeErrorNotConvertible.
  ///
  /// In es, this message translates to:
  /// **'Solo un ingreso o un gasto vigente se puede marcar como transferencia.'**
  String get financeErrorNotConvertible;

  /// No description provided for @digitsEdit.
  ///
  /// In es, this message translates to:
  /// **'Últimos 4 dígitos'**
  String get digitsEdit;

  /// No description provided for @digitsTitle.
  ///
  /// In es, this message translates to:
  /// **'Dígitos de {account}'**
  String digitsTitle(String account);

  /// No description provided for @digitsLabel.
  ///
  /// In es, this message translates to:
  /// **'Cuenta y tarjetas débito, separados por comas'**
  String get digitsLabel;

  /// No description provided for @digitsSaved.
  ///
  /// In es, this message translates to:
  /// **'Dígitos guardados'**
  String get digitsSaved;

  /// No description provided for @digitsShort.
  ///
  /// In es, this message translates to:
  /// **'•••• {digits}'**
  String digitsShort(String digits);

  /// No description provided for @convertTransfer.
  ///
  /// In es, this message translates to:
  /// **'Fue entre nuestras cuentas'**
  String get convertTransfer;

  /// No description provided for @convertTransferTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Con qué cuenta fue?'**
  String get convertTransferTitle;

  /// No description provided for @convertTransferMessageIn.
  ///
  /// In es, this message translates to:
  /// **'Elijan la cuenta de donde salió la plata. Dejará de contar como ingreso y quedará como transferencia.'**
  String get convertTransferMessageIn;

  /// No description provided for @convertTransferMessageOut.
  ///
  /// In es, this message translates to:
  /// **'Elijan la cuenta a la que llegó la plata. Dejará de contar como gasto y quedará como transferencia.'**
  String get convertTransferMessageOut;

  /// No description provided for @convertTransferDone.
  ///
  /// In es, this message translates to:
  /// **'Ahora es una transferencia entre sus cuentas'**
  String get convertTransferDone;

  /// No description provided for @bankEmailTitle.
  ///
  /// In es, this message translates to:
  /// **'Correo de Bancolombia'**
  String get bankEmailTitle;

  /// No description provided for @bankEmailSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Un script en su Gmail envía a NEXO las alertas de movimientos del banco. Solo lee esos correos.'**
  String get bankEmailSubtitle;

  /// No description provided for @bankEmailConnected.
  ///
  /// In es, this message translates to:
  /// **'Script instalado'**
  String get bankEmailConnected;

  /// No description provided for @bankEmailNotConnected.
  ///
  /// In es, this message translates to:
  /// **'Sin conectar'**
  String get bankEmailNotConnected;

  /// No description provided for @bankEmailLastEmail.
  ///
  /// In es, this message translates to:
  /// **'Último correo: {when}'**
  String bankEmailLastEmail(String when);

  /// No description provided for @bankEmailNoEmailsYet.
  ///
  /// In es, this message translates to:
  /// **'Todavía no ha llegado ningún correo'**
  String get bankEmailNoEmailsYet;

  /// No description provided for @bankEmailSteps.
  ///
  /// In es, this message translates to:
  /// **'1. Generen el script y cópienlo.\n2. Abran script.google.com con la cuenta de Gmail que recibe las alertas y creen un proyecto nuevo.\n3. Peguen el script, elijan la función «instalar» y pulsen Ejecutar. Acepten los permisos.\nDesde ahí revisa el correo cada 5 minutos.'**
  String get bankEmailSteps;

  /// No description provided for @bankEmailDigitsHint.
  ///
  /// In es, this message translates to:
  /// **'Para que NEXO sepa a qué cuenta va cada alerta, escriban en Ajustes → Cuentas los últimos 4 dígitos de la cuenta y de la tarjeta débito.'**
  String get bankEmailDigitsHint;

  /// No description provided for @bankEmailKeyOnce.
  ///
  /// In es, this message translates to:
  /// **'El script lleva una clave que no se vuelve a mostrar. Si lo pierden, generen otro.'**
  String get bankEmailKeyOnce;

  /// No description provided for @bankEmailCopy.
  ///
  /// In es, this message translates to:
  /// **'Copiar script'**
  String get bankEmailCopy;

  /// No description provided for @bankEmailCopied.
  ///
  /// In es, this message translates to:
  /// **'Script copiado'**
  String get bankEmailCopied;

  /// No description provided for @bankEmailGenerate.
  ///
  /// In es, this message translates to:
  /// **'Generar script'**
  String get bankEmailGenerate;

  /// No description provided for @bankEmailGenerateAgain.
  ///
  /// In es, this message translates to:
  /// **'Generar un script nuevo'**
  String get bankEmailGenerateAgain;

  /// No description provided for @bankEmailNewScriptTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Generar un script nuevo?'**
  String get bankEmailNewScriptTitle;

  /// No description provided for @bankEmailNewScriptMessage.
  ///
  /// In es, this message translates to:
  /// **'El script que tienen instalado dejará de funcionar. Tendrán que pegar el nuevo en script.google.com.'**
  String get bankEmailNewScriptMessage;

  /// No description provided for @bankEmailRevoke.
  ///
  /// In es, this message translates to:
  /// **'Desconectar'**
  String get bankEmailRevoke;

  /// No description provided for @bankEmailRevokeTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Desconectar el correo?'**
  String get bankEmailRevokeTitle;

  /// No description provided for @bankEmailRevokeMessage.
  ///
  /// In es, this message translates to:
  /// **'El script dejará de enviar alertas. Los movimientos que ya llegaron se quedan.'**
  String get bankEmailRevokeMessage;

  /// No description provided for @bankEmailRevoked.
  ///
  /// In es, this message translates to:
  /// **'Correo desconectado'**
  String get bankEmailRevoked;

  /// No description provided for @bankEmailStale.
  ///
  /// In es, this message translates to:
  /// **'{days, plural, =1{Hace 1 día} other{Hace {days} días}} que no llegan correos del banco. Revisen el script.'**
  String bankEmailStale(int days);

  /// No description provided for @bankEmailErrorNotPending.
  ///
  /// In es, this message translates to:
  /// **'Ese correo ya se revisó.'**
  String get bankEmailErrorNotPending;

  /// No description provided for @bankReviewTitle.
  ///
  /// In es, this message translates to:
  /// **'Correos por revisar'**
  String get bankReviewTitle;

  /// No description provided for @bankReviewSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Alertas del banco que NEXO no pudo registrar solo.'**
  String get bankReviewSubtitle;

  /// No description provided for @bankReviewBanner.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 correo del banco por revisar} other{{count} correos del banco por revisar}}'**
  String bankReviewBanner(int count);

  /// No description provided for @bankReviewEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Nada por revisar'**
  String get bankReviewEmptyTitle;

  /// No description provided for @bankReviewEmptyMessage.
  ///
  /// In es, this message translates to:
  /// **'Todas las alertas del banco quedaron registradas.'**
  String get bankReviewEmptyMessage;

  /// No description provided for @bankReviewUnreadable.
  ///
  /// In es, this message translates to:
  /// **'Correo sin entender'**
  String get bankReviewUnreadable;

  /// No description provided for @bankReviewNoAccount.
  ///
  /// In es, this message translates to:
  /// **'Llegó el {when}. No sabemos a qué cuenta va.'**
  String bankReviewNoAccount(String when);

  /// No description provided for @bankReviewUnreadableHelp.
  ///
  /// In es, this message translates to:
  /// **'Llegó el {when}. Si es un movimiento, regístrenlo a mano.'**
  String bankReviewUnreadableHelp(String when);

  /// No description provided for @bankReviewAssign.
  ///
  /// In es, this message translates to:
  /// **'Elegir cuenta'**
  String get bankReviewAssign;

  /// No description provided for @bankReviewAssignTitle.
  ///
  /// In es, this message translates to:
  /// **'¿A qué cuenta va?'**
  String get bankReviewAssignTitle;

  /// No description provided for @bankReviewAssignDigits.
  ///
  /// In es, this message translates to:
  /// **'El correo menciona los dígitos {digits}. NEXO los recordará para esa cuenta.'**
  String bankReviewAssignDigits(String digits);

  /// No description provided for @bankReviewAssigned.
  ///
  /// In es, this message translates to:
  /// **'Movimiento registrado'**
  String get bankReviewAssigned;

  /// No description provided for @bankReviewRecordManually.
  ///
  /// In es, this message translates to:
  /// **'Registrar a mano'**
  String get bankReviewRecordManually;

  /// No description provided for @bankReviewIgnore.
  ///
  /// In es, this message translates to:
  /// **'Ignorar'**
  String get bankReviewIgnore;

  /// No description provided for @bankReviewIgnored.
  ///
  /// In es, this message translates to:
  /// **'Correo ignorado'**
  String get bankReviewIgnored;

  /// No description provided for @statementTitle.
  ///
  /// In es, this message translates to:
  /// **'Importar extracto'**
  String get statementTitle;

  /// No description provided for @statementHelp.
  ///
  /// In es, this message translates to:
  /// **'Elijan el extracto mensual en PDF tal como lo descargan del banco. Por ahora NEXO lee los extractos de la cuenta de Nu. Antes de guardar nada verán los movimientos y si el extracto cuadra.'**
  String get statementHelp;

  /// No description provided for @statementPick.
  ///
  /// In es, this message translates to:
  /// **'Elegir PDF'**
  String get statementPick;

  /// No description provided for @statementPickAnother.
  ///
  /// In es, this message translates to:
  /// **'Elegir otro PDF'**
  String get statementPickAnother;

  /// No description provided for @statementPeriod.
  ///
  /// In es, this message translates to:
  /// **'Extracto de {month}'**
  String statementPeriod(String month);

  /// No description provided for @statementBalanced.
  ///
  /// In es, this message translates to:
  /// **'Cuadra: empezó en {opening} y terminó en {closing}.'**
  String statementBalanced(String opening, String closing);

  /// No description provided for @statementNotBalanced.
  ///
  /// In es, this message translates to:
  /// **'El extracto no cuadra, así que no se importa. Puede que tenga un tipo de movimiento que NEXO todavía no conoce.'**
  String get statementNotBalanced;

  /// No description provided for @statementUnknown.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 fila no se entendió y no se importa:} other{{count} filas no se entendieron y no se importan:}}'**
  String statementUnknown(int count);

  /// No description provided for @statementDuplicatesHelp.
  ///
  /// In es, this message translates to:
  /// **'Lo que ya registraron a mano o por correo el mismo día y por el mismo valor no se repite. Importar el mismo extracto otra vez tampoco duplica nada.'**
  String get statementDuplicatesHelp;

  /// No description provided for @statementImport.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Importar 1 movimiento} other{Importar {count} movimientos}}'**
  String statementImport(int count);

  /// No description provided for @statementImported.
  ///
  /// In es, this message translates to:
  /// **'Importados: {created}. Ya estaban: {existing}.'**
  String statementImported(int created, int existing);

  /// No description provided for @statementUnavailable.
  ///
  /// In es, this message translates to:
  /// **'Importar extractos necesita conexión con el servidor.'**
  String get statementUnavailable;

  /// No description provided for @statementErrorUnsupported.
  ///
  /// In es, this message translates to:
  /// **'NEXO no reconoce ese PDF. Por ahora solo lee los extractos de la cuenta de Nu.'**
  String get statementErrorUnsupported;

  /// No description provided for @statementErrorUnreadable.
  ///
  /// In es, this message translates to:
  /// **'No se pudo leer el PDF. Descárguenlo otra vez del banco.'**
  String get statementErrorUnreadable;

  /// No description provided for @statementErrorTooLarge.
  ///
  /// In es, this message translates to:
  /// **'El archivo pesa más de 5 MB.'**
  String get statementErrorTooLarge;

  /// No description provided for @statementErrorInvalid.
  ///
  /// In es, this message translates to:
  /// **'El extracto tiene datos que no se pueden guardar.'**
  String get statementErrorInvalid;

  /// No description provided for @budgetsTitle.
  ///
  /// In es, this message translates to:
  /// **'Presupuestos'**
  String get budgetsTitle;

  /// No description provided for @budgetsEmpty.
  ///
  /// In es, this message translates to:
  /// **'Todavía no tienen presupuestos. Empiecen por las categorías donde más gastan.'**
  String get budgetsEmpty;

  /// No description provided for @budgetSpentOf.
  ///
  /// In es, this message translates to:
  /// **'{spent} de {limit}'**
  String budgetSpentOf(String spent, String limit);

  /// No description provided for @budgetPercent.
  ///
  /// In es, this message translates to:
  /// **'{percent} % del presupuesto'**
  String budgetPercent(int percent);

  /// No description provided for @budgetLeft.
  ///
  /// In es, this message translates to:
  /// **'Quedan {amount}'**
  String budgetLeft(String amount);

  /// No description provided for @budgetOver.
  ///
  /// In es, this message translates to:
  /// **'Se pasaron por {amount}'**
  String budgetOver(String amount);

  /// No description provided for @budgetsUnbudgeted.
  ///
  /// In es, this message translates to:
  /// **'En categorías sin presupuesto: {amount}'**
  String budgetsUnbudgeted(String amount);

  /// No description provided for @budgetAdd.
  ///
  /// In es, this message translates to:
  /// **'Añadir presupuesto'**
  String get budgetAdd;

  /// No description provided for @budgetRemoveHelp.
  ///
  /// In es, this message translates to:
  /// **'Para quitar un presupuesto, tóquenlo y escriban 0.'**
  String get budgetRemoveHelp;

  /// No description provided for @budgetEditTitle.
  ///
  /// In es, this message translates to:
  /// **'Presupuesto de {category}'**
  String budgetEditTitle(String category);

  /// No description provided for @budgetNewMessage.
  ///
  /// In es, this message translates to:
  /// **'¿Cuánto quieren gastar al mes en esta categoría? Vale desde este mes.'**
  String get budgetNewMessage;

  /// No description provided for @budgetEditMessage.
  ///
  /// In es, this message translates to:
  /// **'El límite nuevo vale desde este mes; los meses anteriores conservan el suyo. Escriban 0 para quitarlo.'**
  String get budgetEditMessage;

  /// No description provided for @budgetLimitLabel.
  ///
  /// In es, this message translates to:
  /// **'Límite mensual'**
  String get budgetLimitLabel;

  /// No description provided for @budgetSaved.
  ///
  /// In es, this message translates to:
  /// **'Presupuesto guardado'**
  String get budgetSaved;

  /// No description provided for @frequencyOnce.
  ///
  /// In es, this message translates to:
  /// **'Una vez'**
  String get frequencyOnce;

  /// No description provided for @frequencyWeekly.
  ///
  /// In es, this message translates to:
  /// **'Semanal'**
  String get frequencyWeekly;

  /// No description provided for @frequencyBiweekly.
  ///
  /// In es, this message translates to:
  /// **'Quincenal'**
  String get frequencyBiweekly;

  /// No description provided for @frequencyMonthly.
  ///
  /// In es, this message translates to:
  /// **'Mensual'**
  String get frequencyMonthly;

  /// No description provided for @frequencyQuarterly.
  ///
  /// In es, this message translates to:
  /// **'Trimestral'**
  String get frequencyQuarterly;

  /// No description provided for @frequencyYearly.
  ///
  /// In es, this message translates to:
  /// **'Anual'**
  String get frequencyYearly;

  /// No description provided for @templateRent.
  ///
  /// In es, this message translates to:
  /// **'Arriendo'**
  String get templateRent;

  /// No description provided for @templateAdministration.
  ///
  /// In es, this message translates to:
  /// **'Administración'**
  String get templateAdministration;

  /// No description provided for @templateUtilities.
  ///
  /// In es, this message translates to:
  /// **'Servicios públicos'**
  String get templateUtilities;

  /// No description provided for @templateInternet.
  ///
  /// In es, this message translates to:
  /// **'Internet'**
  String get templateInternet;

  /// No description provided for @templatePhone.
  ///
  /// In es, this message translates to:
  /// **'Celular'**
  String get templatePhone;

  /// No description provided for @templateCreditCard.
  ///
  /// In es, this message translates to:
  /// **'Cuota de la tarjeta'**
  String get templateCreditCard;

  /// No description provided for @templateSoat.
  ///
  /// In es, this message translates to:
  /// **'SOAT'**
  String get templateSoat;

  /// No description provided for @templateVehicleTax.
  ///
  /// In es, this message translates to:
  /// **'Impuesto vehicular'**
  String get templateVehicleTax;

  /// No description provided for @templatePropertyTax.
  ///
  /// In es, this message translates to:
  /// **'Impuesto predial'**
  String get templatePropertyTax;

  /// No description provided for @templateIncomeTax.
  ///
  /// In es, this message translates to:
  /// **'Declaración de renta'**
  String get templateIncomeTax;

  /// No description provided for @obligationDueToday.
  ///
  /// In es, this message translates to:
  /// **'Vence hoy'**
  String get obligationDueToday;

  /// No description provided for @obligationDueIn.
  ///
  /// In es, this message translates to:
  /// **'{days, plural, =1{Vence mañana} other{Vence en {days} días}}'**
  String obligationDueIn(int days);

  /// No description provided for @obligationOverdue.
  ///
  /// In es, this message translates to:
  /// **'{days, plural, =1{Venció ayer} other{Venció hace {days} días}}'**
  String obligationOverdue(int days);

  /// No description provided for @obligationDueOn.
  ///
  /// In es, this message translates to:
  /// **'Vence el {date}'**
  String obligationDueOn(String date);

  /// No description provided for @obligationErrorNotFound.
  ///
  /// In es, this message translates to:
  /// **'Ese pago ya no existe.'**
  String get obligationErrorNotFound;

  /// No description provided for @obligationErrorName.
  ///
  /// In es, this message translates to:
  /// **'Escriban un nombre de hasta 60 caracteres.'**
  String get obligationErrorName;

  /// No description provided for @obligationErrorNotPayable.
  ///
  /// In es, this message translates to:
  /// **'Ese movimiento no puede ser el pago: no sale dinero o ya paga otra obligación.'**
  String get obligationErrorNotPayable;

  /// No description provided for @obligationPayTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Ya pagaron {name}?'**
  String obligationPayTitle(String name);

  /// No description provided for @obligationPayMessage.
  ///
  /// In es, this message translates to:
  /// **'Se marca como pagado el vencimiento actual y pasa al siguiente.'**
  String get obligationPayMessage;

  /// No description provided for @obligationMarkPaid.
  ///
  /// In es, this message translates to:
  /// **'Marcar como pagado'**
  String get obligationMarkPaid;

  /// No description provided for @obligationPaid.
  ///
  /// In es, this message translates to:
  /// **'Pago registrado'**
  String get obligationPaid;

  /// No description provided for @obligationSuggestion.
  ///
  /// In es, this message translates to:
  /// **'¿Es este el pago? {description} · {amount} · {date}'**
  String obligationSuggestion(String description, String amount, String date);

  /// No description provided for @obligationConfirmSuggestion.
  ///
  /// In es, this message translates to:
  /// **'Sí, es el pago'**
  String get obligationConfirmSuggestion;

  /// No description provided for @obligationsTitle.
  ///
  /// In es, this message translates to:
  /// **'Pagos fijos'**
  String get obligationsTitle;

  /// No description provided for @obligationsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Arriendo, servicios, cuotas e impuestos con su próximo vencimiento.'**
  String get obligationsSubtitle;

  /// No description provided for @obligationsEmpty.
  ///
  /// In es, this message translates to:
  /// **'Todavía no tienen pagos fijos.'**
  String get obligationsEmpty;

  /// No description provided for @obligationAdd.
  ///
  /// In es, this message translates to:
  /// **'Añadir pago fijo'**
  String get obligationAdd;

  /// No description provided for @obligationNewTitle.
  ///
  /// In es, this message translates to:
  /// **'Nuevo pago fijo'**
  String get obligationNewTitle;

  /// No description provided for @obligationEditTitle.
  ///
  /// In es, this message translates to:
  /// **'Editar pago fijo'**
  String get obligationEditTitle;

  /// No description provided for @obligationTemplates.
  ///
  /// In es, this message translates to:
  /// **'Plantillas'**
  String get obligationTemplates;

  /// No description provided for @obligationNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get obligationNameLabel;

  /// No description provided for @obligationAmountLabel.
  ///
  /// In es, this message translates to:
  /// **'Valor'**
  String get obligationAmountLabel;

  /// No description provided for @obligationFrequencyLabel.
  ///
  /// In es, this message translates to:
  /// **'Se repite'**
  String get obligationFrequencyLabel;

  /// No description provided for @obligationDueLabel.
  ///
  /// In es, this message translates to:
  /// **'Vence'**
  String get obligationDueLabel;

  /// No description provided for @obligationAccountLabel.
  ///
  /// In es, this message translates to:
  /// **'Se paga de'**
  String get obligationAccountLabel;

  /// No description provided for @obligationAnyAccount.
  ///
  /// In es, this message translates to:
  /// **'Cualquier cuenta'**
  String get obligationAnyAccount;

  /// No description provided for @obligationMatchHelp.
  ///
  /// In es, this message translates to:
  /// **'Cuando llegue un movimiento parecido cerca del vencimiento, NEXO les preguntará si es el pago. Nada se marca como pagado sin que lo confirmen.'**
  String get obligationMatchHelp;

  /// No description provided for @obligationSave.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get obligationSave;

  /// No description provided for @obligationSaved.
  ///
  /// In es, this message translates to:
  /// **'Pago fijo guardado'**
  String get obligationSaved;

  /// No description provided for @obligationArchive.
  ///
  /// In es, this message translates to:
  /// **'Dejar de seguir'**
  String get obligationArchive;

  /// No description provided for @obligationArchiveTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Dejar de seguir {name}?'**
  String obligationArchiveTitle(String name);

  /// No description provided for @obligationArchiveMessage.
  ///
  /// In es, this message translates to:
  /// **'Deja de aparecer en Próximos pagos. Los pagos ya registrados se conservan.'**
  String get obligationArchiveMessage;

  /// No description provided for @obligationArchived.
  ///
  /// In es, this message translates to:
  /// **'Pago fijo archivado'**
  String get obligationArchived;

  /// No description provided for @goalAdd.
  ///
  /// In es, this message translates to:
  /// **'Nueva meta'**
  String get goalAdd;

  /// No description provided for @goalKindEmergency.
  ///
  /// In es, this message translates to:
  /// **'Fondo de emergencias'**
  String get goalKindEmergency;

  /// No description provided for @goalKindTravel.
  ///
  /// In es, this message translates to:
  /// **'Viaje'**
  String get goalKindTravel;

  /// No description provided for @goalKindHousing.
  ///
  /// In es, this message translates to:
  /// **'Vivienda'**
  String get goalKindHousing;

  /// No description provided for @goalKindVehicle.
  ///
  /// In es, this message translates to:
  /// **'Vehículo'**
  String get goalKindVehicle;

  /// No description provided for @goalKindPurchase.
  ///
  /// In es, this message translates to:
  /// **'Compra importante'**
  String get goalKindPurchase;

  /// No description provided for @goalKindCustom.
  ///
  /// In es, this message translates to:
  /// **'Otra'**
  String get goalKindCustom;

  /// No description provided for @goalErrorNotFound.
  ///
  /// In es, this message translates to:
  /// **'Esa meta ya no existe.'**
  String get goalErrorNotFound;

  /// No description provided for @goalErrorInsufficient.
  ///
  /// In es, this message translates to:
  /// **'No pueden retirar más de lo ahorrado.'**
  String get goalErrorInsufficient;

  /// No description provided for @goalErrorName.
  ///
  /// In es, this message translates to:
  /// **'Escriban un nombre de hasta 60 caracteres.'**
  String get goalErrorName;

  /// No description provided for @goalContribute.
  ///
  /// In es, this message translates to:
  /// **'Aportar'**
  String get goalContribute;

  /// No description provided for @goalWithdraw.
  ///
  /// In es, this message translates to:
  /// **'Retirar'**
  String get goalWithdraw;

  /// No description provided for @goalContributeTitle.
  ///
  /// In es, this message translates to:
  /// **'Aportar a {name}'**
  String goalContributeTitle(String name);

  /// No description provided for @goalWithdrawTitle.
  ///
  /// In es, this message translates to:
  /// **'Retirar de {name}'**
  String goalWithdrawTitle(String name);

  /// No description provided for @goalContributeMessage.
  ///
  /// In es, this message translates to:
  /// **'¿Cuánto apartan para esta meta? Es un apartado en NEXO: la plata sigue en su cuenta.'**
  String get goalContributeMessage;

  /// No description provided for @goalWithdrawMessage.
  ///
  /// In es, this message translates to:
  /// **'¿Cuánto sacan de esta meta para usarlo en otra cosa?'**
  String get goalWithdrawMessage;

  /// No description provided for @goalAmountLabel.
  ///
  /// In es, this message translates to:
  /// **'Valor'**
  String get goalAmountLabel;

  /// No description provided for @goalContributed.
  ///
  /// In es, this message translates to:
  /// **'Aporte registrado'**
  String get goalContributed;

  /// No description provided for @goalWithdrawn.
  ///
  /// In es, this message translates to:
  /// **'Retiro registrado'**
  String get goalWithdrawn;

  /// No description provided for @goalAchieved.
  ///
  /// In es, this message translates to:
  /// **'¡Meta alcanzada!'**
  String get goalAchieved;

  /// No description provided for @goalMissing.
  ///
  /// In es, this message translates to:
  /// **'Faltan {amount}'**
  String goalMissing(String amount);

  /// No description provided for @goalBy.
  ///
  /// In es, this message translates to:
  /// **'para {date}'**
  String goalBy(String date);

  /// No description provided for @goalMonthly.
  ///
  /// In es, this message translates to:
  /// **'Aporten {amount} al mes para llegar a tiempo'**
  String goalMonthly(String amount);

  /// No description provided for @goalProgress.
  ///
  /// In es, this message translates to:
  /// **'{percent} % de la meta'**
  String goalProgress(int percent);

  /// No description provided for @goalNewTitle.
  ///
  /// In es, this message translates to:
  /// **'Nueva meta'**
  String get goalNewTitle;

  /// No description provided for @goalEditTitle.
  ///
  /// In es, this message translates to:
  /// **'Editar meta'**
  String get goalEditTitle;

  /// No description provided for @goalNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get goalNameLabel;

  /// No description provided for @goalTargetLabel.
  ///
  /// In es, this message translates to:
  /// **'¿Cuánto necesitan?'**
  String get goalTargetLabel;

  /// No description provided for @goalEmergencySuggestion.
  ///
  /// In es, this message translates to:
  /// **'Sugerido: 6 meses de gasto, unos {amount}.'**
  String goalEmergencySuggestion(String amount);

  /// No description provided for @goalUseSuggestion.
  ///
  /// In es, this message translates to:
  /// **'Usar la sugerencia'**
  String get goalUseSuggestion;

  /// No description provided for @goalDateLabel.
  ///
  /// In es, this message translates to:
  /// **'¿Para cuándo?'**
  String get goalDateLabel;

  /// No description provided for @goalNoDate.
  ///
  /// In es, this message translates to:
  /// **'Sin fecha'**
  String get goalNoDate;

  /// No description provided for @goalClearDate.
  ///
  /// In es, this message translates to:
  /// **'Quitar la fecha'**
  String get goalClearDate;

  /// No description provided for @goalVirtualHelp.
  ///
  /// In es, this message translates to:
  /// **'Con fecha, NEXO calcula cuánto aportar cada mes. Los aportes son apartados en NEXO: la plata no se mueve de sus cuentas.'**
  String get goalVirtualHelp;

  /// No description provided for @goalSave.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get goalSave;

  /// No description provided for @goalSaved.
  ///
  /// In es, this message translates to:
  /// **'Meta guardada'**
  String get goalSaved;

  /// No description provided for @goalArchive.
  ///
  /// In es, this message translates to:
  /// **'Dejar de seguir'**
  String get goalArchive;

  /// No description provided for @goalArchiveTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Dejar de seguir {name}?'**
  String goalArchiveTitle(String name);

  /// No description provided for @goalArchiveMessage.
  ///
  /// In es, this message translates to:
  /// **'Deja de aparecer en Metas. Lo aportado queda registrado.'**
  String get goalArchiveMessage;

  /// No description provided for @goalArchived.
  ///
  /// In es, this message translates to:
  /// **'Meta archivada'**
  String get goalArchived;

  /// No description provided for @gmfMarkExempt.
  ///
  /// In es, this message translates to:
  /// **'Marcar exenta del 4x1000'**
  String get gmfMarkExempt;

  /// No description provided for @gmfUnmarkExempt.
  ///
  /// In es, this message translates to:
  /// **'Quitar la exención del 4x1000'**
  String get gmfUnmarkExempt;

  /// No description provided for @gmfMarked.
  ///
  /// In es, this message translates to:
  /// **'Cuenta marcada como exenta del 4x1000'**
  String get gmfMarked;

  /// No description provided for @gmfUnmarked.
  ///
  /// In es, this message translates to:
  /// **'La cuenta ya no está exenta del 4x1000'**
  String get gmfUnmarked;

  /// No description provided for @gmfExemptShort.
  ///
  /// In es, this message translates to:
  /// **'Exenta 4x1000'**
  String get gmfExemptShort;

  /// No description provided for @availableTitle.
  ///
  /// In es, this message translates to:
  /// **'Pueden gastar'**
  String get availableTitle;

  /// No description provided for @availableUntil.
  ///
  /// In es, this message translates to:
  /// **'hasta el {date} ({income})'**
  String availableUntil(String date, String income);

  /// No description provided for @availableNext30.
  ///
  /// In es, this message translates to:
  /// **'en los próximos 30 días'**
  String get availableNext30;

  /// No description provided for @availableShort.
  ///
  /// In es, this message translates to:
  /// **'No alcanza para los pagos fijos y lo reservado'**
  String get availableShort;

  /// No description provided for @availableBalance.
  ///
  /// In es, this message translates to:
  /// **'En las cuentas'**
  String get availableBalance;

  /// No description provided for @availableCommitted.
  ///
  /// In es, this message translates to:
  /// **'Pagos fijos (con 4x1000)'**
  String get availableCommitted;

  /// No description provided for @availableReserved.
  ///
  /// In es, this message translates to:
  /// **'Reservado en metas'**
  String get availableReserved;

  /// No description provided for @availableCommittedTitle.
  ///
  /// In es, this message translates to:
  /// **'Pagos que se cuentan hasta el {date}'**
  String availableCommittedTitle(String date);

  /// No description provided for @availableNoCommitted.
  ///
  /// In es, this message translates to:
  /// **'Ningún pago fijo vence antes del próximo ingreso.'**
  String get availableNoCommitted;

  /// No description provided for @availableItemGmf.
  ///
  /// In es, this message translates to:
  /// **'{date} · incluye {gmf} de 4x1000'**
  String availableItemGmf(String date, String gmf);

  /// No description provided for @availableHelp.
  ///
  /// In es, this message translates to:
  /// **'El disponible es lo que hay en las cuentas de Presupuesto mensual (en todas si no marcaron ninguna; sin tarjetas), menos sus pagos fijos que vencen antes del próximo ingreso esperado, menos lo reservado en metas que no alcanzan a cubrir las demás cuentas. La deuda de las tarjetas cuenta a través de su pago fijo.'**
  String get availableHelp;

  /// No description provided for @incomesTitle.
  ///
  /// In es, this message translates to:
  /// **'Ingresos esperados'**
  String get incomesTitle;

  /// No description provided for @incomesEmpty.
  ///
  /// In es, this message translates to:
  /// **'Añadan sus ingresos (sueldo, quincena, prima) para saber hasta cuándo tiene que alcanzar la plata. Sin ingresos se cuentan 30 días.'**
  String get incomesEmpty;

  /// No description provided for @incomeAdd.
  ///
  /// In es, this message translates to:
  /// **'Añadir ingreso esperado'**
  String get incomeAdd;

  /// No description provided for @incomeNewTitle.
  ///
  /// In es, this message translates to:
  /// **'Nuevo ingreso esperado'**
  String get incomeNewTitle;

  /// No description provided for @incomeEditTitle.
  ///
  /// In es, this message translates to:
  /// **'Editar ingreso esperado'**
  String get incomeEditTitle;

  /// No description provided for @incomeDateLabel.
  ///
  /// In es, this message translates to:
  /// **'Llega el'**
  String get incomeDateLabel;

  /// No description provided for @incomeAccountLabel.
  ///
  /// In es, this message translates to:
  /// **'Llega a'**
  String get incomeAccountLabel;

  /// No description provided for @incomeHelp.
  ///
  /// In es, this message translates to:
  /// **'Cuando llegue un movimiento parecido cerca de la fecha, NEXO les preguntará si es este ingreso.'**
  String get incomeHelp;

  /// No description provided for @incomeSaved.
  ///
  /// In es, this message translates to:
  /// **'Ingreso esperado guardado'**
  String get incomeSaved;

  /// No description provided for @incomeArchived.
  ///
  /// In es, this message translates to:
  /// **'Ingreso esperado archivado'**
  String get incomeArchived;

  /// No description provided for @incomeNext.
  ///
  /// In es, this message translates to:
  /// **'Próximo: {date}'**
  String incomeNext(String date);

  /// No description provided for @incomeSuggestion.
  ///
  /// In es, this message translates to:
  /// **'¿Es este? {description} · {amount} · {date}'**
  String incomeSuggestion(String description, String amount, String date);

  /// No description provided for @incomeConfirmSuggestion.
  ///
  /// In es, this message translates to:
  /// **'Sí, es este ingreso'**
  String get incomeConfirmSuggestion;

  /// No description provided for @incomeMarkReceived.
  ///
  /// In es, this message translates to:
  /// **'Marcar como recibido'**
  String get incomeMarkReceived;

  /// No description provided for @incomeReceived.
  ///
  /// In es, this message translates to:
  /// **'Ingreso registrado'**
  String get incomeReceived;

  /// No description provided for @incomeErrorNotFound.
  ///
  /// In es, this message translates to:
  /// **'Ese ingreso ya no existe.'**
  String get incomeErrorNotFound;

  /// No description provided for @incomeErrorNotReceivable.
  ///
  /// In es, this message translates to:
  /// **'Ese movimiento no puede ser el ingreso: no entra dinero o ya está asignado.'**
  String get incomeErrorNotReceivable;

  /// No description provided for @incomeTemplateSalary.
  ///
  /// In es, this message translates to:
  /// **'Sueldo'**
  String get incomeTemplateSalary;

  /// No description provided for @incomeTemplateBiweekly.
  ///
  /// In es, this message translates to:
  /// **'Quincena'**
  String get incomeTemplateBiweekly;

  /// No description provided for @incomeTemplateJuneBonus.
  ///
  /// In es, this message translates to:
  /// **'Prima de junio'**
  String get incomeTemplateJuneBonus;

  /// No description provided for @incomeTemplateDecemberBonus.
  ///
  /// In es, this message translates to:
  /// **'Prima de diciembre'**
  String get incomeTemplateDecemberBonus;

  /// No description provided for @incomeTemplateSeverance.
  ///
  /// In es, this message translates to:
  /// **'Cesantías (si las retiran)'**
  String get incomeTemplateSeverance;

  /// No description provided for @distributionTitle.
  ///
  /// In es, this message translates to:
  /// **'Reparto del ingreso'**
  String get distributionTitle;

  /// No description provided for @distributionSubtitle.
  ///
  /// In es, this message translates to:
  /// **'{description} · {date}'**
  String distributionSubtitle(String description, String date);

  /// No description provided for @distributionObligations.
  ///
  /// In es, this message translates to:
  /// **'Pagos fijos'**
  String get distributionObligations;

  /// No description provided for @distributionVariable.
  ///
  /// In es, this message translates to:
  /// **'Gastos del mes'**
  String get distributionVariable;

  /// No description provided for @distributionGoal.
  ///
  /// In es, this message translates to:
  /// **'Meta'**
  String get distributionGoal;

  /// No description provided for @distributionPersonal.
  ///
  /// In es, this message translates to:
  /// **'Libre de {name}'**
  String distributionPersonal(String name);

  /// No description provided for @distributionMember.
  ///
  /// In es, this message translates to:
  /// **'un miembro'**
  String get distributionMember;

  /// No description provided for @distributionFlexible.
  ///
  /// In es, this message translates to:
  /// **'Flexible'**
  String get distributionFlexible;

  /// No description provided for @distributionWhyObligations.
  ///
  /// In es, this message translates to:
  /// **'Pagos fijos hasta el {date}: {amount} con 4x1000'**
  String distributionWhyObligations(String amount, String date);

  /// No description provided for @distributionWhyVariable.
  ///
  /// In es, this message translates to:
  /// **'Lo que queda de los presupuestos del mes: {amount}'**
  String distributionWhyVariable(String amount);

  /// No description provided for @distributionWhyGoalMonthly.
  ///
  /// In es, this message translates to:
  /// **'Su aporte mensual para llegar a tiempo es {amount}'**
  String distributionWhyGoalMonthly(String amount);

  /// No description provided for @distributionWhyGoalEmergency.
  ///
  /// In es, this message translates to:
  /// **'El 10 % del ingreso para el fondo de emergencias'**
  String get distributionWhyGoalEmergency;

  /// No description provided for @distributionWhyPersonal.
  ///
  /// In es, this message translates to:
  /// **'El 5 % del ingreso para usar sin dar explicaciones'**
  String get distributionWhyPersonal;

  /// No description provided for @distributionWhyFlexible.
  ///
  /// In es, this message translates to:
  /// **'Lo que queda, para imprevistos o para más ahorro'**
  String get distributionWhyFlexible;

  /// No description provided for @distributionInformative.
  ///
  /// In es, this message translates to:
  /// **'ya se cuenta en el disponible'**
  String get distributionInformative;

  /// No description provided for @distributionEditMessage.
  ///
  /// In es, this message translates to:
  /// **'Cambien el valor de esta partida. La suma no puede pasar del ingreso.'**
  String get distributionEditMessage;

  /// No description provided for @distributionAssigned.
  ///
  /// In es, this message translates to:
  /// **'Asignado: {assigned} de {income}'**
  String distributionAssigned(String assigned, String income);

  /// No description provided for @distributionOver.
  ///
  /// In es, this message translates to:
  /// **'Se pasan del ingreso por {amount}'**
  String distributionOver(String amount);

  /// No description provided for @distributionHelp.
  ///
  /// In es, this message translates to:
  /// **'Al aprobar, los aportes a metas se registran y los montos libres quedan reservados: bajan del disponible. No se mueve plata de las cuentas. Basta con que uno de los dos apruebe.'**
  String get distributionHelp;

  /// No description provided for @distributionWasApproved.
  ///
  /// In es, this message translates to:
  /// **'Aprobado por {name}.'**
  String distributionWasApproved(String name);

  /// No description provided for @distributionWasRejected.
  ///
  /// In es, this message translates to:
  /// **'Rechazado.'**
  String get distributionWasRejected;

  /// No description provided for @distributionApprove.
  ///
  /// In es, this message translates to:
  /// **'Aprobar reparto'**
  String get distributionApprove;

  /// No description provided for @distributionReject.
  ///
  /// In es, this message translates to:
  /// **'Rechazar'**
  String get distributionReject;

  /// No description provided for @distributionApproved.
  ///
  /// In es, this message translates to:
  /// **'Reparto aprobado'**
  String get distributionApproved;

  /// No description provided for @distributionRejected.
  ///
  /// In es, this message translates to:
  /// **'Reparto rechazado'**
  String get distributionRejected;

  /// No description provided for @distributionPrepare.
  ///
  /// In es, this message translates to:
  /// **'Repartir este ingreso'**
  String get distributionPrepare;

  /// No description provided for @distributionHomeTitle.
  ///
  /// In es, this message translates to:
  /// **'NEXO preparó un reparto'**
  String get distributionHomeTitle;

  /// No description provided for @distributionHomeMessage.
  ///
  /// In es, this message translates to:
  /// **'Para {description} ({amount}). Revísenlo y apruébenlo.'**
  String distributionHomeMessage(String description, String amount);

  /// No description provided for @distributionErrorNotDistributable.
  ///
  /// In es, this message translates to:
  /// **'Solo se reparte un ingreso vigente.'**
  String get distributionErrorNotDistributable;

  /// No description provided for @distributionErrorNotPending.
  ///
  /// In es, this message translates to:
  /// **'Ese reparto ya se aprobó o se rechazó.'**
  String get distributionErrorNotPending;

  /// No description provided for @distributionErrorOverIncome.
  ///
  /// In es, this message translates to:
  /// **'Las partidas suman más que el ingreso.'**
  String get distributionErrorOverIncome;

  /// No description provided for @distributionErrorOverAvailable.
  ///
  /// In es, this message translates to:
  /// **'Lo que se reserva pasa del dinero disponible. Bajen las metas o los montos libres.'**
  String get distributionErrorOverAvailable;

  /// No description provided for @reservationErrorNotFound.
  ///
  /// In es, this message translates to:
  /// **'Ese monto ya se usó.'**
  String get reservationErrorNotFound;

  /// No description provided for @reservationsTitle.
  ///
  /// In es, this message translates to:
  /// **'Montos libres reservados'**
  String get reservationsTitle;

  /// No description provided for @reservationRelease.
  ///
  /// In es, this message translates to:
  /// **'Ya lo usé'**
  String get reservationRelease;

  /// No description provided for @availableReservedAll.
  ///
  /// In es, this message translates to:
  /// **'Reservado (metas y montos libres)'**
  String get availableReservedAll;

  /// No description provided for @forecastUnavailable.
  ///
  /// In es, this message translates to:
  /// **'La proyección y el simulador necesitan conexión con el servidor.'**
  String get forecastUnavailable;

  /// No description provided for @projectionTitle.
  ///
  /// In es, this message translates to:
  /// **'Proyección'**
  String get projectionTitle;

  /// No description provided for @projectionEntry.
  ///
  /// In es, this message translates to:
  /// **'Cómo quedaría la plata en los próximos días y meses.'**
  String get projectionEntry;

  /// No description provided for @horizonDays.
  ///
  /// In es, this message translates to:
  /// **'{days} días'**
  String horizonDays(int days);

  /// No description provided for @horizon12Months.
  ///
  /// In es, this message translates to:
  /// **'12 meses'**
  String get horizon12Months;

  /// No description provided for @projectionEnd.
  ///
  /// In es, this message translates to:
  /// **'Saldo proyectado al {date}'**
  String projectionEnd(String date);

  /// No description provided for @projectionChartLabel.
  ///
  /// In es, this message translates to:
  /// **'Gráfica del saldo proyectado; el punto más bajo es {amount} el {date}'**
  String projectionChartLabel(String amount, String date);

  /// No description provided for @projectionLowest.
  ///
  /// In es, this message translates to:
  /// **'Punto más bajo: {amount} el {date}'**
  String projectionLowest(String amount, String date);

  /// No description provided for @riskOk.
  ///
  /// In es, this message translates to:
  /// **'No toca lo reservado.'**
  String get riskOk;

  /// No description provided for @riskTight.
  ///
  /// In es, this message translates to:
  /// **'Justo: tocaría lo reservado para metas y montos libres.'**
  String get riskTight;

  /// No description provided for @riskShort.
  ///
  /// In es, this message translates to:
  /// **'No alcanza: el saldo quedaría en negativo.'**
  String get riskShort;

  /// No description provided for @projectionVariableHistory.
  ///
  /// In es, this message translates to:
  /// **'Gasto variable estimado: {amount} al día (promedio de los últimos días).'**
  String projectionVariableHistory(String amount);

  /// No description provided for @projectionVariableBudgets.
  ///
  /// In es, this message translates to:
  /// **'Gasto variable estimado: {amount} al día (según sus presupuestos; aún hay poca historia).'**
  String projectionVariableBudgets(String amount);

  /// No description provided for @projectionVariableNone.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay gastos para estimar el gasto variable.'**
  String get projectionVariableNone;

  /// No description provided for @projectionCapacity.
  ///
  /// In es, this message translates to:
  /// **'Capacidad de ahorro: {amount} al mes'**
  String projectionCapacity(String amount);

  /// No description provided for @projectionMonthDetail.
  ///
  /// In es, this message translates to:
  /// **'Entra {incomes} · pagos fijos {obligations} · variable estimado {variable}'**
  String projectionMonthDetail(
    String incomes,
    String obligations,
    String variable,
  );

  /// No description provided for @projectionUpcoming.
  ///
  /// In es, this message translates to:
  /// **'Lo que viene'**
  String get projectionUpcoming;

  /// No description provided for @projectionNoEvents.
  ///
  /// In es, this message translates to:
  /// **'Ningún pago fijo ni ingreso esperado en este periodo.'**
  String get projectionNoEvents;

  /// No description provided for @projectionHelp.
  ///
  /// In es, this message translates to:
  /// **'Parte del saldo de hoy en sus cuentas (sin tarjetas), suma los ingresos esperados, resta los pagos fijos con su 4x1000 y un gasto variable estimado cada día. Lo programado y lo esperado son datos suyos; el gasto variable es una estimación.'**
  String get projectionHelp;

  /// No description provided for @certaintyScheduled.
  ///
  /// In es, this message translates to:
  /// **'Programado'**
  String get certaintyScheduled;

  /// No description provided for @certaintyExpected.
  ///
  /// In es, this message translates to:
  /// **'Esperado'**
  String get certaintyExpected;

  /// No description provided for @certaintyEstimated.
  ///
  /// In es, this message translates to:
  /// **'Estimado'**
  String get certaintyEstimated;

  /// No description provided for @certaintyPurchase.
  ///
  /// In es, this message translates to:
  /// **'Compra'**
  String get certaintyPurchase;

  /// No description provided for @simulatorTitle.
  ///
  /// In es, this message translates to:
  /// **'Simulador de compras'**
  String get simulatorTitle;

  /// No description provided for @simulatorSubtitle.
  ///
  /// In es, this message translates to:
  /// **'NEXO mira el año completo, no solo el saldo de hoy.'**
  String get simulatorSubtitle;

  /// No description provided for @simulatorNameLabel.
  ///
  /// In es, this message translates to:
  /// **'¿Qué quieren comprar?'**
  String get simulatorNameLabel;

  /// No description provided for @simulatorDefaultName.
  ///
  /// In es, this message translates to:
  /// **'Compra'**
  String get simulatorDefaultName;

  /// No description provided for @simulatorAmountLabel.
  ///
  /// In es, this message translates to:
  /// **'Valor'**
  String get simulatorAmountLabel;

  /// No description provided for @simulatorFromAccount.
  ///
  /// In es, this message translates to:
  /// **'Desde una cuenta'**
  String get simulatorFromAccount;

  /// No description provided for @simulatorWithCard.
  ///
  /// In es, this message translates to:
  /// **'Con tarjeta'**
  String get simulatorWithCard;

  /// No description provided for @simulatorInstallments.
  ///
  /// In es, this message translates to:
  /// **'Cuotas'**
  String get simulatorInstallments;

  /// No description provided for @simulatorRate.
  ///
  /// In es, this message translates to:
  /// **'Interés mensual %'**
  String get simulatorRate;

  /// No description provided for @simulatorExtraLabel.
  ///
  /// In es, this message translates to:
  /// **'Gastos asociados (envío, instalación…)'**
  String get simulatorExtraLabel;

  /// No description provided for @simulatorDateLabel.
  ///
  /// In es, this message translates to:
  /// **'¿Cuándo?'**
  String get simulatorDateLabel;

  /// No description provided for @simulatorRun.
  ///
  /// In es, this message translates to:
  /// **'Simular'**
  String get simulatorRun;

  /// No description provided for @simulatorErrorInvalid.
  ///
  /// In es, this message translates to:
  /// **'Revisen el valor, las cuotas (1 a 48) y el interés (0 a 10 %).'**
  String get simulatorErrorInvalid;

  /// No description provided for @simulatorErrorInstallments.
  ///
  /// In es, this message translates to:
  /// **'Entre 1 y 48'**
  String get simulatorErrorInstallments;

  /// No description provided for @simulatorErrorRate.
  ///
  /// In es, this message translates to:
  /// **'Entre 0 y 10'**
  String get simulatorErrorRate;

  /// No description provided for @simulatorTotal.
  ///
  /// In es, this message translates to:
  /// **'Costo total: {amount}'**
  String simulatorTotal(String amount);

  /// No description provided for @simulatorMonthly.
  ///
  /// In es, this message translates to:
  /// **'cuota de {amount}'**
  String simulatorMonthly(String amount);

  /// No description provided for @simulatorInterest.
  ///
  /// In es, this message translates to:
  /// **'{amount} de intereses'**
  String simulatorInterest(String amount);

  /// No description provided for @simulatorNowTitle.
  ///
  /// In es, this message translates to:
  /// **'Comprar en la fecha elegida'**
  String get simulatorNowTitle;

  /// No description provided for @simulatorTouchesReserved.
  ///
  /// In es, this message translates to:
  /// **'Tocaría {amount} de lo reservado para metas y montos libres.'**
  String simulatorTouchesReserved(String amount);

  /// No description provided for @simulatorLaterTitle.
  ///
  /// In es, this message translates to:
  /// **'Comprar más adelante'**
  String get simulatorLaterTitle;

  /// No description provided for @simulatorLaterNotNeeded.
  ///
  /// In es, this message translates to:
  /// **'No hace falta esperar.'**
  String get simulatorLaterNotNeeded;

  /// No description provided for @simulatorLaterDate.
  ///
  /// In es, this message translates to:
  /// **'Desde el {date} se puede sin tocar lo reservado.'**
  String simulatorLaterDate(String date);

  /// No description provided for @simulatorLaterNone.
  ///
  /// In es, this message translates to:
  /// **'En el próximo año no hay una fecha en que alcance sin tocar lo reservado.'**
  String get simulatorLaterNone;

  /// No description provided for @simulatorAdjustTitle.
  ///
  /// In es, this message translates to:
  /// **'Ajustando otros gastos'**
  String get simulatorAdjustTitle;

  /// No description provided for @simulatorAdjustNotNeeded.
  ///
  /// In es, this message translates to:
  /// **'No hace falta ajustar nada.'**
  String get simulatorAdjustNotNeeded;

  /// No description provided for @simulatorAdjustCut.
  ///
  /// In es, this message translates to:
  /// **'{months, plural, =1{Gastar {amount} menos este mes:} other{Gastar {amount} menos al mes durante {months} meses:}}'**
  String simulatorAdjustCut(String amount, int months);

  /// No description provided for @simulatorAdjustCategory.
  ///
  /// In es, this message translates to:
  /// **'{category}: {amount} menos al mes'**
  String simulatorAdjustCategory(String category, String amount);

  /// No description provided for @simulatorAdjustNotEnough.
  ///
  /// In es, this message translates to:
  /// **'Ni recortando a la mitad lo flexible alcanza.'**
  String get simulatorAdjustNotEnough;

  /// No description provided for @simulatorHelp.
  ///
  /// In es, this message translates to:
  /// **'Es una simulación con sus datos de hoy; no compra ni reserva nada.'**
  String get simulatorHelp;

  /// No description provided for @accountCategoryMonthlyBudget.
  ///
  /// In es, this message translates to:
  /// **'Presupuesto mensual'**
  String get accountCategoryMonthlyBudget;

  /// No description provided for @accountCategorySavings.
  ///
  /// In es, this message translates to:
  /// **'Ahorros'**
  String get accountCategorySavings;

  /// No description provided for @accountCategoryOther.
  ///
  /// In es, this message translates to:
  /// **'Otras'**
  String get accountCategoryOther;

  /// No description provided for @accountCategoryLabel.
  ///
  /// In es, this message translates to:
  /// **'Categoría'**
  String get accountCategoryLabel;

  /// No description provided for @accountCategoryHelp.
  ///
  /// In es, this message translates to:
  /// **'Ordena tus cuentas: primero el presupuesto mensual, luego los ahorros y después las demás.'**
  String get accountCategoryHelp;

  /// No description provided for @accountCategoryNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre de la categoría (opcional)'**
  String get accountCategoryNameLabel;

  /// No description provided for @accountCategoryNameHint.
  ///
  /// In es, this message translates to:
  /// **'Por ejemplo, Viajes'**
  String get accountCategoryNameHint;

  /// No description provided for @financeErrorAccountCategory.
  ///
  /// In es, this message translates to:
  /// **'Elige una categoría válida; el nombre puede tener hasta 30 caracteres.'**
  String get financeErrorAccountCategory;

  /// No description provided for @accountEdit.
  ///
  /// In es, this message translates to:
  /// **'Editar cuenta'**
  String get accountEdit;

  /// No description provided for @accountEditTitle.
  ///
  /// In es, this message translates to:
  /// **'Editar cuenta'**
  String get accountEditTitle;

  /// No description provided for @accountEditSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Cambia el nombre, el banco o la categoría.'**
  String get accountEditSubtitle;

  /// No description provided for @accountEditHelp.
  ///
  /// In es, this message translates to:
  /// **'El saldo y los movimientos no cambian. Para corregir el saldo usa «Actualizar saldo».'**
  String get accountEditHelp;

  /// No description provided for @accountSave.
  ///
  /// In es, this message translates to:
  /// **'Guardar cambios'**
  String get accountSave;

  /// No description provided for @accountSaved.
  ///
  /// In es, this message translates to:
  /// **'Cuenta actualizada'**
  String get accountSaved;

  /// No description provided for @homeAccountsTitle.
  ///
  /// In es, this message translates to:
  /// **'Cuentas'**
  String get homeAccountsTitle;

  /// No description provided for @profileOpen.
  ///
  /// In es, this message translates to:
  /// **'Ver su perfil'**
  String get profileOpen;

  /// No description provided for @profileNoName.
  ///
  /// In es, this message translates to:
  /// **'Su perfil'**
  String get profileNoName;

  /// No description provided for @appVersionLabel.
  ///
  /// In es, this message translates to:
  /// **'NEXO · versión {version}'**
  String appVersionLabel(String version);

  /// No description provided for @profileTitle.
  ///
  /// In es, this message translates to:
  /// **'Perfil'**
  String get profileTitle;

  /// No description provided for @profileSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Así los ven en el hogar.'**
  String get profileSubtitle;

  /// No description provided for @profileLocal.
  ///
  /// In es, this message translates to:
  /// **'Están usando NEXO sin cuenta, solo en este teléfono.'**
  String get profileLocal;

  /// No description provided for @profilePhotoAdd.
  ///
  /// In es, this message translates to:
  /// **'Elegir foto'**
  String get profilePhotoAdd;

  /// No description provided for @profilePhotoChange.
  ///
  /// In es, this message translates to:
  /// **'Cambiar foto'**
  String get profilePhotoChange;

  /// No description provided for @profilePhotoRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar foto'**
  String get profilePhotoRemove;

  /// No description provided for @profilePhotoSaved.
  ///
  /// In es, this message translates to:
  /// **'Foto actualizada'**
  String get profilePhotoSaved;

  /// No description provided for @profilePhotoRemoved.
  ///
  /// In es, this message translates to:
  /// **'Foto quitada'**
  String get profilePhotoRemoved;

  /// No description provided for @profilePhotoInvalid.
  ///
  /// In es, this message translates to:
  /// **'No se pudo leer esa imagen. Prueben con otra foto.'**
  String get profilePhotoInvalid;

  /// No description provided for @profilePhotoError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar la foto. Inténtenlo de nuevo.'**
  String get profilePhotoError;

  /// No description provided for @profilePhotoLoadError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar la foto.'**
  String get profilePhotoLoadError;

  /// No description provided for @loansTitle.
  ///
  /// In es, this message translates to:
  /// **'Préstamos'**
  String get loansTitle;

  /// No description provided for @loansSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Dinero que prestaron y lo que falta por recuperar.'**
  String get loansSubtitle;

  /// No description provided for @loansAdd.
  ///
  /// In es, this message translates to:
  /// **'Registrar préstamo'**
  String get loansAdd;

  /// No description provided for @loansEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Sin préstamos'**
  String get loansEmptyTitle;

  /// No description provided for @loansEmptyMessage.
  ///
  /// In es, this message translates to:
  /// **'Cuando presten dinero, regístrenlo aquí: NEXO lo cuenta como dinero por cobrar, no como gasto.'**
  String get loansEmptyMessage;

  /// No description provided for @loansLent.
  ///
  /// In es, this message translates to:
  /// **'Prestado'**
  String get loansLent;

  /// No description provided for @loansPending.
  ///
  /// In es, this message translates to:
  /// **'Por recuperar'**
  String get loansPending;

  /// No description provided for @loansRecovered.
  ///
  /// In es, this message translates to:
  /// **'Recuperado'**
  String get loansRecovered;

  /// No description provided for @loansOverdueCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Ninguno vencido} =1{1 vencido} other{{count} vencidos}}'**
  String loansOverdueCount(int count);

  /// No description provided for @loansSectionOverdue.
  ///
  /// In es, this message translates to:
  /// **'Vencidos'**
  String get loansSectionOverdue;

  /// No description provided for @loansSectionActive.
  ///
  /// In es, this message translates to:
  /// **'Activos'**
  String get loansSectionActive;

  /// No description provided for @loansSectionFinished.
  ///
  /// In es, this message translates to:
  /// **'Finalizados'**
  String get loansSectionFinished;

  /// No description provided for @loanStatusActive.
  ///
  /// In es, this message translates to:
  /// **'Activo'**
  String get loanStatusActive;

  /// No description provided for @loanStatusPartial.
  ///
  /// In es, this message translates to:
  /// **'Parcialmente recuperado'**
  String get loanStatusPartial;

  /// No description provided for @loanStatusOverdue.
  ///
  /// In es, this message translates to:
  /// **'Vencido'**
  String get loanStatusOverdue;

  /// No description provided for @loanStatusRepaid.
  ///
  /// In es, this message translates to:
  /// **'Recuperado'**
  String get loanStatusRepaid;

  /// No description provided for @loanStatusCancelled.
  ///
  /// In es, this message translates to:
  /// **'Cancelado'**
  String get loanStatusCancelled;

  /// No description provided for @loanInitial.
  ///
  /// In es, this message translates to:
  /// **'Valor inicial'**
  String get loanInitial;

  /// No description provided for @loanLentOn.
  ///
  /// In es, this message translates to:
  /// **'Prestado: {date}'**
  String loanLentOn(String date);

  /// No description provided for @loanDueOn.
  ///
  /// In es, this message translates to:
  /// **'Devolución: {date}'**
  String loanDueOn(String date);

  /// No description provided for @loanNoDue.
  ///
  /// In es, this message translates to:
  /// **'Sin fecha de devolución'**
  String get loanNoDue;

  /// No description provided for @loanFormTitle.
  ///
  /// In es, this message translates to:
  /// **'Nuevo préstamo'**
  String get loanFormTitle;

  /// No description provided for @loanFormSubtitle.
  ///
  /// In es, this message translates to:
  /// **'El dinero sale de la cuenta que elijan y queda como dinero por cobrar.'**
  String get loanFormSubtitle;

  /// No description provided for @loanEditTitle.
  ///
  /// In es, this message translates to:
  /// **'Editar préstamo'**
  String get loanEditTitle;

  /// No description provided for @loanEditSubtitle.
  ///
  /// In es, this message translates to:
  /// **'El valor y la fecha no cambian: para corregirlos, cancelen el préstamo y regístrenlo de nuevo. Si el dinero salió de otra cuenta, cámbienla en «Sale de».'**
  String get loanEditSubtitle;

  /// No description provided for @loanBorrowerLabel.
  ///
  /// In es, this message translates to:
  /// **'Persona'**
  String get loanBorrowerLabel;

  /// No description provided for @loanBorrowerHint.
  ///
  /// In es, this message translates to:
  /// **'¿A quién le prestaron?'**
  String get loanBorrowerHint;

  /// No description provided for @loanAmountLabel.
  ///
  /// In es, this message translates to:
  /// **'Valor prestado'**
  String get loanAmountLabel;

  /// No description provided for @loanSourceLabel.
  ///
  /// In es, this message translates to:
  /// **'Sale de'**
  String get loanSourceLabel;

  /// No description provided for @loanLentOnLabel.
  ///
  /// In es, this message translates to:
  /// **'Prestado el'**
  String get loanLentOnLabel;

  /// No description provided for @loanDueLabel.
  ///
  /// In es, this message translates to:
  /// **'Devolución'**
  String get loanDueLabel;

  /// No description provided for @loanDueClear.
  ///
  /// In es, this message translates to:
  /// **'Quitar fecha'**
  String get loanDueClear;

  /// No description provided for @loanDescriptionLabel.
  ///
  /// In es, this message translates to:
  /// **'Descripción'**
  String get loanDescriptionLabel;

  /// No description provided for @loanDescriptionHint.
  ///
  /// In es, this message translates to:
  /// **'Por ejemplo, arreglo del carro'**
  String get loanDescriptionHint;

  /// No description provided for @loanNotesLabel.
  ///
  /// In es, this message translates to:
  /// **'Notas'**
  String get loanNotesLabel;

  /// No description provided for @loanSave.
  ///
  /// In es, this message translates to:
  /// **'Registrar préstamo'**
  String get loanSave;

  /// No description provided for @loanSaveChanges.
  ///
  /// In es, this message translates to:
  /// **'Guardar cambios'**
  String get loanSaveChanges;

  /// No description provided for @loanCreated.
  ///
  /// In es, this message translates to:
  /// **'Préstamo registrado'**
  String get loanCreated;

  /// No description provided for @loanUpdated.
  ///
  /// In es, this message translates to:
  /// **'Préstamo actualizado'**
  String get loanUpdated;

  /// No description provided for @loanFromTransaction.
  ///
  /// In es, this message translates to:
  /// **'Se usa el movimiento «{description}» ({amount}, {date}): deja de contar como gasto.'**
  String loanFromTransaction(String description, String amount, String date);

  /// No description provided for @loanRepay.
  ///
  /// In es, this message translates to:
  /// **'Registrar abono'**
  String get loanRepay;

  /// No description provided for @loanRepayTitle.
  ///
  /// In es, this message translates to:
  /// **'Abono de {name}'**
  String loanRepayTitle(String name);

  /// No description provided for @loanRepaySubtitle.
  ///
  /// In es, this message translates to:
  /// **'Falta {amount}. El dinero vuelve a la cuenta de la que salió el préstamo y no cuenta como ingreso del mes.'**
  String loanRepaySubtitle(String amount);

  /// No description provided for @loanRepayAmountLabel.
  ///
  /// In es, this message translates to:
  /// **'Valor recibido'**
  String get loanRepayAmountLabel;

  /// No description provided for @loanRepayAll.
  ///
  /// In es, this message translates to:
  /// **'Pagó todo'**
  String get loanRepayAll;

  /// No description provided for @loanRepayAccountLabel.
  ///
  /// In es, this message translates to:
  /// **'Vuelve a'**
  String get loanRepayAccountLabel;

  /// No description provided for @loanRepayDateLabel.
  ///
  /// In es, this message translates to:
  /// **'Fecha'**
  String get loanRepayDateLabel;

  /// No description provided for @loanRepaySave.
  ///
  /// In es, this message translates to:
  /// **'Guardar abono'**
  String get loanRepaySave;

  /// No description provided for @loanRepaid.
  ///
  /// In es, this message translates to:
  /// **'Abono registrado'**
  String get loanRepaid;

  /// No description provided for @loanEdit.
  ///
  /// In es, this message translates to:
  /// **'Editar'**
  String get loanEdit;

  /// No description provided for @loanCancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar préstamo'**
  String get loanCancel;

  /// No description provided for @loanCancelConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Cancelar este préstamo?'**
  String get loanCancelConfirmTitle;

  /// No description provided for @loanCancelConfirmMessage.
  ///
  /// In es, this message translates to:
  /// **'Úsenlo si lo registraron por error: se anula el desembolso y el dinero vuelve al saldo de {account}. Queda en el historial.'**
  String loanCancelConfirmMessage(String account);

  /// No description provided for @loanCancelled.
  ///
  /// In es, this message translates to:
  /// **'Préstamo cancelado'**
  String get loanCancelled;

  /// No description provided for @loanHistory.
  ///
  /// In es, this message translates to:
  /// **'Historial'**
  String get loanHistory;

  /// No description provided for @loanEventCreated.
  ///
  /// In es, this message translates to:
  /// **'Préstamo registrado'**
  String get loanEventCreated;

  /// No description provided for @loanEventDisbursed.
  ///
  /// In es, this message translates to:
  /// **'Desembolso'**
  String get loanEventDisbursed;

  /// No description provided for @loanEventRepayment.
  ///
  /// In es, this message translates to:
  /// **'Abono'**
  String get loanEventRepayment;

  /// No description provided for @loanEventRepaymentReversed.
  ///
  /// In es, this message translates to:
  /// **'Abono anulado'**
  String get loanEventRepaymentReversed;

  /// No description provided for @loanEventUpdated.
  ///
  /// In es, this message translates to:
  /// **'Datos cambiados'**
  String get loanEventUpdated;

  /// No description provided for @loanEventCancelled.
  ///
  /// In es, this message translates to:
  /// **'Préstamo cancelado'**
  String get loanEventCancelled;

  /// No description provided for @loanEventReversed.
  ///
  /// In es, this message translates to:
  /// **'Anulado'**
  String get loanEventReversed;

  /// No description provided for @loanReverseConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Anular este abono?'**
  String get loanReverseConfirmTitle;

  /// No description provided for @loanReverseConfirmMessage.
  ///
  /// In es, this message translates to:
  /// **'Se anula su movimiento y lo pendiente vuelve a subir. Queda en el historial.'**
  String get loanReverseConfirmMessage;

  /// No description provided for @loanReverseAction.
  ///
  /// In es, this message translates to:
  /// **'Anular abono'**
  String get loanReverseAction;

  /// No description provided for @loanReversed.
  ///
  /// In es, this message translates to:
  /// **'Abono anulado'**
  String get loanReversed;

  /// No description provided for @loanSourceAccount.
  ///
  /// In es, this message translates to:
  /// **'Cuenta de origen'**
  String get loanSourceAccount;

  /// No description provided for @loanNotes.
  ///
  /// In es, this message translates to:
  /// **'Notas'**
  String get loanNotes;

  /// No description provided for @loanErrorBorrower.
  ///
  /// In es, this message translates to:
  /// **'Escriban el nombre de la persona (hasta 60 caracteres).'**
  String get loanErrorBorrower;

  /// No description provided for @loanErrorDueDate.
  ///
  /// In es, this message translates to:
  /// **'La devolución no puede ser antes del préstamo.'**
  String get loanErrorDueDate;

  /// No description provided for @loanErrorOverPending.
  ///
  /// In es, this message translates to:
  /// **'El abono no puede ser mayor a lo que falta.'**
  String get loanErrorOverPending;

  /// No description provided for @loanErrorNotActive.
  ///
  /// In es, this message translates to:
  /// **'Este préstamo ya está recuperado o cancelado.'**
  String get loanErrorNotActive;

  /// No description provided for @loanErrorHasRepayments.
  ///
  /// In es, this message translates to:
  /// **'Tiene abonos: anúlenlos antes de cancelarlo.'**
  String get loanErrorHasRepayments;

  /// No description provided for @loanErrorNotFound.
  ///
  /// In es, this message translates to:
  /// **'No se encontró el préstamo.'**
  String get loanErrorNotFound;

  /// No description provided for @loanErrorText.
  ///
  /// In es, this message translates to:
  /// **'La descripción o las notas son demasiado largas.'**
  String get loanErrorText;

  /// No description provided for @loanErrorNoAccounts.
  ///
  /// In es, this message translates to:
  /// **'Primero añadan una cuenta.'**
  String get loanErrorNoAccounts;

  /// No description provided for @transactionToLoan.
  ///
  /// In es, this message translates to:
  /// **'Fue un préstamo'**
  String get transactionToLoan;

  /// No description provided for @transactionToRepayment.
  ///
  /// In es, this message translates to:
  /// **'Es la devolución de un préstamo'**
  String get transactionToRepayment;

  /// No description provided for @transactionLoanLink.
  ///
  /// In es, this message translates to:
  /// **'Préstamo de {name}'**
  String transactionLoanLink(String name);

  /// No description provided for @transactionKindLoanOut.
  ///
  /// In es, this message translates to:
  /// **'Préstamo'**
  String get transactionKindLoanOut;

  /// No description provided for @transactionKindLoanIn.
  ///
  /// In es, this message translates to:
  /// **'Abono de préstamo'**
  String get transactionKindLoanIn;

  /// No description provided for @loansNoneOpen.
  ///
  /// In es, this message translates to:
  /// **'No hay préstamos con dinero por recuperar.'**
  String get loansNoneOpen;

  /// No description provided for @projectionReceivables.
  ///
  /// In es, this message translates to:
  /// **'Por recuperar: {total}. {probable} tiene fecha de devolución; {unconfirmed} está vencido o sin fecha. No se suma al saldo.'**
  String projectionReceivables(
    String total,
    String probable,
    String unconfirmed,
  );

  /// No description provided for @loanErrorPickAccount.
  ///
  /// In es, this message translates to:
  /// **'Elijan una cuenta.'**
  String get loanErrorPickAccount;

  /// No description provided for @homeSpendUntil.
  ///
  /// In es, this message translates to:
  /// **'Pueden gastar hasta el {date}'**
  String homeSpendUntil(String date);

  /// No description provided for @homeSpendNext30.
  ///
  /// In es, this message translates to:
  /// **'Pueden gastar en los próximos 30 días'**
  String get homeSpendNext30;

  /// No description provided for @homeSpendPerDay.
  ///
  /// In es, this message translates to:
  /// **'Unos {amount} por día durante {days, plural, =1{1 día} other{{days} días}}'**
  String homeSpendPerDay(String amount, int days);

  /// No description provided for @homeTodayTitle.
  ///
  /// In es, this message translates to:
  /// **'Para hoy'**
  String get homeTodayTitle;

  /// No description provided for @homeTodayEmpty.
  ///
  /// In es, this message translates to:
  /// **'Todo al día: nada pendiente por hoy'**
  String get homeTodayEmpty;

  /// No description provided for @homeTodayBankHint.
  ///
  /// In es, this message translates to:
  /// **'Confirmen o descarten los movimientos'**
  String get homeTodayBankHint;

  /// No description provided for @homeTodayCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 pendiente} other{{count} pendientes}}'**
  String homeTodayCount(int count);

  /// No description provided for @quickCategoryAuto.
  ///
  /// In es, this message translates to:
  /// **'Automática'**
  String get quickCategoryAuto;

  /// No description provided for @quickErase.
  ///
  /// In es, this message translates to:
  /// **'Borrar'**
  String get quickErase;

  /// No description provided for @activityMonthIn.
  ///
  /// In es, this message translates to:
  /// **'Entró en {month}'**
  String activityMonthIn(String month);

  /// No description provided for @activityMonthOut.
  ///
  /// In es, this message translates to:
  /// **'Salió en {month}'**
  String activityMonthOut(String month);

  /// No description provided for @filterCategory.
  ///
  /// In es, this message translates to:
  /// **'Categoría'**
  String get filterCategory;

  /// No description provided for @analysisProjectionTitle.
  ///
  /// In es, this message translates to:
  /// **'Próximos 30 días'**
  String get analysisProjectionTitle;

  /// No description provided for @analysisAskTitle.
  ///
  /// In es, this message translates to:
  /// **'Pregúntenle a NEXO'**
  String get analysisAskTitle;

  /// No description provided for @analysisSoon.
  ///
  /// In es, this message translates to:
  /// **'Pronto'**
  String get analysisSoon;

  /// No description provided for @amountHidden.
  ///
  /// In es, this message translates to:
  /// **'Cifra oculta'**
  String get amountHidden;

  /// No description provided for @homeHideAmounts.
  ///
  /// In es, this message translates to:
  /// **'Ocultar cifras'**
  String get homeHideAmounts;

  /// No description provided for @homeShowAmounts.
  ///
  /// In es, this message translates to:
  /// **'Mostrar cifras'**
  String get homeShowAmounts;

  /// No description provided for @homeAvatarsLabel.
  ///
  /// In es, this message translates to:
  /// **'Ajustes y perfil'**
  String get homeAvatarsLabel;

  /// No description provided for @homePaceGood.
  ///
  /// In es, this message translates to:
  /// **'Van a buen ritmo'**
  String get homePaceGood;

  /// No description provided for @homePaceAhead.
  ///
  /// In es, this message translates to:
  /// **'Van más rápido que el mes'**
  String get homePaceAhead;

  /// No description provided for @homePaceOver.
  ///
  /// In es, this message translates to:
  /// **'Se pasaron del presupuesto'**
  String get homePaceOver;

  /// No description provided for @homeBudgetSpent.
  ///
  /// In es, this message translates to:
  /// **'Gastado {spent} de {limit}'**
  String homeBudgetSpent(String spent, String limit);

  /// No description provided for @homeCardsLine.
  ///
  /// In es, this message translates to:
  /// **'Disponible {available} · Deuda de tarjetas {debt}'**
  String homeCardsLine(String available, String debt);

  /// No description provided for @accountDigitsShort.
  ///
  /// In es, this message translates to:
  /// **'•• {digits}'**
  String accountDigitsShort(String digits);

  /// No description provided for @quickCurrencyCop.
  ///
  /// In es, this message translates to:
  /// **'Pesos colombianos'**
  String get quickCurrencyCop;

  /// No description provided for @quickChooseAccount.
  ///
  /// In es, this message translates to:
  /// **'Elegir cuenta'**
  String get quickChooseAccount;

  /// No description provided for @quickOptional.
  ///
  /// In es, this message translates to:
  /// **'Opcional'**
  String get quickOptional;

  /// No description provided for @quickAddNote.
  ///
  /// In es, this message translates to:
  /// **'+ Nota'**
  String get quickAddNote;

  /// No description provided for @quickNoteTitle.
  ///
  /// In es, this message translates to:
  /// **'Nota'**
  String get quickNoteTitle;

  /// No description provided for @quickTransferNeedsAccount.
  ///
  /// In es, this message translates to:
  /// **'Añadan otra cuenta'**
  String get quickTransferNeedsAccount;

  /// No description provided for @filterAccount.
  ///
  /// In es, this message translates to:
  /// **'Cuenta'**
  String get filterAccount;

  /// No description provided for @filterAllCategories.
  ///
  /// In es, this message translates to:
  /// **'Todas las categorías'**
  String get filterAllCategories;

  /// No description provided for @filterAllAccounts.
  ///
  /// In es, this message translates to:
  /// **'Todas las cuentas'**
  String get filterAllAccounts;

  /// No description provided for @activityChooseMonth.
  ///
  /// In es, this message translates to:
  /// **'Elegir mes'**
  String get activityChooseMonth;

  /// No description provided for @bankReviewOpen.
  ///
  /// In es, this message translates to:
  /// **'Revisar'**
  String get bankReviewOpen;

  /// No description provided for @detailDistributeHelp.
  ///
  /// In es, this message translates to:
  /// **'Reparte el ingreso entre pagos, metas y gastos'**
  String get detailDistributeHelp;

  /// No description provided for @detailTransferHelp.
  ///
  /// In es, this message translates to:
  /// **'Movieron plata entre sus propias cuentas'**
  String get detailTransferHelp;

  /// No description provided for @detailLoanHelp.
  ///
  /// In es, this message translates to:
  /// **'Se registra como dinero por recuperar'**
  String get detailLoanHelp;

  /// No description provided for @detailRepaymentHelp.
  ///
  /// In es, this message translates to:
  /// **'Les devolvieron uno o varios préstamos'**
  String get detailRepaymentHelp;

  /// No description provided for @detailAddNote.
  ///
  /// In es, this message translates to:
  /// **'Añadir'**
  String get detailAddNote;

  /// No description provided for @planTabPayments.
  ///
  /// In es, this message translates to:
  /// **'Pagos'**
  String get planTabPayments;

  /// No description provided for @planMonthLeft.
  ///
  /// In es, this message translates to:
  /// **'{month} · {days, plural, =0{último día} =1{queda 1 día} other{quedan {days} días}}'**
  String planMonthLeft(String month, int days);

  /// No description provided for @planBudgetSpent.
  ///
  /// In es, this message translates to:
  /// **'Gastado del presupuesto'**
  String get planBudgetSpent;

  /// No description provided for @planOf.
  ///
  /// In es, this message translates to:
  /// **'de {amount}'**
  String planOf(String amount);

  /// No description provided for @planBudgetCanSpend.
  ///
  /// In es, this message translates to:
  /// **'Pueden gastar {amount} más este mes'**
  String planBudgetCanSpend(String amount);

  /// No description provided for @planPaymentsMonthly.
  ///
  /// In es, this message translates to:
  /// **'Pagos fijos al mes'**
  String get planPaymentsMonthly;

  /// No description provided for @planNextPayment.
  ///
  /// In es, this message translates to:
  /// **'Próximo: {name} · {when}'**
  String planNextPayment(String name, String when);

  /// No description provided for @planGoalsSaved.
  ///
  /// In es, this message translates to:
  /// **'Ahorrado en metas'**
  String get planGoalsSaved;

  /// No description provided for @analysisLeft.
  ///
  /// In es, this message translates to:
  /// **'Quedó'**
  String get analysisLeft;

  /// No description provided for @analysisComparison.
  ///
  /// In es, this message translates to:
  /// **'Gastaron {amount} que en {month}.'**
  String analysisComparison(String amount, String month);

  /// No description provided for @analysisLess.
  ///
  /// In es, this message translates to:
  /// **'{percent} % menos'**
  String analysisLess(int percent);

  /// No description provided for @analysisMore.
  ///
  /// In es, this message translates to:
  /// **'{percent} % más'**
  String analysisMore(int percent);

  /// No description provided for @analysisSame.
  ///
  /// In es, this message translates to:
  /// **'Gastaron lo mismo que en {month}.'**
  String analysisSame(String month);

  /// No description provided for @analysisWhereTitle.
  ///
  /// In es, this message translates to:
  /// **'En qué se fue'**
  String get analysisWhereTitle;

  /// No description provided for @analysisNoSpending.
  ///
  /// In es, this message translates to:
  /// **'Este mes no tiene gastos registrados.'**
  String get analysisNoSpending;

  /// No description provided for @analysisCategoryShare.
  ///
  /// In es, this message translates to:
  /// **'{amount} · {percent} %'**
  String analysisCategoryShare(String amount, int percent);

  /// No description provided for @analysisLowestOn.
  ///
  /// In es, this message translates to:
  /// **'El {date} quedarían en {amount}'**
  String analysisLowestOn(String date, String amount);

  /// No description provided for @analysisSimulatorTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Nos alcanza?'**
  String get analysisSimulatorTitle;

  /// No description provided for @analysisSimulatorEntry.
  ///
  /// In es, this message translates to:
  /// **'Simular una compra'**
  String get analysisSimulatorEntry;

  /// No description provided for @analysisAskSoon.
  ///
  /// In es, this message translates to:
  /// **'Llega más adelante'**
  String get analysisAskSoon;

  /// No description provided for @settingsMoney.
  ///
  /// In es, this message translates to:
  /// **'Dinero'**
  String get settingsMoney;

  /// No description provided for @settingsApp.
  ///
  /// In es, this message translates to:
  /// **'App'**
  String get settingsApp;

  /// No description provided for @profileCardHelp.
  ///
  /// In es, this message translates to:
  /// **'Nombre, foto y correo'**
  String get profileCardHelp;

  /// No description provided for @settingsPinActive.
  ///
  /// In es, this message translates to:
  /// **'Activo'**
  String get settingsPinActive;

  /// No description provided for @bankEmailRow.
  ///
  /// In es, this message translates to:
  /// **'Correo del banco'**
  String get bankEmailRow;

  /// No description provided for @accountMoreDetails.
  ///
  /// In es, this message translates to:
  /// **'Más detalles (cupo)'**
  String get accountMoreDetails;

  /// No description provided for @formMoreDetails.
  ///
  /// In es, this message translates to:
  /// **'Más detalles'**
  String get formMoreDetails;

  /// No description provided for @loanMoreDetails.
  ///
  /// In es, this message translates to:
  /// **'Más detalles (descripción y notas)'**
  String get loanMoreDetails;

  /// No description provided for @formTemplates.
  ///
  /// In es, this message translates to:
  /// **'Plantillas'**
  String get formTemplates;

  /// Etiqueta de la cuenta de la que sale el dinero de un gasto
  ///
  /// In es, this message translates to:
  /// **'Cuenta de origen'**
  String get transactionSourceAccountLabel;

  /// Etiqueta de la cuenta a la que llega un ingreso
  ///
  /// In es, this message translates to:
  /// **'Entró a'**
  String get transactionIncomeAccountLabel;

  /// Botón para editar un movimiento
  ///
  /// In es, this message translates to:
  /// **'Editar movimiento'**
  String get transactionEdit;

  /// Título de la hoja de edición
  ///
  /// In es, this message translates to:
  /// **'Editar movimiento'**
  String get transactionEditTitle;

  /// Botón para guardar la edición
  ///
  /// In es, this message translates to:
  /// **'Guardar cambios'**
  String get transactionEditSave;

  /// Aviso al editar
  ///
  /// In es, this message translates to:
  /// **'Movimiento actualizado'**
  String get transactionEdited;

  /// Aviso al editar un movimiento importado
  ///
  /// In es, this message translates to:
  /// **'Llegó del banco: el valor y la fecha no cambian, solo la cuenta.'**
  String get transactionBankLocked;

  /// Error
  ///
  /// In es, this message translates to:
  /// **'Solo se pueden editar ingresos y gastos vigentes.'**
  String get financeErrorNotEditable;

  /// Error
  ///
  /// In es, this message translates to:
  /// **'Este movimiento llegó del banco: solo se puede cambiar su cuenta.'**
  String get financeErrorImportedLocked;

  /// Error
  ///
  /// In es, this message translates to:
  /// **'Este movimiento está ligado a un pago fijo, un ingreso esperado o un reparto: su valor no se puede cambiar.'**
  String get financeErrorLinkedMovement;

  /// Saldo de las cuentas de presupuesto mensual
  ///
  /// In es, this message translates to:
  /// **'En el presupuesto mensual'**
  String get availableBalanceBudget;

  /// Nota del disponible
  ///
  /// In es, this message translates to:
  /// **'Solo cuentan las cuentas de Presupuesto mensual. Lo ahorrado en metas se cubre primero con las demás cuentas.'**
  String get availableScopeNote;

  /// Título del gasto por cuenta
  ///
  /// In es, this message translates to:
  /// **'De dónde salió'**
  String get analysisByAccountTitle;

  /// Categoría de la cuenta y su parte del gasto
  ///
  /// In es, this message translates to:
  /// **'{category} · {percent} %'**
  String analysisAccountShare(String category, int percent);

  /// Fecha a la que corresponde el saldo confirmado
  ///
  /// In es, this message translates to:
  /// **'Saldo al'**
  String get balanceAsOfLabel;

  /// Aviso al registrar con fecha anterior al saldo confirmado
  ///
  /// In es, this message translates to:
  /// **'Esta fecha es anterior al saldo confirmado de {account} ({date}): NEXO la da por incluida y no cambiará ese saldo. Si era el saldo inicial, cambien su fecha en «Actualizar saldo».'**
  String transactionBeforeConfirmed(String account, String date);

  /// Aviso en el detalle de un movimiento incluido en el saldo confirmado
  ///
  /// In es, this message translates to:
  /// **'Es anterior al saldo confirmado de {account} ({date}), así que ya está incluido en ese saldo y no lo cambia. Si era el saldo inicial, cambien su fecha en «Actualizar saldo».'**
  String transactionInConfirmedBalance(String account, String date);

  /// No description provided for @loanErrorNotSourceAccount.
  ///
  /// In es, this message translates to:
  /// **'El abono tiene que volver a la cuenta de la que salió el préstamo.'**
  String get loanErrorNotSourceAccount;

  /// No description provided for @loanErrorAmountMismatch.
  ///
  /// In es, this message translates to:
  /// **'Lo repartido tiene que sumar el valor del ingreso.'**
  String get loanErrorAmountMismatch;

  /// No description provided for @loanIncomeTitle.
  ///
  /// In es, this message translates to:
  /// **'Devolución de préstamos'**
  String get loanIncomeTitle;

  /// No description provided for @loanIncomeSave.
  ///
  /// In es, this message translates to:
  /// **'Guardar devolución'**
  String get loanIncomeSave;

  /// No description provided for @loanIncomeSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Repartan «{description}» ({amount}, {date}) entre los préstamos que les pagaron. Deja de contar como ingreso y cada parte vuelve a la cuenta de la que salió su préstamo.'**
  String loanIncomeSubtitle(String description, String amount, String date);

  /// No description provided for @loanIncomeLoanInfo.
  ///
  /// In es, this message translates to:
  /// **'Falta {pending} · vuelve a {account}'**
  String loanIncomeLoanInfo(String pending, String account);

  /// No description provided for @loanIncomeShareMessage.
  ///
  /// In es, this message translates to:
  /// **'Cuánto de este ingreso es para este préstamo. Falta {pending}; con 0 se quita.'**
  String loanIncomeShareMessage(String pending);

  /// No description provided for @loanIncomeLeft.
  ///
  /// In es, this message translates to:
  /// **'Falta repartir {amount}.'**
  String loanIncomeLeft(String amount);

  /// No description provided for @loanIncomeOver.
  ///
  /// In es, this message translates to:
  /// **'Se pasaron por {amount}: quiten de algún préstamo.'**
  String loanIncomeOver(String amount);

  /// No description provided for @loanIncomeComplete.
  ///
  /// In es, this message translates to:
  /// **'Ya está repartido todo el ingreso.'**
  String get loanIncomeComplete;

  /// No description provided for @loanIncomeDone.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Abono registrado} other{{count} abonos registrados}}'**
  String loanIncomeDone(int count);

  /// No description provided for @financeErrorLoanMovement.
  ///
  /// In es, this message translates to:
  /// **'Es un movimiento de un préstamo: se corrige desde el préstamo (anulando el abono o cancelando el préstamo).'**
  String get financeErrorLoanMovement;

  /// No description provided for @financeErrorHasDistribution.
  ///
  /// In es, this message translates to:
  /// **'Este ingreso tiene un reparto aprobado: no se puede eliminar.'**
  String get financeErrorHasDistribution;

  /// No description provided for @financeErrorHasLaterPayment.
  ///
  /// In es, this message translates to:
  /// **'Este movimiento pagó un pago fijo que ya tiene pagos posteriores: no se puede eliminar.'**
  String get financeErrorHasLaterPayment;

  /// No description provided for @financeErrorNotSplittable.
  ///
  /// In es, this message translates to:
  /// **'Solo se dividen ingresos o gastos vigentes que no pagaron un pago fijo ni tienen un reparto.'**
  String get financeErrorNotSplittable;

  /// No description provided for @financeErrorSplitMismatch.
  ///
  /// In es, this message translates to:
  /// **'Las partes tienen que sumar exactamente el valor del movimiento.'**
  String get financeErrorSplitMismatch;

  /// No description provided for @financeErrorInvalidParts.
  ///
  /// In es, this message translates to:
  /// **'Revisen las cuentas: hasta 10 y sin repetir (al dividir, al menos 2).'**
  String get financeErrorInvalidParts;

  /// No description provided for @financeErrorSplitLocked.
  ///
  /// In es, this message translates to:
  /// **'Es una parte de un movimiento dividido: cambien la división.'**
  String get financeErrorSplitLocked;

  /// No description provided for @transactionDelete.
  ///
  /// In es, this message translates to:
  /// **'Eliminar movimiento'**
  String get transactionDelete;

  /// No description provided for @transactionDeleteConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar este movimiento?'**
  String get transactionDeleteConfirmTitle;

  /// No description provided for @transactionDeleteConfirmMessage.
  ///
  /// In es, this message translates to:
  /// **'«{description}» por {amount} deja de contar en los saldos, el presupuesto y las estadísticas, y sale de Actividad.'**
  String transactionDeleteConfirmMessage(String description, String amount);

  /// No description provided for @transactionDeleteTransfer.
  ///
  /// In es, this message translates to:
  /// **'Se eliminan todas las partes de la transferencia.'**
  String get transactionDeleteTransfer;

  /// No description provided for @transactionDeleteSplit.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Se elimina su parte.} other{Se eliminan sus {count} partes.}}'**
  String transactionDeleteSplit(int count);

  /// No description provided for @transactionDeleteBank.
  ///
  /// In es, this message translates to:
  /// **'Vino del banco: no vuelve a aparecer al sincronizar.'**
  String get transactionDeleteBank;

  /// No description provided for @transactionDeleteAction.
  ///
  /// In es, this message translates to:
  /// **'Eliminar'**
  String get transactionDeleteAction;

  /// No description provided for @transactionDeleteDone.
  ///
  /// In es, this message translates to:
  /// **'Movimiento eliminado'**
  String get transactionDeleteDone;

  /// No description provided for @transactionLoanDeleteHelp.
  ///
  /// In es, this message translates to:
  /// **'Es de un préstamo: para corregirlo, ábranlo desde el préstamo.'**
  String get transactionLoanDeleteHelp;

  /// No description provided for @transactionDateTimeLabel.
  ///
  /// In es, this message translates to:
  /// **'Fecha y hora'**
  String get transactionDateTimeLabel;

  /// No description provided for @transactionDateTimeValue.
  ///
  /// In es, this message translates to:
  /// **'{day}, {time}'**
  String transactionDateTimeValue(String day, String time);

  /// No description provided for @transactionArrivedLabel.
  ///
  /// In es, this message translates to:
  /// **'Llegó a NEXO'**
  String get transactionArrivedLabel;

  /// No description provided for @splitAction.
  ///
  /// In es, this message translates to:
  /// **'Dividir entre cuentas'**
  String get splitAction;

  /// No description provided for @splitChange.
  ///
  /// In es, this message translates to:
  /// **'Cambiar división'**
  String get splitChange;

  /// No description provided for @splitHelp.
  ///
  /// In es, this message translates to:
  /// **'Que varias cuentas pongan parte de este valor.'**
  String get splitHelp;

  /// No description provided for @splitMessage.
  ///
  /// In es, this message translates to:
  /// **'Toquen cada cuenta que pone plata: toma lo que falta y luego pueden cambiar el valor (0 la quita). Total: {total}.'**
  String splitMessage(String total);

  /// No description provided for @splitShareTitle.
  ///
  /// In es, this message translates to:
  /// **'Lo que pone {account}'**
  String splitShareTitle(String account);

  /// No description provided for @splitShareLabel.
  ///
  /// In es, this message translates to:
  /// **'Valor'**
  String get splitShareLabel;

  /// No description provided for @splitLeft.
  ///
  /// In es, this message translates to:
  /// **'Falta repartir {amount}.'**
  String splitLeft(String amount);

  /// No description provided for @splitOver.
  ///
  /// In es, this message translates to:
  /// **'Se pasaron por {amount}: quiten de alguna cuenta.'**
  String splitOver(String amount);

  /// No description provided for @splitComplete.
  ///
  /// In es, this message translates to:
  /// **'Ya está repartido todo el valor.'**
  String get splitComplete;

  /// No description provided for @splitMinimum.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Elijan al menos una cuenta.} other{Elijan al menos {count} cuentas.}}'**
  String splitMinimum(int count);

  /// No description provided for @splitDone.
  ///
  /// In es, this message translates to:
  /// **'Listo'**
  String get splitDone;

  /// No description provided for @splitSaved.
  ///
  /// In es, this message translates to:
  /// **'División guardada'**
  String get splitSaved;

  /// No description provided for @splitPartsTitle.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{De una cuenta} other{Dividido entre {count} cuentas}}'**
  String splitPartsTitle(int count);

  /// No description provided for @splitAccounts.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 cuenta} other{{count} cuentas}}'**
  String splitAccounts(int count);

  /// No description provided for @quickSplit.
  ///
  /// In es, this message translates to:
  /// **'Dividir'**
  String get quickSplit;

  /// No description provided for @quickSplitMismatch.
  ///
  /// In es, this message translates to:
  /// **'Las partes no suman el valor: vuelvan a dividir.'**
  String get quickSplitMismatch;

  /// No description provided for @transferFromManyLabel.
  ///
  /// In es, this message translates to:
  /// **'Desde {account}'**
  String transferFromManyLabel(String account);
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
