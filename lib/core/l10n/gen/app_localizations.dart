import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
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
    Locale('ar'),
    Locale('fr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In fr, this message translates to:
  /// **'Kidii'**
  String get appTitle;

  /// No description provided for @welcomeTitle.
  ///
  /// In fr, this message translates to:
  /// **'La journée de votre enfant, partagée avec vous'**
  String get welcomeTitle;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Présence, départ, repas et emploi du temps de votre crèche, en temps réel.'**
  String get welcomeSubtitle;

  /// No description provided for @createAccount.
  ///
  /// In fr, this message translates to:
  /// **'Créer un compte'**
  String get createAccount;

  /// No description provided for @logIn.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter'**
  String get logIn;

  /// No description provided for @exploreDemo.
  ///
  /// In fr, this message translates to:
  /// **'Découvrir l’application (démo)'**
  String get exploreDemo;

  /// No description provided for @freeForParents.
  ///
  /// In fr, this message translates to:
  /// **'Gratuit pour les parents. Votre crèche vous donne l’accès.'**
  String get freeForParents;

  /// No description provided for @loginTitle.
  ///
  /// In fr, this message translates to:
  /// **'Bon retour'**
  String get loginTitle;

  /// No description provided for @loginHint.
  ///
  /// In fr, this message translates to:
  /// **'Utilisez l’adresse e-mail et le mot de passe fournis par votre crèche.'**
  String get loginHint;

  /// No description provided for @signupTitle.
  ///
  /// In fr, this message translates to:
  /// **'Créez votre compte'**
  String get signupTitle;

  /// No description provided for @signupHint.
  ///
  /// In fr, this message translates to:
  /// **'Utilisez l’adresse e-mail que votre crèche a enregistrée pour vous, puis choisissez un mot de passe.'**
  String get signupHint;

  /// No description provided for @email.
  ///
  /// In fr, this message translates to:
  /// **'E-mail'**
  String get email;

  /// No description provided for @password.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe'**
  String get password;

  /// No description provided for @confirmPassword.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer le mot de passe'**
  String get confirmPassword;

  /// No description provided for @forgotPassword.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe oublié ?'**
  String get forgotPassword;

  /// No description provided for @sendCode.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer le code'**
  String get sendCode;

  /// No description provided for @createAccountButton.
  ///
  /// In fr, this message translates to:
  /// **'Créer mon compte'**
  String get createAccountButton;

  /// No description provided for @consent.
  ///
  /// In fr, this message translates to:
  /// **'J’accepte les conditions d’utilisation et la politique de confidentialité, y compris le traitement des données de mon enfant.'**
  String get consent;

  /// No description provided for @codeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vérifiez vos e-mails'**
  String get codeTitle;

  /// No description provided for @codeSent.
  ///
  /// In fr, this message translates to:
  /// **'Nous avons envoyé un code à 6 chiffres à {email}'**
  String codeSent(String email);

  /// No description provided for @verify.
  ///
  /// In fr, this message translates to:
  /// **'Vérifier'**
  String get verify;

  /// No description provided for @resendIn.
  ///
  /// In fr, this message translates to:
  /// **'Renvoyer dans {seconds} s'**
  String resendIn(int seconds);

  /// No description provided for @resendCode.
  ///
  /// In fr, this message translates to:
  /// **'Renvoyer le code'**
  String get resendCode;

  /// No description provided for @changeEmail.
  ///
  /// In fr, this message translates to:
  /// **'Changer d’e-mail'**
  String get changeEmail;

  /// No description provided for @spamHint.
  ///
  /// In fr, this message translates to:
  /// **'Pas dans votre boîte de réception ? Vérifiez vos spams.'**
  String get spamHint;

  /// No description provided for @callKindergarten.
  ///
  /// In fr, this message translates to:
  /// **'Appeler la crèche'**
  String get callKindergarten;

  /// No description provided for @kindergartenPhoneUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Le numéro de la crèche n’est pas encore disponible.'**
  String get kindergartenPhoneUnavailable;

  /// No description provided for @kindergartenName.
  ///
  /// In fr, this message translates to:
  /// **'Les Petits Anges'**
  String get kindergartenName;

  /// No description provided for @homeDate.
  ///
  /// In fr, this message translates to:
  /// **'Mercredi 4 novembre'**
  String get homeDate;

  /// No description provided for @chooseChildTitle.
  ///
  /// In fr, this message translates to:
  /// **'Qui souhaitez-vous voir ?'**
  String get chooseChildTitle;

  /// No description provided for @childStatusPresent.
  ///
  /// In fr, this message translates to:
  /// **'Présent'**
  String get childStatusPresent;

  /// No description provided for @childStatusNotMarked.
  ///
  /// In fr, this message translates to:
  /// **'Non indiqué'**
  String get childStatusNotMarked;

  /// No description provided for @childStatusAbsent.
  ///
  /// In fr, this message translates to:
  /// **'Absent'**
  String get childStatusAbsent;

  /// No description provided for @tabHome.
  ///
  /// In fr, this message translates to:
  /// **'Accueil'**
  String get tabHome;

  /// No description provided for @tabAlerts.
  ///
  /// In fr, this message translates to:
  /// **'Alertes'**
  String get tabAlerts;

  /// No description provided for @tabSettings.
  ///
  /// In fr, this message translates to:
  /// **'Paramètres'**
  String get tabSettings;

  /// No description provided for @alertsToday.
  ///
  /// In fr, this message translates to:
  /// **'Aujourd’hui'**
  String get alertsToday;

  /// No description provided for @alertsYesterday.
  ///
  /// In fr, this message translates to:
  /// **'Hier'**
  String get alertsYesterday;

  /// No description provided for @alertsEarlier.
  ///
  /// In fr, this message translates to:
  /// **'Plus tôt'**
  String get alertsEarlier;

  /// No description provided for @alertsMarkAllRead.
  ///
  /// In fr, this message translates to:
  /// **'Tout marquer comme lu'**
  String get alertsMarkAllRead;

  /// No description provided for @alertsEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucune alerte pour le moment.'**
  String get alertsEmpty;

  /// No description provided for @alertArrival.
  ///
  /// In fr, this message translates to:
  /// **'{child} est arrivé à {time}'**
  String alertArrival(String child, String time);

  /// No description provided for @alertPickupFatima.
  ///
  /// In fr, this message translates to:
  /// **'{child} a été récupéré par Fatima à {time}'**
  String alertPickupFatima(String child, String time);

  /// No description provided for @alertPickupKarim.
  ///
  /// In fr, this message translates to:
  /// **'{child} a été récupéré par Karim à {time}'**
  String alertPickupKarim(String child, String time);

  /// No description provided for @alertMarkedAbsent.
  ///
  /// In fr, this message translates to:
  /// **'{child} a été marqué absent aujourd’hui'**
  String alertMarkedAbsent(String child);

  /// No description provided for @alertMonday.
  ///
  /// In fr, this message translates to:
  /// **'Lun'**
  String get alertMonday;

  /// No description provided for @attendance.
  ///
  /// In fr, this message translates to:
  /// **'Présence'**
  String get attendance;

  /// No description provided for @attendancePresent.
  ///
  /// In fr, this message translates to:
  /// **'Présent'**
  String get attendancePresent;

  /// No description provided for @attendanceUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Présence indisponible'**
  String get attendanceUnavailable;

  /// No description provided for @arrivalTime.
  ///
  /// In fr, this message translates to:
  /// **'à 08:15'**
  String get arrivalTime;

  /// No description provided for @attendanceSummary.
  ///
  /// In fr, this message translates to:
  /// **'14 jours de présence ce mois'**
  String get attendanceSummary;

  /// No description provided for @meals.
  ///
  /// In fr, this message translates to:
  /// **'Repas'**
  String get meals;

  /// No description provided for @mealDetails.
  ///
  /// In fr, this message translates to:
  /// **'Aujourd’hui : couscous aux légumes'**
  String get mealDetails;

  /// No description provided for @timetable.
  ///
  /// In fr, this message translates to:
  /// **'Emploi du temps'**
  String get timetable;

  /// No description provided for @nextActivity.
  ///
  /// In fr, this message translates to:
  /// **'Prochain : dessin à 10:00'**
  String get nextActivity;

  /// No description provided for @foodRestrictions.
  ///
  /// In fr, this message translates to:
  /// **'Restrictions alimentaires'**
  String get foodRestrictions;

  /// No description provided for @restrictionDetails.
  ///
  /// In fr, this message translates to:
  /// **'Cacahuètes, lait'**
  String get restrictionDetails;

  /// No description provided for @lastUpdated.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore synchronisé'**
  String get lastUpdated;

  /// No description provided for @dataUpdatedAt.
  ///
  /// In fr, this message translates to:
  /// **'Mis à jour à {time}'**
  String dataUpdatedAt(String time);

  /// No description provided for @dataUpdatedJustNow.
  ///
  /// In fr, this message translates to:
  /// **'Mis à jour à l’instant'**
  String get dataUpdatedJustNow;

  /// No description provided for @dataUpdatedMinutesAgo.
  ///
  /// In fr, this message translates to:
  /// **'Mis à jour il y a {minutes} min'**
  String dataUpdatedMinutesAgo(int minutes);

  /// No description provided for @retry.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get retry;

  /// No description provided for @errorGeneric.
  ///
  /// In fr, this message translates to:
  /// **'Une erreur est survenue. Réessayez.'**
  String get errorGeneric;

  /// No description provided for @errorOffline.
  ///
  /// In fr, this message translates to:
  /// **'Pas de connexion. Réessayez.'**
  String get errorOffline;

  /// No description provided for @errorWrongCredentials.
  ///
  /// In fr, this message translates to:
  /// **'E-mail ou mot de passe incorrect.'**
  String get errorWrongCredentials;

  /// No description provided for @errorPasswordMismatch.
  ///
  /// In fr, this message translates to:
  /// **'Les mots de passe ne correspondent pas.'**
  String get errorPasswordMismatch;

  /// No description provided for @errorPasswordShort.
  ///
  /// In fr, this message translates to:
  /// **'Au moins 8 caractères.'**
  String get errorPasswordShort;

  /// No description provided for @errorEmail.
  ///
  /// In fr, this message translates to:
  /// **'Adresse e-mail invalide.'**
  String get errorEmail;

  /// No description provided for @errorEmailNotRegistered.
  ///
  /// In fr, this message translates to:
  /// **'Cette adresse e-mail n’est pas enregistrée par la crèche.'**
  String get errorEmailNotRegistered;

  /// No description provided for @errorAccountInactive.
  ///
  /// In fr, this message translates to:
  /// **'Ce compte ou cette crèche est inactif. Contactez votre crèche.'**
  String get errorAccountInactive;

  /// No description provided for @errorRateLimited.
  ///
  /// In fr, this message translates to:
  /// **'Trop de tentatives. Veuillez réessayer dans un instant.'**
  String get errorRateLimited;

  /// No description provided for @errorInvalidCode.
  ///
  /// In fr, this message translates to:
  /// **'Ce code est invalide ou a expiré. Demandez-en un nouveau.'**
  String get errorInvalidCode;

  /// No description provided for @homeArrivalTime.
  ///
  /// In fr, this message translates to:
  /// **'Arrivé à {time}'**
  String homeArrivalTime(String time);

  /// No description provided for @homeDepartureTime.
  ///
  /// In fr, this message translates to:
  /// **'Départ à {time}'**
  String homeDepartureTime(String time);

  /// No description provided for @homeDepartureBy.
  ///
  /// In fr, this message translates to:
  /// **'Départ à {time} · récupéré par {name}'**
  String homeDepartureBy(String time, String name);

  /// No description provided for @homeMeal.
  ///
  /// In fr, this message translates to:
  /// **'Repas : {meal}'**
  String homeMeal(String meal);

  /// No description provided for @previousWeek.
  ///
  /// In fr, this message translates to:
  /// **'Semaine précédente'**
  String get previousWeek;

  /// No description provided for @nextWeek.
  ///
  /// In fr, this message translates to:
  /// **'Semaine suivante'**
  String get nextWeek;

  /// No description provided for @today.
  ///
  /// In fr, this message translates to:
  /// **'Aujourd’hui'**
  String get today;

  /// No description provided for @mealBreakfast.
  ///
  /// In fr, this message translates to:
  /// **'Petit-déjeuner'**
  String get mealBreakfast;

  /// No description provided for @mealLunch.
  ///
  /// In fr, this message translates to:
  /// **'Déjeuner'**
  String get mealLunch;

  /// No description provided for @mealDinner.
  ///
  /// In fr, this message translates to:
  /// **'Dîner'**
  String get mealDinner;

  /// No description provided for @mealAte.
  ///
  /// In fr, this message translates to:
  /// **'A mangé'**
  String get mealAte;

  /// No description provided for @mealDidNotEat.
  ///
  /// In fr, this message translates to:
  /// **'N’a pas mangé'**
  String get mealDidNotEat;

  /// No description provided for @mealNotRecorded.
  ///
  /// In fr, this message translates to:
  /// **'Non enregistré'**
  String get mealNotRecorded;

  /// No description provided for @noMealsEnabled.
  ///
  /// In fr, this message translates to:
  /// **'Aucun repas n’est activé.'**
  String get noMealsEnabled;

  /// No description provided for @noActivities.
  ///
  /// In fr, this message translates to:
  /// **'Aucune activité prévue.'**
  String get noActivities;

  /// No description provided for @now.
  ///
  /// In fr, this message translates to:
  /// **'Maintenant'**
  String get now;

  /// No description provided for @language.
  ///
  /// In fr, this message translates to:
  /// **'Langue'**
  String get language;

  /// No description provided for @languageArabic.
  ///
  /// In fr, this message translates to:
  /// **'Arabe'**
  String get languageArabic;

  /// No description provided for @languageFrench.
  ///
  /// In fr, this message translates to:
  /// **'Français'**
  String get languageFrench;

  /// No description provided for @settingsPhoneNumber.
  ///
  /// In fr, this message translates to:
  /// **'Numéro de téléphone'**
  String get settingsPhoneNumber;

  /// No description provided for @settingsEmail.
  ///
  /// In fr, this message translates to:
  /// **'E-mail'**
  String get settingsEmail;

  /// No description provided for @settingsChildren.
  ///
  /// In fr, this message translates to:
  /// **'Mes enfants'**
  String get settingsChildren;

  /// No description provided for @settingsPhoneChangeHint.
  ///
  /// In fr, this message translates to:
  /// **'Pour changer votre numéro, contactez la crèche.'**
  String get settingsPhoneChangeHint;

  /// No description provided for @notifications.
  ///
  /// In fr, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @notificationsEnabled.
  ///
  /// In fr, this message translates to:
  /// **'Activées'**
  String get notificationsEnabled;

  /// No description provided for @notificationsDisabled.
  ///
  /// In fr, this message translates to:
  /// **'Désactivées'**
  String get notificationsDisabled;

  /// No description provided for @appVersion.
  ///
  /// In fr, this message translates to:
  /// **'Kidii · version {version}'**
  String appVersion(String version);

  /// No description provided for @logOut.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter'**
  String get logOut;

  /// No description provided for @notificationsOff.
  ///
  /// In fr, this message translates to:
  /// **'Les notifications sont désactivées. Vous ne serez pas alerté quand votre enfant arrive.'**
  String get notificationsOff;

  /// No description provided for @turnOn.
  ///
  /// In fr, this message translates to:
  /// **'Activer'**
  String get turnOn;

  /// No description provided for @soon.
  ///
  /// In fr, this message translates to:
  /// **'Écran à construire d’après la spécification.'**
  String get soon;

  /// No description provided for @benefit1.
  ///
  /// In fr, this message translates to:
  /// **'Arrivée et départ en direct'**
  String get benefit1;

  /// No description provided for @benefit2.
  ///
  /// In fr, this message translates to:
  /// **'Repas et emploi du temps de la semaine'**
  String get benefit2;

  /// No description provided for @benefit3.
  ///
  /// In fr, this message translates to:
  /// **'Alertes sur votre téléphone'**
  String get benefit3;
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
      <String>['ar', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
