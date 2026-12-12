// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Kidii';

  @override
  String get welcomeTitle => 'La journée de votre enfant, partagée avec vous';

  @override
  String get welcomeSubtitle =>
      'Présence, départ, repas et emploi du temps de votre crèche, en temps réel.';

  @override
  String get createAccount => 'Créer un compte';

  @override
  String get logIn => 'Se connecter';

  @override
  String get exploreDemo => 'Découvrir l’application (démo)';

  @override
  String get freeForParents =>
      'Gratuit pour les parents. Votre crèche vous donne l’accès.';

  @override
  String get loginTitle => 'Bon retour';

  @override
  String get loginHint =>
      'Utilisez l’adresse e-mail et le mot de passe fournis par votre crèche.';

  @override
  String get signupTitle => 'Créez votre compte';

  @override
  String get signupHint =>
      'Utilisez l’adresse e-mail que votre crèche a enregistrée pour vous, puis choisissez un mot de passe.';

  @override
  String get email => 'E-mail';

  @override
  String get password => 'Mot de passe';

  @override
  String get confirmPassword => 'Confirmer le mot de passe';

  @override
  String get forgotPassword => 'Mot de passe oublié ?';

  @override
  String get sendCode => 'Envoyer le code';

  @override
  String get createAccountButton => 'Créer mon compte';

  @override
  String get consent =>
      'J’accepte les conditions d’utilisation et la politique de confidentialité, y compris le traitement des données de mon enfant.';

  @override
  String get codeTitle => 'Vérifiez vos e-mails';

  @override
  String codeSent(String email) {
    return 'Nous avons envoyé un code à 6 chiffres à $email';
  }

  @override
  String get verify => 'Vérifier';

  @override
  String resendIn(int seconds) {
    return 'Renvoyer dans $seconds s';
  }

  @override
  String get resendCode => 'Renvoyer le code';

  @override
  String get changeEmail => 'Changer d’e-mail';

  @override
  String get spamHint =>
      'Pas dans votre boîte de réception ? Vérifiez vos spams.';

  @override
  String get callKindergarten => 'Appeler la crèche';

  @override
  String get kindergartenPhoneUnavailable =>
      'Le numéro de la crèche n’est pas encore disponible.';

  @override
  String get kindergartenName => 'Les Petits Anges';

  @override
  String get homeDate => 'Mercredi 4 novembre';

  @override
  String get chooseChildTitle => 'Qui souhaitez-vous voir ?';

  @override
  String get childStatusPresent => 'Présent';

  @override
  String get childStatusNotMarked => 'Non indiqué';

  @override
  String get childStatusAbsent => 'Absent';

  @override
  String get tabHome => 'Accueil';

  @override
  String get tabAlerts => 'Alertes';

  @override
  String get tabSettings => 'Paramètres';

  @override
  String get alertsToday => 'Aujourd’hui';

  @override
  String get alertsYesterday => 'Hier';

  @override
  String get alertsEarlier => 'Plus tôt';

  @override
  String get alertsMarkAllRead => 'Tout marquer comme lu';

  @override
  String get alertsEmpty => 'Aucune alerte pour le moment.';

  @override
  String alertArrival(String child, String time) {
    return '$child est arrivé à $time';
  }

  @override
  String alertPickupFatima(String child, String time) {
    return '$child a été récupéré par Fatima à $time';
  }

  @override
  String alertPickupKarim(String child, String time) {
    return '$child a été récupéré par Karim à $time';
  }

  @override
  String alertMarkedAbsent(String child) {
    return '$child a été marqué absent aujourd’hui';
  }

  @override
  String get alertMonday => 'Lun';

  @override
  String get attendance => 'Présence';

  @override
  String get attendancePresent => 'Présent';

  @override
  String get attendanceUnavailable => 'Présence indisponible';

  @override
  String get arrivalTime => 'à 08:15';

  @override
  String get attendanceSummary => '14 jours de présence ce mois';

  @override
  String get meals => 'Repas';

  @override
  String get mealDetails => 'Aujourd’hui : couscous aux légumes';

  @override
  String get timetable => 'Emploi du temps';

  @override
  String get nextActivity => 'Prochain : dessin à 10:00';

  @override
  String get foodRestrictions => 'Restrictions alimentaires';

  @override
  String get restrictionDetails => 'Cacahuètes, lait';

  @override
  String get lastUpdated => 'Pas encore synchronisé';

  @override
  String dataUpdatedAt(String time) {
    return 'Mis à jour à $time';
  }

  @override
  String get dataUpdatedJustNow => 'Mis à jour à l’instant';

  @override
  String dataUpdatedMinutesAgo(int minutes) {
    return 'Mis à jour il y a $minutes min';
  }

  @override
  String get retry => 'Réessayer';

  @override
  String get errorGeneric => 'Une erreur est survenue. Réessayez.';

  @override
  String get errorOffline => 'Pas de connexion. Réessayez.';

  @override
  String get errorWrongCredentials => 'E-mail ou mot de passe incorrect.';

  @override
  String get errorPasswordMismatch => 'Les mots de passe ne correspondent pas.';

  @override
  String get errorPasswordShort => 'Au moins 8 caractères.';

  @override
  String get errorEmail => 'Adresse e-mail invalide.';

  @override
  String get errorEmailNotRegistered =>
      'Cette adresse e-mail n’est pas enregistrée par la crèche.';

  @override
  String get errorAccountInactive =>
      'Ce compte ou cette crèche est inactif. Contactez votre crèche.';

  @override
  String get errorRateLimited =>
      'Trop de tentatives. Veuillez réessayer dans un instant.';

  @override
  String get errorInvalidCode =>
      'Ce code est invalide ou a expiré. Demandez-en un nouveau.';

  @override
  String homeArrivalTime(String time) {
    return 'Arrivé à $time';
  }

  @override
  String homeDepartureTime(String time) {
    return 'Départ à $time';
  }

  @override
  String homeDepartureBy(String time, String name) {
    return 'Départ à $time · récupéré par $name';
  }

  @override
  String homeMeal(String meal) {
    return 'Repas : $meal';
  }

  @override
  String get previousWeek => 'Semaine précédente';

  @override
  String get nextWeek => 'Semaine suivante';

  @override
  String get today => 'Aujourd’hui';

  @override
  String get mealBreakfast => 'Petit-déjeuner';

  @override
  String get mealLunch => 'Déjeuner';

  @override
  String get mealDinner => 'Dîner';

  @override
  String get mealAte => 'A mangé';

  @override
  String get mealDidNotEat => 'N’a pas mangé';

  @override
  String get mealNotRecorded => 'Non enregistré';

  @override
  String get noMealsEnabled => 'Aucun repas n’est activé.';

  @override
  String get noActivities => 'Aucune activité prévue.';

  @override
  String get now => 'Maintenant';

  @override
  String get language => 'Langue';

  @override
  String get languageArabic => 'Arabe';

  @override
  String get languageFrench => 'Français';

  @override
  String get settingsPhoneNumber => 'Numéro de téléphone';

  @override
  String get settingsEmail => 'E-mail';

  @override
  String get settingsChildren => 'Mes enfants';

  @override
  String get settingsPhoneChangeHint =>
      'Pour changer votre numéro, contactez la crèche.';

  @override
  String get notifications => 'Notifications';

  @override
  String get notificationsEnabled => 'Activées';

  @override
  String get notificationsDisabled => 'Désactivées';

  @override
  String appVersion(String version) {
    return 'Kidii · version $version';
  }

  @override
  String get logOut => 'Se déconnecter';

  @override
  String get notificationsOff =>
      'Les notifications sont désactivées. Vous ne serez pas alerté quand votre enfant arrive.';

  @override
  String get turnOn => 'Activer';

  @override
  String get soon => 'Écran à construire d’après la spécification.';

  @override
  String get benefit1 => 'Arrivée et départ en direct';

  @override
  String get benefit2 => 'Repas et emploi du temps de la semaine';

  @override
  String get benefit3 => 'Alertes sur votre téléphone';
}
