// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get adherenceTitle => 'Détail de l\'observance';

  @override
  String get adherenceExport => 'Exporter';

  @override
  String get adherenceRange7 => '7 jours';

  @override
  String get adherenceRange30 => '30 jours';

  @override
  String get adherenceRange90 => '90 jours';

  @override
  String get adherenceRangeCustom => 'Personnalisé';

  @override
  String get adherenceOverall => 'Observance globale';

  @override
  String get adherenceLast7 => '7 derniers jours';

  @override
  String get adherenceLast30 => '30 derniers jours';

  @override
  String get adherenceLast90 => '90 derniers jours';

  @override
  String adherenceCustomRange(String from, String to) {
    return '$from - $to';
  }

  @override
  String get adherenceAllMedications => 'Tous les médicaments';

  @override
  String adherenceVsPrevious(String change) {
    return '$change par rapport à la période précédente';
  }

  @override
  String adherenceGoal(int percent) {
    return 'OBJECTIF $percent %';
  }

  @override
  String get adherenceTaken => 'Prises';

  @override
  String get adherenceMissed => 'Manquées';

  @override
  String get adherenceSkipped => 'Ignorées';

  @override
  String get adherencePerMedication => 'Par médicament';

  @override
  String get adherenceNoData => 'Aucune donnée d\'observance';

  @override
  String get adherenceFilterTooltip => 'Filtrer le médicament';

  @override
  String get adherenceAllMeds => 'Tous';

  @override
  String get adherenceExportView => 'Exporter cette vue vers les rapports';

  @override
  String adherenceTakenCount(int count) {
    return '$count prises';
  }

  @override
  String adherenceMissedCount(int count) {
    return '$count manquées';
  }

  @override
  String adherenceSkippedCount(int count) {
    return '$count ignorées';
  }

  @override
  String get missedReasonTitle => 'Dose manquée';

  @override
  String get missedReasonQuestion =>
      'Pourquoi cette dose a-t-elle été manquée ?';

  @override
  String get missedReasonHelp =>
      'Cela aide à repérer des habitudes et à améliorer votre routine.';

  @override
  String get missedReasonForgot => 'Oubli';

  @override
  String get missedReasonSideEffect => 'Effet secondaire';

  @override
  String get missedReasonRanOut => 'Plus de stock';

  @override
  String get missedReasonOther => 'Autre';

  @override
  String get missedReasonOtherHint =>
      'Écrivez pourquoi cette dose a été manquée...';

  @override
  String get missedReasonNotesLabel => 'Notes supplémentaires (facultatif)';

  @override
  String get missedReasonNotesHint =>
      'Ajoutez des détails sur la raison de cette dose manquée...';

  @override
  String get missedReasonSave => 'Enregistrer le motif';

  @override
  String get missedReasonSkip => 'Passer pour l\'instant';

  @override
  String get missedReasonPick => 'Choisissez un motif ou sélectionnez Autre.';

  @override
  String get missedReasonTypeIt => 'Saisissez le motif.';

  @override
  String get missedReasonBarrier => 'Fermer le motif de la dose manquée';

  @override
  String get missedReasonClose => 'Fermer';

  @override
  String get calendarTitle => 'Calendrier';

  @override
  String get calendarMonth => 'Mois';

  @override
  String get calendarWeek => 'Semaine';

  @override
  String get calendarToday => 'Aujourd\'hui';

  @override
  String get calendarLegendTaken => 'Prise';

  @override
  String get calendarLegendPartial => 'Partielle';

  @override
  String get calendarLegendMissed => 'Manquée';

  @override
  String calendarTodayDate(String date) {
    return 'Aujourd\'hui · $date';
  }

  @override
  String calendarDoseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count doses',
      one: '1 dose',
    );
    return '$_temp0';
  }

  @override
  String get calendarViewReport => 'Voir le rapport d\'observance complet';

  @override
  String get calendarNoDoses => 'Aucune dose prévue ce jour-là';

  @override
  String get calendarNoProfileTitle => 'Aucun profil trouvé';

  @override
  String get calendarNoProfileBody =>
      'Connectez-vous ou choisissez un profil pour voir votre calendrier.';

  @override
  String calendarReasonSaved(String reason) {
    return 'Motif enregistré : $reason';
  }

  @override
  String get calendarTapAddReason =>
      'Touchez pour ajouter le motif de la dose manquée';

  @override
  String get calendarTapUpdateReason =>
      'Touchez pour modifier le motif de la dose manquée';

  @override
  String get calendarStatusTaken => 'Prise';

  @override
  String get calendarStatusMissed => 'Manquée';

  @override
  String get calendarStatusPending => 'En attente';

  @override
  String get calendarStatusUpcoming => 'À venir';

  @override
  String get calendarPreviousTooltip => 'Précédent';

  @override
  String get calendarNextTooltip => 'Suivant';

  @override
  String get addSymptomTitle => 'Ajouter un symptôme';

  @override
  String get addSymptomNameLabel => 'Nom du symptôme';

  @override
  String get addSymptomNameHint => 'p. ex. maux de tête, nausées, vertiges';

  @override
  String get symptomChipNausea => 'Nausées';

  @override
  String get symptomChipHeadache => 'Maux de tête';

  @override
  String get symptomChipDizziness => 'Vertiges';

  @override
  String get symptomChipFatigue => 'Fatigue';

  @override
  String get symptomChipStomach => 'Maux d\'estomac';

  @override
  String get addSymptomSeverityLabel => 'Niveau de gravité';

  @override
  String addSymptomLevel(int level) {
    return 'Niveau $level sur 5';
  }

  @override
  String get addSymptomSev1 => 'Très léger';

  @override
  String get addSymptomSev2 => 'Léger';

  @override
  String get addSymptomSev3 => 'Modéré';

  @override
  String get addSymptomSev4 => 'Important';

  @override
  String get addSymptomSev5 => 'Grave';

  @override
  String get addSymptomMedicationLabel => 'Médicament lié';

  @override
  String get addSymptomMedicationHelp =>
      'Choisissez le médicament auquel ce symptôme est lié';

  @override
  String get addSymptomNotesLabel => 'Notes (facultatif)';

  @override
  String get addSymptomNotesHint =>
      'Détails supplémentaires sur ce symptôme (p. ex. début, avec repas)...';

  @override
  String get addSymptomSave => 'Enregistrer le symptôme';

  @override
  String get addAllergyThisAllergen => 'cet allergène';

  @override
  String get addAllergyTitle => 'Ajouter une allergie';

  @override
  String get addAllergyCritical => 'Dossier de sécurité critique';

  @override
  String get addAllergyRequired => 'Obligatoire';

  @override
  String get addAllergySearchHint =>
      'Saisissez un allergène ou cherchez un médicament…';

  @override
  String addAllergySubBrandGeneric(String generic) {
    return 'Marque • Générique : $generic';
  }

  @override
  String get addAllergySubIngredient => 'Principe actif';

  @override
  String get addAllergySubMedication => 'Médicament';

  @override
  String get addAllergyReactionLabel => 'Détails de la réaction';

  @override
  String get addAllergyOptional => 'Facultatif';

  @override
  String get addAllergyReactionHint =>
      'Décrivez les symptômes, les épisodes passés ou le début...';

  @override
  String get addAllergySeverityLabel => 'Niveau de gravité';

  @override
  String get addAllergyTypeLabel => 'Type d\'allergène';

  @override
  String get allergyCategoryMedication => 'Médicament';

  @override
  String get allergyCategoryFood => 'Aliment';

  @override
  String get allergyCategoryEnvironmental => 'Environnement';

  @override
  String get allergyCategoryOther => 'Autre';

  @override
  String get addAllergyGuardTitle => 'Contrôle des allergies';

  @override
  String addAllergyGuardBody(String allergen) {
    return 'Un médicament est comparé à $allergen par son nom, lorsque vous l\'ajoutez et lorsque vous l\'ouvrez.';
  }

  @override
  String get addAllergySave => 'Enregistrer l\'allergie';

  @override
  String get addAllergyCancel => 'Annuler';

  @override
  String addAllergySaved(String name) {
    return '$name ajoutée à votre liste d\'allergies';
  }

  @override
  String get sideEffectsTitle => 'Effets secondaires';

  @override
  String sideEffectsThisMonth(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entrées ce mois-ci',
      one: '1 entrée ce mois-ci',
    );
    return '$_temp0';
  }

  @override
  String get sideEffectsSeverityTitle => 'Gravité';

  @override
  String get sideEffectSeverityMild => 'Léger';

  @override
  String get sideEffectSeverityModerate => 'Modéré';

  @override
  String get sideEffectSeveritySevere => 'Grave';

  @override
  String sideEffectSeverityLabel(String name, int level) {
    return '$name ($level/5)';
  }

  @override
  String sideEffectsToday(String time) {
    return 'Aujourd\'hui, $time';
  }

  @override
  String sideEffectsYesterday(String time) {
    return 'Hier, $time';
  }

  @override
  String get sideEffectsEmpty => 'Aucun effet secondaire enregistré';

  @override
  String get sideEffectsAddTooltip => 'Ajouter un effet secondaire';

  @override
  String get sideEffectsTapHint => 'Touchez une entrée pour voir ses détails';

  @override
  String get sideEffectsExportTitle => 'Exporter le résumé pour le médecin';

  @override
  String get sideEffectsExportBody =>
      'Créez un rapport PDF de vos effets secondaires à partager avec votre médecin.';

  @override
  String get sideEffectsExportButton => 'Exporter';

  @override
  String get sideEffectsDetailMedicine => 'Médicament';

  @override
  String get sideEffectsDetailWhen => 'Quand';

  @override
  String get sideEffectsDetailNote => 'Note';

  @override
  String get sideEffectsDetailNoNote => 'Aucune note';

  @override
  String allergiesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count allergies enregistrées',
      one: '1 allergie enregistrée',
    );
    return '$_temp0';
  }

  @override
  String get allergiesEmpty => 'Aucune allergie enregistrée';

  @override
  String get allergiesSafetyNote =>
      'Un médicament est comparé à cette liste par son nom, lorsque vous l\'ajoutez et lorsque vous l\'ouvrez. Les médicaments apparentés (par exemple un autre antibiotique de la même famille) ne sont pas reconnus : demandez à votre médecin ou pharmacien.';

  @override
  String allergiesAdded(String date) {
    return 'Ajoutée le $date';
  }

  @override
  String get allergySeverityMild => 'Légère';

  @override
  String get allergySeverityModerate => 'Modérée';

  @override
  String get allergySeverityHigh => 'Élevée';

  @override
  String allergiesSeverityLine(String severity) {
    return 'Gravité : $severity';
  }

  @override
  String allergiesSeverityWithSymptoms(String severity, String symptoms) {
    return 'Gravité : $severity — $symptoms';
  }

  @override
  String get allergiesOtherTitle => 'Des allergies non médicamenteuses ?';

  @override
  String get allergiesOtherBody =>
      'Vous pouvez aussi noter ici les allergies alimentaires, environnementales et autres.';

  @override
  String get allergiesAddNew => 'Ajouter une allergie';

  @override
  String get allergiesTapHint =>
      'Touchez une allergie pour la modifier ou la retirer';

  @override
  String get allergySheetEditTitle => 'Modifier l\'allergie';

  @override
  String get allergySheetAddTitle => 'Ajouter une allergie';

  @override
  String get allergySheetNote =>
      'Un médicament portant ce nom est signalé lorsque vous l\'ajoutez ou l\'ouvrez.';

  @override
  String get allergySheetNameLabel => 'Nom de l\'allergène';

  @override
  String get allergySheetSeverityLabel => 'Gravité de la réaction';

  @override
  String get allergySheetSymptomsLabel => 'Symptômes observés';

  @override
  String get allergySheetNameHint => 'p. ex. pénicilline, arachides, latex';

  @override
  String get allergySheetSymptomsHint =>
      'p. ex. éruption, gonflement, difficulté à respirer';

  @override
  String get allergySheetNameRequired => 'Saisissez le nom de l\'allergène.';

  @override
  String get allergySheetSave => 'Enregistrer les modifications';

  @override
  String get allergySheetSaveNew => 'Enregistrer l\'allergie';

  @override
  String get allergySheetRemove => 'Retirer cette allergie';

  @override
  String allergyRemoveTitle(String name) {
    return 'Retirer $name ?';
  }

  @override
  String get allergyRemoveBody =>
      'Elle sera retirée de la liste d\'allergies de ce profil.';

  @override
  String get allergyRemoveConfirm => 'Retirer';

  @override
  String medsDiscontinueTitle(String name) {
    return 'Arrêter $name ?';
  }

  @override
  String get medsDiscontinueBody =>
      'Il passe dans Archivés. Vous pouvez toujours le voir, mais il ne vous rappellera plus et n\'apparaîtra plus dans vos médicaments actifs.';

  @override
  String get medsDiscontinueReasonLabel => 'Motif (facultatif)';

  @override
  String get medsDiscontinueReasonHint =>
      'p. ex. traitement terminé, changement de médicament';

  @override
  String get medsDiscontinuedByUser => 'Arrêté par vous';

  @override
  String get medsClearSearch => 'Effacer la recherche';

  @override
  String medsNextTomorrow(String time) {
    return 'Prochaine : demain, $time';
  }

  @override
  String medsNextOn(String day, String time) {
    return 'Prochaine : $day, $time';
  }

  @override
  String get inventoryCountNotSet => 'Stock non renseigné';

  @override
  String get inventoryCountNotSetHelp =>
      'Indiquez combien vous en avez pour voir votre stock.';

  @override
  String get inventorySetCount => 'Renseigner';

  @override
  String get medsNoMatches =>
      'Aucun médicament ne correspond à votre recherche.';

  @override
  String get medsNoProfile => 'Aucun profil trouvé. Veuillez vous reconnecter.';

  @override
  String get addMedStockTitle => 'En stock';

  @override
  String get addMedStockLabel => 'Combien en avez-vous maintenant ?';

  @override
  String get addMedStockHint => 'ex. : 30';

  @override
  String get addMedStockHelp =>
      'L\'inventaire s\'en sert pour afficher votre stock réel et vous prévenir avant la rupture. Vous pourrez le modifier plus tard dans Inventaire.';

  @override
  String get addMedStockTooBig => 'Saisissez un nombre jusqu\'à 100000.';

  @override
  String get addMedStockSaveFailed =>
      'Médicament enregistré, mais son stock n\'a pas pu l\'être. Indiquez-le dans Inventaire.';

  @override
  String get pharmacyEmpty =>
      'Aucune pharmacie enregistrée. Ajoutez la vôtre pour l\'appeler et voir les médicaments qu\'elle fournit.';

  @override
  String get pharmacyAdd => 'Ajouter une pharmacie';

  @override
  String get pharmacySaved => 'Informations de la pharmacie enregistrées';

  @override
  String get pharmacySaveFailed => 'Impossible d\'enregistrer la pharmacie.';

  @override
  String get pharmacyCannotOpenPhone =>
      'Impossible d\'ouvrir l\'application téléphone pour ce numéro.';

  @override
  String get pharmacyCannotOpenMaps => 'Impossible d\'ouvrir la carte.';

  @override
  String get pharmacyNoAddress =>
      'Cette pharmacie n\'a pas d\'adresse enregistrée. Modifiez-la pour en ajouter une.';

  @override
  String get refillNoPharmacy => 'Aucune pharmacie enregistrée';

  @override
  String get refillSaveFailed => 'Impossible d\'enregistrer le renouvellement.';

  @override
  String refillMarked(String name) {
    return '$name marqué comme renouvelé';
  }

  @override
  String get inventoryEmpty =>
      'Aucun médicament pour l\'instant. Ajoutez-en un pour suivre son stock.';

  @override
  String get inventoryCountSaveFailed =>
      'Impossible d\'enregistrer le nouveau stock. Réessayez.';

  @override
  String get signupTitle => 'Créer un compte';

  @override
  String get signupSubtitle => 'Commencez dès aujourd\'hui votre suivi santé';

  @override
  String get signupNameLabel => 'Nom complet';

  @override
  String get signupNameHint => 'Marie Dupont';

  @override
  String get signupEmailLabel => 'Adresse e-mail';

  @override
  String get signupEmailHint => 'marie@email.com';

  @override
  String get signupPasswordLabel => 'Mot de passe';

  @override
  String get signupPasswordHint => '8 à 64 caractères';

  @override
  String get signupNameRequired => 'Saisissez votre nom.';

  @override
  String get signupPasswordRule => 'Utilisez de 8 à 64 caractères.';

  @override
  String get signupStrengthWeak => 'Faible';

  @override
  String get signupStrengthGood => 'Bien';

  @override
  String get signupStrengthStrong => 'Fort';

  @override
  String get signupButton => 'Créer un compte';

  @override
  String get signupCreating => 'Création du compte...';

  @override
  String get signupHaveAccount => 'Vous avez déjà un compte ?';

  @override
  String get signupLogIn => 'Se connecter';

  @override
  String get signupEmailInUse =>
      'Un compte existe déjà avec cet e-mail. Essayez de vous connecter.';

  @override
  String get signupWeakPassword =>
      'Ce mot de passe est trop faible. Choisissez-en un plus fort.';

  @override
  String signupAgree(String terms, String privacy) {
    return 'J\'accepte les $terms et la $privacy';
  }

  @override
  String get loginTitle => 'Bon retour';

  @override
  String get loginSubtitle => 'Connectez-vous pour continuer votre suivi santé';

  @override
  String get loginEmailHint => 'Adresse e-mail';

  @override
  String get loginPasswordHint => 'Mot de passe';

  @override
  String get loginEmailRequired => 'Saisissez votre adresse e-mail.';

  @override
  String get loginPasswordRequired => 'Saisissez votre mot de passe.';

  @override
  String get loginForgot => 'Mot de passe oublié ?';

  @override
  String get loginButton => 'Se connecter';

  @override
  String get loginLoggingIn => 'Connexion...';

  @override
  String get loginNoAccount => 'Vous n\'avez pas de compte ?';

  @override
  String get loginSignUp => 'S\'inscrire';

  @override
  String get loginWelcomeBack => 'Content de vous revoir !';

  @override
  String get loginBadCredentials => 'E-mail ou mot de passe incorrect.';

  @override
  String get loginNotVerified =>
      'Votre e-mail n\'est pas encore vérifié. Consultez votre boîte de réception.';

  @override
  String get loginTooManyAttempts =>
      'Trop de tentatives. Patientez quelques minutes puis réessayez.';

  @override
  String get loginAccountDisabled =>
      'Ce compte a été désactivé. Contactez le support.';

  @override
  String get loginResendAction => 'Renvoyer l\'e-mail';

  @override
  String get resendTitle => 'Renvoyer l\'e-mail de vérification';

  @override
  String get resendBody => 'Nous renverrons le lien de vérification à :';

  @override
  String get resendPasswordPrompt =>
      'Saisissez votre mot de passe pour confirmer :';

  @override
  String get resendCancel => 'Annuler';

  @override
  String get resendConfirm => 'Renvoyer';

  @override
  String get resendSent =>
      'E-mail de vérification envoyé ! Consultez votre boîte de réception.';

  @override
  String get alarmSoundStop => 'Arrêter le son';

  @override
  String get notifChannelDoseAppSound =>
      'Alarmes de médicaments (son de l\'appli)';

  @override
  String get alarmSoundRinging => 'Alarme de médicament en cours';

  @override
  String get notifChannelAlarmSound => 'Son de l\'alarme';

  @override
  String get schedEditTime => 'Modifier l\'heure';

  @override
  String get schedEditTimeHint => 'Touchez une heure pour la modifier.';

  @override
  String get pillColorWhite => 'Blanc';

  @override
  String get pillColorYellow => 'Jaune';

  @override
  String get pillColorPink => 'Rose';

  @override
  String get pillColorBlue => 'Bleu';

  @override
  String get pillColorOrange => 'Orange';

  @override
  String get pillColorRed => 'Rouge';

  @override
  String get pillColorGreen => 'Vert';

  @override
  String get addMedStepDetails => 'Étape 2 sur 3 · Détails';

  @override
  String get addMedStepReview => 'Étape 3 sur 3 · Vérification';

  @override
  String get addMedDetailsSection => 'Détails du médicament';

  @override
  String get addMedCatalogBadge => 'Dans le catalogue';

  @override
  String get addMedCatalogMatch => 'Correspond au catalogue des médicaments';

  @override
  String addMedAlsoKnownAs(String names) {
    return 'Aussi appelé $names';
  }

  @override
  String get addMedNameLabel => 'Nom du médicament';

  @override
  String get addMedUnitMenu => 'Unité de dosage';

  @override
  String get addMedFormTitle => 'Forme du médicament';

  @override
  String get addMedColorTitle => 'Couleur (facultatif)';

  @override
  String get addMedOptional => 'Facultatif';

  @override
  String get addMedInstructionsHint =>
      'ex. À prendre avec de la nourriture après le petit-déjeuner';

  @override
  String get addMedSafetyTitle => 'Vérification de sécurité automatique';

  @override
  String get addMedSafetyBody =>
      'À l\'enregistrement, ce médicament est comparé aux autres médicaments et aux allergies de ce profil.';

  @override
  String get addMedContinueSchedule => 'Continuer vers l\'horaire';

  @override
  String get addMedSaveMedicine => 'Enregistrer le médicament';

  @override
  String get familySomeone => 'Quelqu\'un';

  @override
  String get familyChannelName => 'Nouvelles de la famille';

  @override
  String get familyChannelDesc =>
      'Quand quelqu\'un rejoint un profil que vous partagez';

  @override
  String get familyJoinedTitle => 'Nouveau membre de la famille';

  @override
  String familyJoinedBody(String name, String profile) {
    return '$name a rejoint le profil de $profile avec votre code d\'invitation.';
  }

  @override
  String profilesSharedWith(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Partagé avec $count personnes',
      one: 'Partagé avec 1 personne',
    );
    return '$_temp0';
  }

  @override
  String get accessReadOnly =>
      'Vous pouvez voir ce profil, mais pas le modifier.';

  @override
  String get authOr => 'ou';

  @override
  String get authContinueGoogle => 'Continuer avec Google';

  @override
  String get verifyTitle => 'Vérifiez votre e-mail';

  @override
  String verifyBody(String email) {
    return 'Nous avons envoyé un lien de vérification à $email. Ouvrez l\'e-mail, touchez le lien, puis revenez ici.';
  }

  @override
  String verifyBodyNotSent(String email) {
    return 'Votre compte a été créé, mais nous n\'avons pas pu envoyer le lien de vérification à $email. Touchez \"Renvoyer le lien\".';
  }

  @override
  String get verifySpamHint =>
      'Introuvable ? Regardez dans vos courriers indésirables.';

  @override
  String get verifyCheckButton => 'J\'ai vérifié';

  @override
  String get verifyNotYet =>
      'Pas encore vérifié. Ouvrez d\'abord le lien de l\'e-mail.';

  @override
  String get verifyResend => 'Renvoyer le lien';

  @override
  String verifyResendWait(int seconds) {
    return 'Renvoyer dans $seconds s';
  }

  @override
  String get verifyBackToLogin => 'Retour à la connexion';

  @override
  String get verifyDone => 'E-mail vérifié. Connectez-vous pour continuer.';

  @override
  String get resendAlreadyVerified =>
      'Cet e-mail est déjà vérifié. Vous pouvez vous connecter.';

  @override
  String get resetTitle => 'Réinitialiser le mot de passe';

  @override
  String get resetSubtitle =>
      'Saisissez votre adresse e-mail et nous vous enverrons un lien sécurisé de réinitialisation.';

  @override
  String get resetEmailLabel => 'Adresse e-mail';

  @override
  String get resetEmailHint => 'votre@email.com';

  @override
  String get resetEmailInvalid => 'Saisissez une adresse e-mail valide.';

  @override
  String get resetSendButton => 'Envoyer le lien';

  @override
  String get resetSending => 'Envoi...';

  @override
  String get resetSentTitle => 'Lien envoyé !';

  @override
  String get resetSentBody =>
      'Si un compte existe pour cet e-mail, vérifiez votre boîte de réception (et les spams).';

  @override
  String get resetBackToLogin => 'Retour à la connexion';

  @override
  String get resetBackTooltip => 'Retour';

  @override
  String get homeStatusMissed => 'MANQUÉE';

  @override
  String get inboxTitle => 'Notifications';

  @override
  String get inboxChipApp => 'App';

  @override
  String get inboxChipMedicine => 'Médicament';

  @override
  String get inboxEmptyApp => 'Aucune notification de l\'app. Tout est à jour.';

  @override
  String get inboxEmptyMedicine =>
      'Aucune alerte médicament. Le stock et les effets secondaires sont bons.';

  @override
  String inboxMissedDose(String name) {
    return '$name a été manquée';
  }

  @override
  String inboxMissedDoseBody(String time) {
    return 'Elle était prévue à $time.';
  }

  @override
  String inboxCaregiverTaken(String name) {
    return 'Quelqu\'un d\'autre a marqué $name comme prise';
  }

  @override
  String inboxCaregiverSkipped(String name) {
    return 'Quelqu\'un d\'autre a sauté $name';
  }

  @override
  String inboxLoggedAt(String time) {
    return 'Enregistré à $time';
  }

  @override
  String inboxAppointmentTitle(String type) {
    return 'Rendez-vous : $type';
  }

  @override
  String inboxOutOfStock(String name) {
    return '$name est en rupture de stock';
  }

  @override
  String get inboxOutOfStockBody => 'Renouvelez-le dès que possible.';

  @override
  String inboxLowStock(String name) {
    return 'Il reste peu de $name';
  }

  @override
  String inboxLowStockBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Environ $count jours restants',
      one: 'Environ 1 jour restant',
      zero: 'Moins d\'un jour restant',
    );
    return '$_temp0';
  }

  @override
  String inboxSideEffect(String symptom) {
    return 'Effet secondaire : $symptom';
  }

  @override
  String inboxSideEffectBody(int severity) {
    return 'Gravité $severity/5';
  }

  @override
  String inboxSideEffectBodyWithMed(int severity, String medicine) {
    return 'Gravité $severity/5 · $medicine';
  }

  @override
  String get inboxPartial =>
      'Certains éléments n\'ont pas pu être chargés. Tirez vers le bas pour réessayer.';

  @override
  String get inboxBellLabel => 'Notifications';

  @override
  String get homeSheetMarkTaken => 'Marquer comme prise';

  @override
  String homeSheetSnooze(int minutes) {
    return 'Reporter de $minutes min';
  }

  @override
  String get homeSheetUndo => 'Annuler';

  @override
  String get homeNoDosesToday => 'Aucune prise prévue aujourd\'hui.';

  @override
  String get skipSheetTitle => 'Pourquoi sautez-vous cette prise ?';

  @override
  String get skipSheetNoReason => 'Sauter sans motif';

  @override
  String get skipSheetSave => 'Enregistrer';

  @override
  String get skipSheetOther => 'Autre';

  @override
  String get skipSheetOtherHint => 'Dites-nous pourquoi (facultatif)';

  @override
  String get skipReasonForgot => 'Oublié';

  @override
  String get skipReasonSideEffect => 'Effet secondaire';

  @override
  String get skipReasonFeltBetter => 'Je me sentais mieux';

  @override
  String get skipReasonFeltWorse => 'Je me sentais moins bien';

  @override
  String get skipReasonOutOfStock => 'Rupture de stock';

  @override
  String get skipReasonAway => 'Absent de la maison';

  @override
  String get reminderSetupCardTitle =>
      'Les rappels peuvent ne pas sonner à l\'heure';

  @override
  String get reminderSetupCardBody =>
      'Autorisez quelques réglages du téléphone pour que vos rappels sonnent à l\'heure.';

  @override
  String get reminderSetupCardButton => 'Corriger';

  @override
  String get reminderSetupTitle => 'Rendre les rappels fiables';

  @override
  String get reminderSetupIntro =>
      'Votre téléphone décide si un rappel peut sonner. Touchez Autoriser sur chaque ligne, puis choisissez Autoriser sur l\'écran du téléphone.';

  @override
  String get reminderStepNotifications => 'Afficher les notifications';

  @override
  String get reminderStepNotificationsDesc =>
      'Sans cela, aucun rappel ne peut apparaître.';

  @override
  String get reminderStepExact => 'Alarmes et rappels';

  @override
  String get reminderStepExactDesc =>
      'Les rappels sonnent à la minute exacte, sans minutes de retard.';

  @override
  String get reminderStepFullScreen => 'Alarme en plein écran';

  @override
  String get reminderStepFullScreenDesc =>
      'Permet à l’alarme de s’ouvrir sur l’écran verrouillé. Sans cela, vous recevez une notification sonore.';

  @override
  String get reminderStepLockScreen =>
      'Xiaomi : écran de verrouillage et fenêtres';

  @override
  String get reminderStepLockScreenDesc =>
      'Sur les téléphones Xiaomi, Redmi et Poco, ouvrez Autres autorisations et activez Afficher sur l\'écran de verrouillage et Afficher les fenêtres pop-up en arrière-plan. Sans elles, l\'alarme ne peut pas s\'ouvrir sur un téléphone verrouillé.';

  @override
  String get reminderStepOverlay => 'Afficher par-dessus les autres applis';

  @override
  String get reminderStepOverlayDesc =>
      'Permet à l\'alarme de s\'ouvrir par-dessus l\'appli que vous utilisez. Sans cela, vous ne voyez qu\'une notification en haut de l\'écran.';

  @override
  String get reminderStepSilence => 'Ne pas déranger : silence total';

  @override
  String get reminderStepSilenceDesc =>
      'Votre téléphone est en silence total, ce qui bloque aussi les alarmes. Choisissez « Alarmes uniquement » ou désactivez-le.';

  @override
  String get reminderStepOpen => 'Ouvrir les réglages';

  @override
  String get reminderStepBattery => 'Fonctionner en arrière-plan';

  @override
  String get reminderStepBatteryDesc =>
      'Empêche l\'économie de batterie de retarder ou bloquer les rappels.';

  @override
  String get reminderStepAutostart => 'Démarrage auto / applis en arrière-plan';

  @override
  String get reminderStepAutostartDesc =>
      'La marque de votre téléphone peut fermer des applis. Activez MedRemind dans la page qui s\'ouvre.';

  @override
  String get reminderStepAllow => 'Autoriser';

  @override
  String get reminderStepDone => 'Fait';

  @override
  String get reminderSetupAllDone =>
      'Tout est prêt. Ces réglages du téléphone sont en place.';

  @override
  String get reminderSetupClose => 'Fermer';

  @override
  String get reminderSetupLater => 'Plus tard';

  @override
  String comingSoon(String title) {
    return '$title — bientôt disponible';
  }

  @override
  String get cancel => 'Annuler';

  @override
  String get navHome => 'Accueil';

  @override
  String get navMeds => 'Médicaments';

  @override
  String get navCalendar => 'Calendrier';

  @override
  String get navReports => 'Rapports';

  @override
  String get navSettings => 'Réglages';

  @override
  String get settingsTitle => 'Réglages';

  @override
  String get settingsGroupPreferences => 'Préférences';

  @override
  String get settingsGroupAccountPlan => 'Compte et offre';

  @override
  String get settingsGroupSupportLegal => 'Assistance et légal';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsLanguage => 'Langue';

  @override
  String get settingsAccessibility => 'Accessibilité';

  @override
  String get settingsPrivacySecurity => 'Confidentialité et sécurité';

  @override
  String get settingsSubscription => 'Abonnement';

  @override
  String get settingsDataExport => 'Exportation des données';

  @override
  String get settingsDataExportTrailing => 'ZIP';

  @override
  String get settingsHelpSupport => 'Aide et assistance';

  @override
  String get settingsAbout => 'À propos';

  @override
  String get settingsAboutTrailing => 'v1.2.0';

  @override
  String get settingsPro => 'PRO';

  @override
  String get settingsLogoutTitle => 'Se déconnecter ?';

  @override
  String get settingsLogoutMessage =>
      'Les rappels sur ce téléphone s’arrêteront jusqu’à votre prochaine connexion.';

  @override
  String get settingsSignOutFailed =>
      'Impossible de se déconnecter. Réessayez.';

  @override
  String get subPlanFree => 'Gratuit';

  @override
  String get subStatusNone => 'Aucun abonnement actif';

  @override
  String get subStatusActive => 'Actif';

  @override
  String get subStatusTrial => 'Essai gratuit';

  @override
  String get subStatusCanceled =>
      'Annulé : l\'accès continue jusqu\'à la fin de la période payée';

  @override
  String get subStatusExpired => 'Expiré';

  @override
  String get subStatusGrace =>
      'Problème de paiement : vérifiez votre moyen de paiement dans le store';

  @override
  String get subRenewsOn => 'Renouvellement le';

  @override
  String get subAccessUntil => 'Accès jusqu\'au';

  @override
  String get subExpiredOn => 'Expiré le';

  @override
  String get subRestore => 'Restaurer les achats';

  @override
  String get subRestored => 'Achats restaurés';

  @override
  String get subRestoreNone => 'Aucun achat précédent n\'a été trouvé.';

  @override
  String get subUnavailable =>
      'Les achats ne sont pas disponibles pour le moment.';

  @override
  String get subRestoreFailed =>
      'Impossible de restaurer les achats. Réessayez.';

  @override
  String get subManage => 'Gérer ou annuler dans le store';

  @override
  String get subManageTitle => 'Gérer votre abonnement ?';

  @override
  String get subManageBody =>
      'Votre abonnement se gère dans votre compte du store (App Store ou Google Play). Vos fonctions Pro restent actives jusqu\'à la fin de la période payée.';

  @override
  String get subOpenStore => 'Ouvrir le store';

  @override
  String get subManageFailed => 'Impossible d\'ouvrir le store. Réessayez.';

  @override
  String get subFooter =>
      'Les abonnements se renouvellent automatiquement jusqu\'à ce que vous les annuliez dans les réglages de votre compte du store.';

  @override
  String legalDocUnavailable(String email) {
    return 'Le texte complet de ce document n\'est pas encore disponible dans l\'app. Pour en obtenir une copie, écrivez à $email.';
  }

  @override
  String get legalDocPublished => 'Le texte complet est publié en ligne.';

  @override
  String get legalDocOpen => 'Ouvrir le texte complet';

  @override
  String get legalDocOpenFailed => 'Impossible d\'ouvrir le lien. Réessayez.';

  @override
  String get a11yTextSize => 'Taille du texte';

  @override
  String get a11ySmall => 'Petit';

  @override
  String get a11yMedium => 'Moyen';

  @override
  String get a11yLarge => 'Grand';

  @override
  String get a11yExtraLarge => 'Très grand';

  @override
  String get a11yPreview => 'Aperçu';

  @override
  String get a11yPreviewText =>
      'À prendre pendant le dîner pour limiter les troubles.';

  @override
  String get a11yNote =>
      'La taille du texte s\'applique tout de suite à toute l\'app.';

  @override
  String get notifDoseTitle => 'Rappels de prise';

  @override
  String get notifDoseSubtitle => 'Me rappeler à l\'heure de chaque prise';

  @override
  String get privTitle => 'Confidentialité et sécurité';

  @override
  String get privAppLockTitle => 'Verrouillage de l\'app';

  @override
  String get privAppLockSubtitle =>
      'Demander votre empreinte, visage ou code du téléphone pour ouvrir l\'app';

  @override
  String get privPolicy => 'Politique de confidentialité';

  @override
  String get privTerms => 'Conditions d\'utilisation';

  @override
  String get accTitle => 'Compte';

  @override
  String get accProfileInfo => 'Informations du profil';

  @override
  String get accFullName => 'Nom complet';

  @override
  String get accEmail => 'Adresse e-mail';

  @override
  String get accVerified => 'Vérifié';

  @override
  String get accNotVerified => 'Non vérifié';

  @override
  String get accNoEmail => 'Aucune adresse e-mail enregistrée';

  @override
  String get accChangePhoto => 'Changer la photo';

  @override
  String get accSecurity => 'Sécurité';

  @override
  String get accChangePassword => 'Changer le mot de passe';

  @override
  String get accChangePasswordHint =>
      'Nous vous envoyons un lien par e-mail pour en choisir un nouveau';

  @override
  String get accResetTitle => 'Réinitialiser le mot de passe';

  @override
  String accResetBody(String email) {
    return 'Un lien de réinitialisation sera envoyé à $email.';
  }

  @override
  String get accSendLink => 'Envoyer le lien';

  @override
  String accResetSent(String email) {
    return 'Lien de réinitialisation envoyé à $email';
  }

  @override
  String get accResetFailed => 'Impossible d\'envoyer l\'e-mail. Réessayez.';

  @override
  String get accSignInMethods => 'Méthodes de connexion';

  @override
  String get accMethodPassword => 'E-mail et mot de passe';

  @override
  String get accMethodInUse => 'Utilisé';

  @override
  String get accSave => 'Enregistrer les modifications';

  @override
  String get accSaving => 'Enregistrement...';

  @override
  String get accSaved => 'Modifications enregistrées';

  @override
  String get accSaveFailed => 'Impossible d\'enregistrer. Réessayez.';

  @override
  String get accNameEmpty => 'Saisissez votre nom';

  @override
  String get accDeletion => 'Suppression du compte';

  @override
  String get accExportData => 'Exporter les données';

  @override
  String get upgradeContinue => 'S\'abonner';

  @override
  String get upgradePriceNote =>
      'Le store affiche le prix exact, et tout essai gratuit, avant que vous confirmiez.';

  @override
  String get upgradeSignInFirst => 'Connectez-vous d\'abord.';

  @override
  String get upgradePurchaseFailed =>
      'L\'achat n\'a pas pu être finalisé. Réessayez.';

  @override
  String get upgradePlanUnavailable =>
      'Ce forfait n\'est pas disponible pour le moment.';

  @override
  String get settingsLogOut => 'Se déconnecter';

  @override
  String get settingsLogoutComingSoon => 'Déconnexion — bientôt disponible';

  @override
  String settingsFooterVersion(String version, String build) {
    return 'MedRemind Care Health Suite • v$version (Build $build)';
  }

  @override
  String get languageTitle => 'Langue';

  @override
  String get languageNote =>
      'L\'application se met à jour instantanément après avoir choisi une langue.';

  @override
  String get homeGreetingMorning => 'Bonjour';

  @override
  String get homeGreetingAfternoon => 'Bon après-midi';

  @override
  String get homeGreetingEvening => 'Bonsoir';

  @override
  String homeGreetingWithName(String greeting, String name) {
    return '$greeting, $name 👋';
  }

  @override
  String homeDayStreak(int days) {
    return 'Série de $days jours';
  }

  @override
  String get homeAdd => 'Ajouter';

  @override
  String get homeTodaySchedule => 'Programme du jour';

  @override
  String get homeFilterAll => 'Toutes';

  @override
  String get homeFilterPending => 'En attente';

  @override
  String get homeFilterTaken => 'Prises';

  @override
  String get homeDaily => 'Quotidien';

  @override
  String homeStatTaken(int count) {
    return '$count prises';
  }

  @override
  String homeStatPending(int count) {
    return '$count en attente';
  }

  @override
  String homeStatMissed(int count) {
    return '$count manquées';
  }

  @override
  String get homeQuickAccess => 'ACCÈS RAPIDE';

  @override
  String get homeQuickVitals => 'Constantes';

  @override
  String get homeQuickDoctors => 'Médecins';

  @override
  String get homeQuickAI => 'IA Assist';

  @override
  String get homeQuickFamily => 'Famille';

  @override
  String homeScreenComingSoon(String name) {
    return 'L\'écran $name arrive bientôt.';
  }

  @override
  String homeMarkedTaken(String name) {
    return '$name marquée comme prise ✓';
  }

  @override
  String homeMarkedUntaken(String name) {
    return '$name marquée comme non prise 🔄';
  }

  @override
  String homeSkipped(String name) {
    return '$name ignorée';
  }

  @override
  String homeSkippedReason(String name, String reason) {
    return '$name ignorée — $reason';
  }

  @override
  String homeSnoozed(String name, int minutes) {
    return '$name reportée — rappel de nouveau dans $minutes min';
  }

  @override
  String homeSwitchedMember(String name) {
    return 'Passé aux médicaments de $name';
  }

  @override
  String get homeActionTaken => 'Prise';

  @override
  String get homeActionSkip => 'Ignorer';

  @override
  String get homeActionSnooze => 'Reporter';

  @override
  String get homeStatusPending => 'EN ATTENTE';

  @override
  String get homeStatusTaken => 'PRISE';

  @override
  String get homeStatusUpcoming => 'À VENIR';

  @override
  String get homeStatusSkipped => 'IGNORÉE';

  @override
  String homeRunningLow(String name, int days) {
    return '$name bientôt épuisée · $days jours restants';
  }

  @override
  String get homeRefill => 'Renouveler →';

  @override
  String get homeSkippedNote => 'Ignorée — le rappel reviendra demain';

  @override
  String get doseFormTablet => 'Comprimé';

  @override
  String get doseFormLiquid => 'Liquide';

  @override
  String get doseScheduleDaily => '1 fois par jour';

  @override
  String get doseScheduleBeforeBreakfast => 'Avant le petit-déjeuner';

  @override
  String get doseScheduleAfterBreakfast => 'Après le petit-déjeuner';

  @override
  String get doseScheduleWithDinner => 'Au dîner';

  @override
  String doseDueSoon(String time) {
    return '$time · Bientôt';
  }

  @override
  String get doseMarkTaken => 'Marquer comme prise';

  @override
  String get doseMarkUntaken => 'Marquer comme non prise';

  @override
  String get doseHideReason => 'Masquer la raison';

  @override
  String get doseSkipDose => 'Ignorer la dose';

  @override
  String get doseSnoozeFor => 'REPORTER POUR';

  @override
  String get doseReasonLabel => 'Raison (facultatif)';

  @override
  String get doseReasonHint => 'ex. : Nausées';

  @override
  String get doseConfirmSkip => 'Confirmer l\'omission';

  @override
  String get dataExportTitle => 'Exportation des données';

  @override
  String get dataExportHeroTitle => 'Exporter toutes mes données';

  @override
  String get dataExportHeroSubtitle =>
      'Obtenez une copie complète de tout ce qui est stocké dans votre compte.';

  @override
  String get dataExportBadge => 'Créé uniquement sur cet appareil';

  @override
  String get dataExportIncludedTitle => 'Ce qui est inclus';

  @override
  String get dataExportModules => '4 modules';

  @override
  String get dataExportIncludedProfiles => 'Tous les profils et médicaments';

  @override
  String get dataExportIncludedDoses =>
      'Historique complet des doses et de l\'observance';

  @override
  String get dataExportIncludedVitals => 'Signes vitaux, symptômes et notes';

  @override
  String get dataExportIncludedPrescribers =>
      'Médecins, rendez-vous et pharmacies';

  @override
  String dataExportFormatNote(String formats) {
    return 'Un fichier ZIP ($formats) est créé sur cet appareil. Vous choisissez où l’enregistrer ou le partager.';
  }

  @override
  String get dataExportFormats => 'JSON + CSV';

  @override
  String dataExportSentTo(String email) {
    return 'Données du compte $email';
  }

  @override
  String get dataExportRequest => 'Créer l’export';

  @override
  String get dataExportGenerating => 'Préparation de vos données...';

  @override
  String get dataExportSuccessTitle => 'Export prêt !';

  @override
  String get dataExportSuccessMessage =>
      'Votre fichier ZIP a été créé. Il contient vos données de santé, gardez-le en lieu sûr.';

  @override
  String get dataExportQueued => 'Non conservé par l’app après le partage';

  @override
  String get dataExportShareAgain => 'Recréer';

  @override
  String get dataExportFailed =>
      'Impossible de créer l’export. Vérifiez votre connexion et réessayez.';

  @override
  String get accountDeleteSheetTitle => 'Supprimer le compte ?';

  @override
  String get accountDeleteButton => 'Supprimer le compte';

  @override
  String accountDeleteSheetBody(int days) {
    return 'La suppression de votre compte sera programmée dans $days jours. Vous pouvez l’annuler depuis cet écran d’ici là. Ensuite, vos profils, médicaments et historique de prises seront définitivement supprimés.';
  }

  @override
  String get accountDeleteExportTitle => 'Sauvegardez d’abord vos données';

  @override
  String get accountDeleteExportHint =>
      'Créez un export ZIP de tout avant de supprimer.';

  @override
  String get accountDeleteExportButton => 'Exporter';

  @override
  String get accountDeleteConfirm => 'Programmer la suppression';

  @override
  String get accountDeleteKeep => 'Garder le compte';

  @override
  String get accountDeleteScheduledTitle => 'Suppression programmée';

  @override
  String accountDeleteScheduledBody(int days) {
    return 'Votre compte sera supprimé dans $days jours. Vous pouvez encore annuler.';
  }

  @override
  String get accountDeleteDueBody =>
      'Le délai d’attente est écoulé. Votre compte est prêt à être supprimé.';

  @override
  String get accountDeleteCancel => 'Annuler la suppression';

  @override
  String get accountDeleteRequested => 'Suppression programmée.';

  @override
  String get accountDeleteCancelled =>
      'Suppression annulée. Votre compte reste actif.';

  @override
  String get accountDeleteFailed =>
      'Impossible de mettre à jour votre demande. Vérifiez votre connexion et réessayez.';

  @override
  String get accountDeleteFooter =>
      'Nous vous conseillons d’exporter vos données d’abord.';

  @override
  String get accountPurgeRunning => 'Suppression de votre compte...';

  @override
  String get accountPurgeRunningHint =>
      'Gardez l’application ouverte jusqu’à la fin.';

  @override
  String get accountPurgeNeedsLogin =>
      'Pour votre sécurité, reconnectez-vous afin de terminer la suppression de votre compte. Rien n’a encore été supprimé.';

  @override
  String get accountPurgeLoginButton => 'Se reconnecter';

  @override
  String get accountPurgeFailed =>
      'La suppression n’a pas pu être terminée. Ce qui a déjà été supprimé le reste. Vérifiez votre connexion et réessayez.';

  @override
  String get accountPurgeRetry => 'Réessayer';

  @override
  String get accountDeleteSummaryTitle => 'Ce qui sera supprimé';

  @override
  String accountDeleteOthersLose(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count autres personnes perdront l’accès',
      one: '1 autre personne perdra l’accès',
    );
    return '$_temp0';
  }

  @override
  String accountDeleteMemberOf(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Vous serez aussi retiré de $count profils partagés avec vous. Leurs données restent à leurs propriétaires.',
      one: 'Vous serez aussi retiré de 1 profil partagé avec vous. Ses données restent à son propriétaire.',
    );
    return '$_temp0';
  }

  @override
  String get accountDeleteSubscriptionNote =>
      'Supprimer votre compte n’annule pas un abonnement payant. Annulez-le dans le store pour éviter d’autres frais.';

  @override
  String get accountDeleteSubscriptionButton => 'Gérer l’abonnement';

  @override
  String get vitalsErrEmpty => 'Veuillez saisir une valeur.';

  @override
  String get vitalsErrNotNumber => 'Veuillez saisir un nombre valide.';

  @override
  String vitalsErrRange(String min, String max, String unit) {
    return 'La valeur doit être comprise entre $min et $max $unit.';
  }

  @override
  String get vitalsErrDiastolicMissing =>
      'Veuillez saisir la valeur diastolique (celle du bas).';

  @override
  String vitalsErrDiastolicRange(String min, String max) {
    return 'La diastolique doit être comprise entre $min et $max mmHg.';
  }

  @override
  String get vitalsErrDiastolicNotLower =>
      'La diastolique doit être inférieure à la systolique.';

  @override
  String vitalsErrPulseRange(String min, String max) {
    return 'Le pouls doit être compris entre $min et $max bpm.';
  }

  @override
  String get vitalsErrFuture => 'L’heure ne peut pas être dans le futur.';

  @override
  String get vitalsErrNoProfile =>
      'Aucun profil n’est sélectionné. Revenez en arrière et réessayez.';

  @override
  String get vitalsSaveFailed =>
      'Impossible d’enregistrer la mesure. Vérifiez votre connexion et réessayez.';

  @override
  String get vitalsSavePermission =>
      'Vous n’avez pas la permission d’ajouter des mesures pour ce profil.';

  @override
  String get vitalsOptional => 'Facultatif';

  @override
  String vitalsLast(String value, String unit, String when) {
    return 'Dernière : $value $unit ($when)';
  }

  @override
  String get vitalsNoReadings =>
      'Aucune mesure pour l’instant. Appuyez sur + pour ajouter la première.';

  @override
  String get vitalsLoadFailed =>
      'Impossible de charger les mesures. Vérifiez votre connexion et réessayez.';

  @override
  String get vitalsRetry => 'Réessayer';

  @override
  String vitalsLoggedToday(int count, int total) {
    return '$count sur $total indicateurs enregistrés aujourd’hui';
  }

  @override
  String get symptomNoMedication => 'Aucun médicament lié';

  @override
  String get symptomPrivacyNote =>
      'Visible uniquement par les personnes ayant accès aux données de santé de ce profil';

  @override
  String get healthSyncTitle => 'Synchroniser les données de santé';

  @override
  String healthSyncSubtitle(String app) {
    return 'Importez tension, glycémie, poids et fréquence cardiaque depuis $app.';
  }

  @override
  String get healthSyncButton => 'Synchroniser';

  @override
  String healthSyncLast(String when) {
    return 'Dernière synchronisation : $when';
  }

  @override
  String get healthSyncNever => 'Pas encore synchronisé';

  @override
  String healthSyncDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nouvelles mesures importées',
      one: '1 nouvelle mesure importée',
    );
    return '$_temp0';
  }

  @override
  String get healthSyncNothingNew => 'Déjà à jour';

  @override
  String get healthSyncProOnly =>
      'La synchronisation santé fait partie de l’offre Pro.';

  @override
  String get healthSyncSeePlans => 'Voir les offres';

  @override
  String healthSyncDenied(String app) {
    return 'La permission n’a pas été accordée. Vous pouvez autoriser l’accès dans $app.';
  }

  @override
  String healthSyncUnavailable(String app) {
    return '$app n’est pas disponible sur cet appareil.';
  }

  @override
  String get healthSyncFailed =>
      'La synchronisation a échoué. Vérifiez votre connexion et réessayez.';

  @override
  String get symptomSelectMedication => 'Choisir un médicament (facultatif)';

  @override
  String get symptomNoMedicationsFound =>
      'Aucun médicament trouvé pour ce profil.';

  @override
  String get symptomErrNameEmpty => 'Veuillez saisir le nom du symptôme.';

  @override
  String symptomErrNameTooLong(int max) {
    return 'Le nom du symptôme est trop long (max. $max caractères).';
  }

  @override
  String symptomErrNotesTooLong(int max) {
    return 'Les notes sont trop longues (max. $max caractères).';
  }

  @override
  String get symptomSaveFailed =>
      'Impossible d’enregistrer le symptôme. Vérifiez votre connexion et réessayez.';

  @override
  String get symptomSavePermission =>
      'Vous n’avez pas la permission d’ajouter des symptômes pour ce profil.';

  @override
  String get symptomRecorded => 'Symptôme enregistré';

  @override
  String symptomRecordedFor(String name) {
    return 'Symptôme enregistré pour $name';
  }

  @override
  String dataExportLastExportNow(String timestamp) {
    return 'Dernière exportation : À l\'instant ($timestamp)';
  }

  @override
  String get helpSupportTitle => 'Aide et assistance';

  @override
  String get helpSupportSearchHint => 'Rechercher dans la FAQ...';

  @override
  String get helpSupportNoResults => 'Aucun article correspondant.';

  @override
  String get helpSupportBannerTitle => 'Service aidants et patients';

  @override
  String get helpSupportBannerSubtitle =>
      'Nous sommes là pour maintenir vos routines à l\'heure.';

  @override
  String get helpSupportFaqHeader => 'Questions fréquentes';

  @override
  String helpSupportFaqCount(int count) {
    return '$count articles';
  }

  @override
  String get helpSupportStillNeedHelp => 'Besoin d\'aide ?';

  @override
  String get helpSupportEmailSupport => 'Assistance par e-mail';

  @override
  String get helpSupportEmailAction => 'E-mail';

  @override
  String get helpSupportSubmitRequest => 'Envoyer une demande';

  @override
  String get helpSupportResponseTime => 'Nous répondons par e-mail';

  @override
  String helpSupportVersion(String version, String build) {
    return 'MedRemind v$version (build $build)';
  }

  @override
  String helpSupportEmailClipped(String email) {
    return 'Écrivez-nous à $email';
  }

  @override
  String get faqQ1 => 'Comment modifier l\'heure d\'une dose ?';

  @override
  String get faqA1 =>
      'Ouvrez l\'onglet Planning ou Médicaments, touchez la carte du médicament, sélectionnez Modifier le planning, puis ajustez vos alertes. Les changements se synchronisent instantanément entre les appareils des aidants.';

  @override
  String get faqQ2 => 'Pourquoi n\'ai-je pas reçu de rappel ?';

  @override
  String get faqA2 =>
      'Assurez-vous que l\'optimisation de la batterie est désactivée pour MedRemind dans les Réglages du téléphone. Vérifiez aussi que les Alertes critiques et les autorisations de notification sont accordées dans les réglages de votre système.';

  @override
  String get faqQ3 => 'Comment obtenir une copie de mes données ?';

  @override
  String get faqA3 =>
      'Ouvrez Réglages, puis Export des données, et touchez Créer l\'export. Vous obtenez un fichier ZIP créé sur votre téléphone ; vous choisissez où l\'enregistrer ou le partager.';

  @override
  String get faqQ4 => 'Comment ajouter un membre de la famille ?';

  @override
  String get faqA4 =>
      'Allez dans Profils, touchez Ajouter, puis envoyez une invitation par e-mail ou téléphone. La personne accepte le lien pour se connecter.';

  @override
  String get aboutTitle => 'À propos';

  @override
  String get aboutAppName => 'MedRemind';

  @override
  String aboutVersion(String version, String build) {
    return 'Version $version (build $build)';
  }

  @override
  String get aboutTerms => 'Conditions d\'utilisation';

  @override
  String get aboutPrivacy => 'Politique de confidentialité';

  @override
  String get aboutLicenses => 'Licences open source';

  @override
  String get aboutCredits => 'Crédits';

  @override
  String get aboutCreditsDesign => 'Design';

  @override
  String get aboutCreditsDesignValue => 'Équipe MedRemind';

  @override
  String get aboutCreditsDrugData => 'Données médicamenteuses';

  @override
  String get aboutCreditsDrugDataValue => 'openFDA';

  @override
  String get aboutCreditsIcons => 'Icônes';

  @override
  String get aboutCreditsIconsValue => 'Jeux open source';

  @override
  String get aboutFooter =>
      'Conçu avec soin pour les familles qui gèrent leur santé ensemble.';

  @override
  String get aboutDone => 'Terminé';

  @override
  String get upgradeTitle => 'Mettre à niveau';

  @override
  String get upgradeHeroTitle => 'Débloquez toute la puissance de MedRemind';

  @override
  String get upgradeHeroSubtitle =>
      'Interactions, renouvellements, rapports et partage familial';

  @override
  String get upgradeUnlockHeader => 'Ce que vous débloquerez';

  @override
  String get upgradeUnlockInteractions =>
      'Vérification des interactions et allergies';

  @override
  String get upgradeUnlockRefills =>
      'Suivi des stocks et alertes de renouvellement';

  @override
  String get upgradeUnlockReports => 'Rapports PDF/CSV pour votre médecin';

  @override
  String get upgradeUnlockFamily => 'Liaison familiale';

  @override
  String get upgradeSeeComparison => 'Voir la comparaison complète';

  @override
  String get upgradeChoosePlan => 'Choisissez votre forfait';

  @override
  String get upgradeMonthly => 'Mensuel';

  @override
  String get upgradeAnnual => 'Annuel';

  @override
  String get upgradePlanSoloName => 'Solo Pro';

  @override
  String get upgradePlanSoloSubtitle => 'Tout pour une personne';

  @override
  String get upgradePlanFamilyName => 'Family Pro';

  @override
  String get upgradePlanFamilySubtitle => 'Profils liés + alertes aux aidants';

  @override
  String get upgradeSelected => 'Sélectionné';

  @override
  String upgradePriceAnnual(String price) {
    return '$price/an';
  }

  @override
  String upgradePriceMonthly(String price) {
    return '$price/mois';
  }

  @override
  String get upgradeCompareAll => 'Comparer toutes les fonctions et forfaits';

  @override
  String get upgradeRestorePurchase => 'Restaurer l\'achat';

  @override
  String get compareTitle => 'Comparer les forfaits';

  @override
  String get compareColFeatures => 'Fonctions';

  @override
  String get compareColFree => 'Gratuit';

  @override
  String get compareFreeSubtitle => 'Débutant';

  @override
  String get compareColSolo => 'Solo';

  @override
  String get compareSoloSubtitle => 'Une personne';

  @override
  String get compareColFamily => 'Famille';

  @override
  String get compareFamilySubtitle => 'Toute la famille';

  @override
  String get compareGroupDaily => 'Outils quotidiens de médicaments';

  @override
  String get compareGroupClinical => 'Sécurité clinique et suivi';

  @override
  String get compareGroupFamily => 'Cercle famille et aidants';

  @override
  String get compareFeatUnlimitedMeds => 'Médicaments et rappels illimités';

  @override
  String get compareFeatAdherence => 'Calendrier d\'observance et séries';

  @override
  String get compareFeatInteractions =>
      'Vérification des interactions et allergies';

  @override
  String get compareFeatInventory => 'Stock et alertes de renouvellement';

  @override
  String get compareFeatDoctorTools => 'Outils médecin et rendez-vous';

  @override
  String get compareFeatReports => 'Rapports santé PDF/CSV';

  @override
  String get compareFeatHealthSync => 'Synchro Apple Health et Fit';

  @override
  String get compareFeatFamilyLinking => 'Liaison familiale';

  @override
  String get compareFeatMissedDose => 'Alerte aidant en cas de dose manquée';

  @override
  String get compareFeatFamilyDashboard => 'Tableau de bord familial combiné';

  @override
  String get compareChooseSolo => 'Choisir Solo Pro';

  @override
  String get compareChooseFamily => 'Choisir Family Pro';

  @override
  String get compareContinueFree => 'Continuer avec le forfait Gratuit de base';

  @override
  String get paymentTitle => 'Paiement réussi';

  @override
  String get paymentProNowTitle => 'Vous êtes maintenant Pro !';

  @override
  String paymentWelcome(String plan, String name) {
    return 'Bienvenue dans $plan, $name. Toutes les fonctions Pro sont débloquées.';
  }

  @override
  String get paymentStartPro => 'Commencer à utiliser Pro';

  @override
  String get paymentUnlockNote =>
      'Les vérifications d\'interactions, alertes de renouvellement et rapports sont désormais actifs';

  @override
  String get doctorsTitle => 'Médecins';

  @override
  String get doctorsAdd => 'Ajouter un médecin';

  @override
  String get doctorsAdded => 'Médecin ajouté avec succès';

  @override
  String doctorsCountOnFile(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count médecins enregistrés',
      one: '1 médecin enregistré',
    );
    return '$_temp0';
  }

  @override
  String get doctorsEmptyTitle => 'Aucun médecin enregistré';

  @override
  String get doctorsEmptySubtitle =>
      'Ajoutez un médecin pour lier des ordonnances';

  @override
  String get doctorsUpcomingVisits => 'Rendez-vous à venir';

  @override
  String doctorsAppointmentsScheduled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rendez-vous prévus',
      one: '1 rendez-vous prévu',
    );
    return '$_temp0';
  }

  @override
  String get doctorsView => 'Voir →';

  @override
  String get doctorsHint =>
      'Touchez un médecin pour voir les détails ou modifier';

  @override
  String doctorsMedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count médicaments',
      one: '1 médicament',
    );
    return '$_temp0';
  }

  @override
  String get doctorsDetailsSection => 'INFORMATIONS DU MÉDECIN';

  @override
  String get doctorsFieldFullName => 'Nom complet *';

  @override
  String get doctorsHintFullName => 'Entrez le nom complet';

  @override
  String get doctorsFieldSpecialty => 'Spécialité';

  @override
  String get doctorsHintSpecialty => 'Entrez la spécialité';

  @override
  String get doctorsFieldPhone => 'Numéro de téléphone';

  @override
  String get doctorsHintPhone => 'Entrez le numéro de téléphone';

  @override
  String get doctorsFieldClinic => 'Clinique / Adresse (facultatif)';

  @override
  String get doctorsHintClinic => 'Entrez la clinique ou l\'adresse';

  @override
  String get doctorsLinkMedications => 'LIER AUX MÉDICAMENTS';

  @override
  String get doctorsLinkPrompt => 'Quels médicaments ce médecin prescrit-il ?';

  @override
  String get doctorsSave => 'Enregistrer le médecin';

  @override
  String get doctorsNameRequired =>
      'Veuillez saisir le nom complet du médecin.';

  @override
  String get doctorsErrNameTooLong =>
      'Le nom doit comporter 80 caractères maximum.';

  @override
  String get doctorsErrPhone =>
      'Saisissez un numéro de téléphone valide (7 à 15 chiffres).';

  @override
  String get doctorsErrTooLong => 'Un des champs est trop long.';

  @override
  String get doctorsFieldClinicOnly => 'Clinique (facultatif)';

  @override
  String get doctorsHintClinicOnly => 'Saisissez le nom de la clinique';

  @override
  String get doctorsFieldAddress => 'Adresse (facultatif)';

  @override
  String get doctorsHintAddress => 'Saisissez l’adresse';

  @override
  String get doctorsEditTitle => 'Modifier le médecin';

  @override
  String get doctorsUpdated => 'Médecin mis à jour';

  @override
  String get doctorsSaveFailed =>
      'Impossible d’enregistrer le médecin. Vérifiez votre connexion et réessayez.';

  @override
  String get doctorsLoadFailed =>
      'Impossible de charger les médecins. Vérifiez votre connexion et réessayez.';

  @override
  String get doctorsRetry => 'Réessayer';

  @override
  String get doctorsDeleteAction => 'Supprimer le médecin';

  @override
  String get doctorsDeleteTitle => 'Supprimer ce médecin ?';

  @override
  String doctorsDeleteBody(String name) {
    return '$name sera supprimé. Les rendez-vous et les médicaments sont conservés, mais ne mentionneront plus ce médecin.';
  }

  @override
  String get doctorsDeleted => 'Médecin supprimé';

  @override
  String get doctorsDeleteFailed =>
      'Impossible de supprimer le médecin. Vérifiez votre connexion et réessayez.';

  @override
  String get doctorsNoMeds =>
      'Aucun médicament actif à associer pour le moment.';

  @override
  String get doctorsMedsLoadFailed => 'Impossible de charger les médicaments.';

  @override
  String get doctorsNoMedsLinked => 'Aucun médicament associé';

  @override
  String get doctorsLinkFailed =>
      'Médecin enregistré, mais les médicaments n’ont pas pu être associés. Ouvrez le médecin pour réessayer.';

  @override
  String get doctorsReplacesOtherDoctor =>
      'Associer un médicament ici remplace le médecin qu’il avait auparavant.';

  @override
  String get apptTitle => 'Rendez-vous';

  @override
  String get apptUpcoming => 'À venir';

  @override
  String get apptPast => 'Passés';

  @override
  String get apptStatusUpcoming => 'À VENIR';

  @override
  String get apptStatusPast => 'PASSÉ';

  @override
  String get apptNoUpcoming => 'Aucun rendez-vous à venir';

  @override
  String get apptNoPast => 'Aucun rendez-vous passé';

  @override
  String get apptListHint =>
      'Touchez un rendez-vous pour l’afficher ou le modifier';

  @override
  String get apptResources => 'RESSOURCES CLINIQUES';

  @override
  String get apptMyPrescribers => 'Mes médecins';

  @override
  String get apptQuestionsForDoctor => 'Questions pour mon médecin';

  @override
  String get apptQuestionsSubtitle =>
      'Gardez une liste à poser lors de votre visite';

  @override
  String get apptLoadFailed =>
      'Impossible de charger les rendez-vous. Vérifiez votre connexion et réessayez.';

  @override
  String get apptRetry => 'Réessayer';

  @override
  String get apptAddTitle => 'Ajouter un rendez-vous';

  @override
  String get apptEditTitle => 'Modifier le rendez-vous';

  @override
  String get apptDetailsSection => 'DÉTAILS DU RENDEZ-VOUS';

  @override
  String get apptDateTime => 'Date et heure';

  @override
  String get apptDateTimeHint => 'Touchez pour modifier';

  @override
  String get apptDoctor => 'Médecin';

  @override
  String get apptSelectDoctor => 'Choisir un médecin';

  @override
  String get apptNoDoctor => 'Aucun médecin';

  @override
  String get apptPickDoctorTitle => 'Choisir un médecin';

  @override
  String get apptNoDoctorsOnFile =>
      'Aucun médecin enregistré. Vous pouvez en ajouter un dans Médecins.';

  @override
  String get apptType => 'Type de rendez-vous';

  @override
  String get apptTypeFollowUp => 'Suivi';

  @override
  String get apptTypeCheckup => 'Bilan';

  @override
  String get apptTypeLabReview => 'Résultats d’analyses';

  @override
  String get apptTypeOther => 'Autre';

  @override
  String get apptLocation => 'Lieu (facultatif)';

  @override
  String get apptLocationHint => 'ex. Clinique City Care, cabinet 4';

  @override
  String get apptNotes => 'Notes';

  @override
  String get apptOptional => 'Facultatif';

  @override
  String get apptNotesHint =>
      'ex. Apporter les derniers résultats, demander un changement de dose...';

  @override
  String get apptRemindersTitle => 'Rappels';

  @override
  String get apptRemindersSubtitle =>
      'Recevez une notification sur ce téléphone avant le rendez-vous.';

  @override
  String get apptOffsetWeek => '1 semaine avant';

  @override
  String get apptOffsetDay => '1 jour avant';

  @override
  String get apptOffsetHours2 => '2 heures avant';

  @override
  String get apptOffsetHour => '1 heure avant';

  @override
  String get apptOffsetMinutes30 => '30 minutes avant';

  @override
  String apptOffsetCustom(int minutes) {
    return '$minutes min avant';
  }

  @override
  String get apptReminderNoteTitle => 'Rappels sur le téléphone';

  @override
  String get apptReminderNote =>
      'Les rappels sont programmés sur ce téléphone. Ils sont reprogrammés quand vous ouvrez l’appli sur un nouveau téléphone.';

  @override
  String get apptSave => 'Enregistrer le rendez-vous';

  @override
  String get apptSaved => 'Rendez-vous ajouté';

  @override
  String get apptUpdated => 'Rendez-vous mis à jour';

  @override
  String get apptDeleted => 'Rendez-vous supprimé';

  @override
  String get apptSaveFailed =>
      'Impossible d’enregistrer le rendez-vous. Vérifiez votre connexion et réessayez.';

  @override
  String get apptDeleteFailed =>
      'Impossible de supprimer le rendez-vous. Vérifiez votre connexion et réessayez.';

  @override
  String get apptDeleteTitle => 'Supprimer ce rendez-vous ?';

  @override
  String get apptDeleteBody =>
      'Le rendez-vous et ses rappels seront supprimés.';

  @override
  String get apptDeleteAction => 'Supprimer le rendez-vous';

  @override
  String get apptErrFuture => 'Veuillez choisir une date et une heure futures.';

  @override
  String get apptErrTooLong => 'Le lieu ou les notes sont trop longs.';

  @override
  String get apptErrReminders => 'Choisissez 5 rappels au maximum.';

  @override
  String apptNotifTitle(String doctor) {
    return 'Rendez-vous avec $doctor';
  }

  @override
  String get apptNotifTitleNoDoctor => 'Rendez-vous à venir';

  @override
  String apptNotifBody(String type, String when) {
    return '$type · $when';
  }

  @override
  String get apptChannelName => 'Rappels de rendez-vous';

  @override
  String get apptChannelDesc => 'Rappels des prochains rendez-vous médicaux';

  @override
  String get notesTitle => 'Notes pour le médecin';

  @override
  String get notesBanner =>
      'Ces notes sont reportées à votre prochain rendez-vous : cochez-les une fois abordées.';

  @override
  String get notesAddHint => 'Ajoutez une question ou une note...';

  @override
  String notesLinkSwitch(String when) {
    return 'Lier au prochain rendez-vous ($when)';
  }

  @override
  String notesLinkedTag(String when) {
    return 'Rendez-vous : $when';
  }

  @override
  String get notesDiscussed => 'Abordée';

  @override
  String notesSummary(int open, int done) {
    return '$open ouvertes · $done abordées';
  }

  @override
  String get notesClearDiscussed => 'Effacer les notes abordées';

  @override
  String get notesClearTitle => 'Effacer les notes abordées ?';

  @override
  String notesClearBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes abordées seront supprimées.',
      one: '1 note abordée sera supprimée.',
    );
    return '$_temp0';
  }

  @override
  String get notesCleared => 'Notes abordées effacées';

  @override
  String get notesEditTitle => 'Modifier la note';

  @override
  String get notesEditHint => 'Saisissez une question ou une note...';

  @override
  String get notesSave => 'Enregistrer';

  @override
  String get notesNextAppointment => 'Prochain rendez-vous';

  @override
  String get notesEmptyTitle => 'Aucune note pour le moment';

  @override
  String get notesEmptySubtitle =>
      'Ajoutez une question à aborder lors de votre prochain rendez-vous.';

  @override
  String get notesDeleted => 'Note supprimée';

  @override
  String get notesDeleteTitle => 'Supprimer cette note ?';

  @override
  String get notesDeleteAction => 'Supprimer';

  @override
  String get notesErrEmpty => 'Veuillez saisir une question ou une note.';

  @override
  String get notesErrTooLong =>
      'Une note peut contenir jusqu’à 500 caractères.';

  @override
  String get notesSaveFailed =>
      'Impossible d’enregistrer la note. Vérifiez votre connexion et réessayez.';

  @override
  String get notesLoadFailed =>
      'Impossible de charger les notes. Vérifiez votre connexion et réessayez.';

  @override
  String get notesRetry => 'Réessayer';

  @override
  String notesToday(String time) {
    return 'Aujourd’hui, $time';
  }

  @override
  String notesYesterday(String time) {
    return 'Hier · $time';
  }

  @override
  String notesDateTime(String date, String time) {
    return '$date · $time';
  }

  @override
  String apptQuestionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count questions ouvertes',
      one: '1 question ouverte',
      zero: 'Aucune question ouverte',
    );
    return '$_temp0';
  }

  @override
  String get proGateTitle => 'Fonction Solo Pro';

  @override
  String get proGateBody =>
      'Les médecins, les rendez-vous et les notes pour le médecin font partie de l’offre Solo Pro. Ce que vous avez déjà enregistré reste ici et peut être consulté ou supprimé.';

  @override
  String get proGateSeePlans => 'Voir les offres';

  @override
  String get proReadOnlyBanner =>
      'Lecture seule avec l’offre gratuite. Passez à Solo Pro pour ajouter ou modifier.';

  @override
  String get medsTitle => 'Médicaments';

  @override
  String medsMemberMedications(String name) {
    return 'Médicaments de $name';
  }

  @override
  String medsActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count médicaments actifs',
      one: '1 médicament actif',
    );
    return '$_temp0';
  }

  @override
  String get medsManageHeader => 'GÉRER';

  @override
  String get medsInventory => 'Inventaire';

  @override
  String medsLowBadge(int count) {
    return '$count FAIBLE';
  }

  @override
  String get medsAllergies => 'Allergies';

  @override
  String get medsSideEffects => 'Effets secondaires';

  @override
  String get medsPharmacy => 'Pharmacie';

  @override
  String get medsSearchHint => 'Rechercher des médicaments...';

  @override
  String medsTabActive(int count) {
    return 'Actifs ($count)';
  }

  @override
  String medsTabArchived(int count) {
    return 'Archivés ($count)';
  }

  @override
  String get medsEmptyArchived => 'Aucun médicament archivé';

  @override
  String get medsEmpty => 'Aucun médicament trouvé';

  @override
  String medsMovedToArchived(String name) {
    return '$name déplacé vers Archivés';
  }

  @override
  String get medsDiscontinueError =>
      'Impossible d\'arrêter le médicament. Veuillez réessayer.';

  @override
  String get medsDiscontinueBarrierLabel => 'Fermer arrêter le médicament';

  @override
  String get medsDiscontinue => 'Arrêter';

  @override
  String get medsLowStock => 'STOCK FAIBLE';

  @override
  String get medsBadgeActive => 'ACTIF';

  @override
  String get medsScheduleNotSet => 'Horaire non défini';

  @override
  String get medsFrequencyAsNeeded => 'Au besoin';

  @override
  String medsFrequencySelectedDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '${count}x les jours sélectionnés',
      one: '1x les jours sélectionnés',
    );
    return '$_temp0';
  }

  @override
  String medsFrequencyCyclical(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '${count}x cyclique',
      one: '1x cyclique',
    );
    return '$_temp0';
  }

  @override
  String get medsFrequencyTapering => 'Schéma dégressif';

  @override
  String medsFrequencyDaily(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '${count}x par jour',
      one: '1x par jour',
    );
    return '$_temp0';
  }

  @override
  String medsNextDoseTomorrow(String time) {
    return 'Demain $time';
  }

  @override
  String medsNextDoseWeekday(String day, String time) {
    return '$day $time';
  }

  @override
  String medsEnds(String date) {
    return 'Se termine le $date';
  }

  @override
  String medsNext(String time) {
    return 'Suivant : $time';
  }

  @override
  String get medsWeekdayMon => 'lun';

  @override
  String get medsWeekdayTue => 'mar';

  @override
  String get medsWeekdayWed => 'mer';

  @override
  String get medsWeekdayThu => 'jeu';

  @override
  String get medsWeekdayFri => 'ven';

  @override
  String get medsWeekdaySat => 'sam';

  @override
  String get medsWeekdaySun => 'dim';

  @override
  String get medsFormCapsule => 'Gélule';

  @override
  String get medsFormDrops => 'Gouttes';

  @override
  String get medsFormInjection => 'Injection';

  @override
  String medsDayOf(int day, int total) {
    return 'Jour $day sur $total';
  }

  @override
  String medsDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours restants',
      one: '1 jour restant',
    );
    return '$_temp0';
  }

  @override
  String medsUnitTablet(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'comprimés',
      one: 'comprimé',
    );
    return '$_temp0';
  }

  @override
  String medsUnitCapsule(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'gélules',
      one: 'gélule',
    );
    return '$_temp0';
  }

  @override
  String medsUnitBottle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'flacons',
      one: 'flacon',
    );
    return '$_temp0';
  }

  @override
  String medsUnitDose(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'doses',
      one: 'dose',
    );
    return '$_temp0';
  }

  @override
  String get inventoryTitle => 'Inventaire';

  @override
  String inventoryMedicationsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count médicaments',
      one: '1 médicament',
    );
    return '$_temp0';
  }

  @override
  String get inventoryTrackedSupply => 'Stock suivi';

  @override
  String inventoryLowStockCount(int count) {
    return '$count STOCK FAIBLE';
  }

  @override
  String get inventoryFilterAll => 'Tous';

  @override
  String get inventoryFilterLow => 'Stock faible';

  @override
  String get inventoryFilterOk => 'OK';

  @override
  String get inventoryEmptyFilter => 'Aucun médicament dans ce filtre';

  @override
  String get inventoryStatusLow => 'FAIBLE';

  @override
  String get inventoryStatusOk => 'OK';

  @override
  String get inventoryRunningLow =>
      'Stock faible — commandez un renouvellement';

  @override
  String get inventoryRefill => 'Renouveler →';

  @override
  String get inventoryAdjustCount => 'Ajuster la quantité';

  @override
  String get inventorySufficient => 'Stock suffisant';

  @override
  String get inventoryEdit => 'Modifier';

  @override
  String inventoryCountUpdated(String name, int count) {
    return '$name mis à jour à $count';
  }

  @override
  String inventorySupplyDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '~$count jours',
      one: '~1 jour',
    );
    return '$_temp0';
  }

  @override
  String get inventoryAdjustSave => 'Enregistrer la quantité';

  @override
  String inventoryCurrentOnHand(int quantity, String unit) {
    return 'Disponible actuel : $quantity $unit';
  }

  @override
  String inventoryAfterRefill(int quantity) {
    return 'Après renouvellement : $quantity';
  }

  @override
  String inventoryFullBottle(int quantity) {
    return 'Flacon complet : $quantity';
  }

  @override
  String inventoryHalfPack(int quantity) {
    return 'Demi-pack : $quantity';
  }

  @override
  String get addManualColorWhite => 'Blanc';

  @override
  String get addManualColorYellow => 'Jaune';

  @override
  String get addManualColorPink => 'Rose';

  @override
  String get addManualColorBlue => 'Bleu';

  @override
  String get addManualColorOrange => 'Orange';

  @override
  String get addManualColorPeach => 'Pêche';

  @override
  String get addManualColorGreen => 'Vert';

  @override
  String get addManualDraftSaved =>
      'Brouillon enregistré : complétez-le plus tard !';

  @override
  String get addMedTitle => 'Ajouter un médicament';

  @override
  String get addManualRxVerified => 'RX VÉRIFIÉ';

  @override
  String get medsMedicationDetails => 'DÉTAILS DU MÉDICAMENT';

  @override
  String get medsFieldName => 'Nom du médicament';

  @override
  String get medsFieldStrength => 'Dosage';

  @override
  String get medsFieldForm => 'Forme du médicament';

  @override
  String get addManualSelectForm => 'Sélectionner la forme';

  @override
  String get addManualColorOptional => 'Couleur (facultatif)';

  @override
  String get medsFieldInstructions => 'Instructions spéciales';

  @override
  String get addManualOptional => 'Facultatif';

  @override
  String get addManualInstructionsHint =>
      'ex. Prendre avec de la nourriture après le petit-déjeuner, éviter le pamplemousse...';

  @override
  String get addManualContinueToSchedule => 'Continuer vers le planning →';

  @override
  String get addManualSaveDraft => 'Enregistrer comme brouillon';

  @override
  String get addManualNameHint => 'Entrez le nom du médicament';

  @override
  String get addManualMatchesIndex => 'Correspond à l\'index clinique';

  @override
  String get addManualStrengthHint => 'ex. 500';

  @override
  String get addManualFormOther => 'Autre';

  @override
  String get addManualFormOtherSubtitle =>
      'Entrez une autre forme de médicament';

  @override
  String get addManualCustomForm => 'Forme personnalisée';

  @override
  String get addManualCustomFormHint =>
      'ex. Crème, Inhalateur, Patch, Spray...';

  @override
  String get addManualCustomFormRequired =>
      'Veuillez entrer la forme du médicament';

  @override
  String get addManualInteractionTitle =>
      'Vérifications automatiques des interactions';

  @override
  String get addManualInteractionBody =>
      'Nous comparerons ce dosage avec vos médicaments déjà enregistrés à l\'étape suivante.';

  @override
  String get addMedScanLabel => 'Scanner l\'étiquette';

  @override
  String get addMedSearch => 'Rechercher';

  @override
  String get addMedManualEntry => 'Saisie manuelle';

  @override
  String addMedMatchingCount(int count) {
    return 'Médicaments correspondants ($count)';
  }

  @override
  String get addMedTipTitle => 'Astuce : vérifiez la boîte';

  @override
  String get addMedTipBody =>
      'Choisissez l\'entrée qui correspond au nom et au dosage imprimés sur la boîte de votre médicament.';

  @override
  String get addMedSearchFailed => 'La recherche a échoué. Réessayez.';

  @override
  String get addMedCheckFailedTitle =>
      'Impossible de vérifier les interactions';

  @override
  String get addMedCheckFailedBody =>
      'Nous n\'avons pas pu lire vos autres médicaments : celui-ci n\'a pas été vérifié (doublons, interactions). Réessayez ou continuez sans vérification.';

  @override
  String get addMedCheckSkip => 'Continuer sans vérifier';

  @override
  String get addMedCantFind => 'Vous ne trouvez pas votre médicament ?';

  @override
  String get addMedAddManually => 'Ajouter manuellement';

  @override
  String get addMedEmptyTitle => 'Rechercher un médicament';

  @override
  String get addMedEmptySubtitle =>
      'Entrez un nom de médicament ci-dessus ou scannez son étiquette';

  @override
  String get addMedNoResultsTitle => 'Aucun médicament trouvé';

  @override
  String addMedNoResultsFor(String query) {
    return 'Aucun résultat pour « $query »';
  }

  @override
  String get addMedSelectAction => 'Sélectionner ›';

  @override
  String get reviewScanNameRequired => 'Veuillez entrer le nom du médicament.';

  @override
  String get reviewScanStrengthRequired =>
      'Veuillez entrer le dosage du médicament.';

  @override
  String get reviewScanTitle => 'Vérifier le scan';

  @override
  String get scanCaptureFailed => 'Échec de la capture : réessayez.';

  @override
  String get scanCaptureError => 'Impossible de capturer l\'image. Réessayez.';

  @override
  String get scanGalleryError => 'Impossible d\'ouvrir l\'image. Réessayez.';

  @override
  String scanDetectedOne(String name) {
    return '✓ Détecté : $name';
  }

  @override
  String scanDetectedCount(int count) {
    return '✓ $count médicaments détectés';
  }

  @override
  String get scanTextNoMedicine =>
      'Du texte a été détecté, mais les détails du médicament n\'ont pas pu être identifiés.';

  @override
  String get scanNoText =>
      'Aucun texte détecté. Gardez le document clair, plat et bien éclairé.';

  @override
  String get scanReadError => 'Impossible de lire l\'image. Réessayez.';

  @override
  String get scanRescanAgain => 'Veuillez scanner le médicament à nouveau.';

  @override
  String get scanFitFrameHint =>
      'Placez l\'étiquette du médicament ou l\'ordonnance complète dans le cadre';

  @override
  String get scanEnterManually => 'Saisir le médicament manuellement';

  @override
  String get scanRetakePhoto => 'Reprendre la photo';

  @override
  String get scanReadingPrescription => 'Lecture de l\'ordonnance...';

  @override
  String get scanStatusReading => 'LECTURE';

  @override
  String get scanStatusFound => 'TROUVÉ';

  @override
  String get scanStatusInFrame => 'DANS LE CADRE';

  @override
  String get scanStatusReady => 'PRÊT';

  @override
  String get scanCameraUnavailable => 'Caméra indisponible';

  @override
  String get scanStartingCamera => 'Démarrage de la caméra...';

  @override
  String get scanCapturingDocument => 'Capture du document...';

  @override
  String get scanReadingMedicineText => 'Lecture du texte du médicament...';

  @override
  String get scanMedicineDetected => 'Médicament détecté';

  @override
  String scanMedicinesDetected(int count) {
    return '$count médicaments détectés';
  }

  @override
  String get scanImageCaptured => 'Image capturée';

  @override
  String get scanMedicineOrRxDetected => 'Médicament ou ordonnance détecté';

  @override
  String get scanPointCameraHint =>
      'Pointez la caméra vers le médicament ou l\'ordonnance';

  @override
  String get scanFlash => 'Flash';

  @override
  String get scanShutter => 'Scanner';

  @override
  String get scanGallery => 'Galerie';

  @override
  String get scanTryAgain => 'Réessayer';

  @override
  String scanMedicineBadgeNumber(int index) {
    return 'MÉDICAMENT $index DÉTECTÉ';
  }

  @override
  String get scanMedicineBadgeSingular => 'MÉDICAMENT DÉTECTÉ';

  @override
  String get scanFieldStrength => 'Dosage';

  @override
  String get scanFieldForm => 'Forme';

  @override
  String get scanFieldFrequency => 'Fréquence';

  @override
  String get medsFieldInstructionsShort => 'Instructions';

  @override
  String get scanReviewAdd => 'Vérifier et ajouter le médicament';

  @override
  String get stepSchedule => 'Planning';

  @override
  String get reviewScanScanned => 'SCANNÉ';

  @override
  String get reviewScanReadSuccess =>
      'Nous avons lu ces détails sur votre étiquette : vérifiez et corrigez si nécessaire !';

  @override
  String get reviewScanInstructionsHint =>
      'Entrez les instructions du médicament';

  @override
  String get reviewScanStrengthUnclear =>
      'Le champ du dosage était flou sur la photo : veuillez vérifier manuellement.';

  @override
  String get reviewScanRequired => 'OBLIGATOIRE';

  @override
  String get reviewScanStrengthHint => 'Entrez le dosage, ex. 500mg';

  @override
  String get reviewScanConfirmContinue => 'Confirmer et continuer →';

  @override
  String get couldNotLoadSettings => 'Impossible de charger les réglages';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get sectionAlertTypes => 'Types d\'alertes';

  @override
  String get sectionEscalationTiming => 'Délai de relance';

  @override
  String get sectionQuietHours => 'Heures calmes';

  @override
  String get escalationLabel => 'Rappeler à nouveau après';

  @override
  String get escalationMinutesDesc =>
      'Si une prise n\'est pas confirmée, rappeler à nouveau';

  @override
  String get quietHoursLabel => 'Heures calmes';

  @override
  String get quietHoursDoseNote =>
      'Les heures calmes ne retardent que les alertes de renouvellement et de rendez-vous. Vos rappels de prise sonnent toujours à l\'heure.';

  @override
  String get btnSavePreferences => 'Enregistrer les préférences';

  @override
  String get snackbarSaved => 'Préférences enregistrées';

  @override
  String get snackbarSavedDone => 'Préférences enregistrées !';

  @override
  String minutesFormat(int minutes) {
    return '$minutes minutes';
  }

  @override
  String get appBlockedUpdateTitle => 'Mise à jour requise';

  @override
  String get appBlockedUpdateBody =>
      'Cette version de MedRemind n’est plus prise en charge. Mettez-la à jour pour continuer. Les rappels déjà programmés sur cet appareil sonneront toujours.';

  @override
  String get appBlockedUpdateButton => 'Mettre à jour';

  @override
  String get appBlockedMaintenanceTitle => 'En maintenance';

  @override
  String get appBlockedMaintenanceBody =>
      'MedRemind est brièvement indisponible pendant des améliorations. Les rappels déjà programmés sur cet appareil sonneront toujours. Réessayez bientôt.';

  @override
  String get appBlockedRetryButton => 'Réessayer';

  @override
  String get legalReconsentTitle => 'Veuillez accepter nos conditions';

  @override
  String get legalReconsentBody =>
      'Pour continuer à utiliser MedRemind, consultez et acceptez les Conditions d’utilisation et la Politique de confidentialité. Les rappels déjà programmés sur cet appareil sonneront toujours.';

  @override
  String get legalReconsentAgree =>
      'J\'ai lu et j\'accepte les Conditions d\'utilisation et la Politique de confidentialité';

  @override
  String get legalReconsentAccept => 'Accepter et continuer';

  @override
  String get legalReconsentSignOut => 'Se déconnecter';

  @override
  String get legalReconsentError =>
      'Impossible d\'enregistrer votre choix. Veuillez réessayer.';

  @override
  String get supportRequestTitle => 'Envoyer une demande';

  @override
  String get supportRequestIntro =>
      'Dites-nous ce qui ne va pas ou ce dont vous avez besoin. Notre équipe vous répondra par e-mail.';

  @override
  String get supportRequestSubjectLabel => 'Objet';

  @override
  String get supportRequestSubjectHint => 'ex. Les rappels ne sonnent pas';

  @override
  String get supportRequestBodyLabel => 'Détails';

  @override
  String get supportRequestBodyHint =>
      'Décrivez le problème et ce que vous attendiez';

  @override
  String get supportRequestSend => 'Envoyer la demande';

  @override
  String get supportRequestSubjectRequired => 'Veuillez saisir un objet';

  @override
  String get supportRequestBodyRequired => 'Veuillez décrire votre demande';

  @override
  String get supportRequestSent =>
      'Demande envoyée. Merci, nous vous répondrons par e-mail.';

  @override
  String get supportRequestQueued =>
      'Pas de connexion. Votre demande est enregistrée et sera envoyée automatiquement dès que vous serez en ligne.';

  @override
  String get supportRequestError =>
      'Impossible d\'envoyer votre demande. Veuillez réessayer.';

  @override
  String get supportRequestSignIn => 'Connectez-vous pour envoyer une demande.';

  @override
  String helpSupportEmailOpenFailed(String email) {
    return 'Impossible d\'ouvrir votre application de messagerie. Écrivez-nous à $email';
  }

  @override
  String get appLockTitle => 'MedRemind est verrouillée';

  @override
  String get appLockSubtitle =>
      'Déverrouillez avec votre empreinte, votre visage ou le code du téléphone pour continuer.';

  @override
  String get appLockUnlock => 'Déverrouiller';

  @override
  String get appLockSignOut => 'Se déconnecter';

  @override
  String get appLockReasonUnlock => 'Déverrouiller MedRemind';

  @override
  String get appLockReasonEnable =>
      'Confirmez pour activer le verrouillage de l\'app';

  @override
  String get appLockReasonDisable =>
      'Confirmez pour désactiver le verrouillage de l\'app';

  @override
  String get appLockUnsupported =>
      'Configurez d\'abord un verrouillage d\'écran ou une empreinte sur ce téléphone pour utiliser le verrouillage de l\'app.';

  @override
  String get appLockNotVerified =>
      'Impossible de vérifier votre identité. Veuillez réessayer.';

  @override
  String get rptTitle => 'Créer un rapport';

  @override
  String get rptProfile => 'PROFIL';

  @override
  String get rptProfileHelp => 'Le rapport concerne le profil affiché.';

  @override
  String get rptDateRange => 'PÉRIODE';

  @override
  String rptDaysTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '1 jour',
    );
    return '$_temp0';
  }

  @override
  String get rptPreset7 => '7 derniers jours';

  @override
  String get rptPreset30 => '30 derniers jours';

  @override
  String get rptPreset90 => '90 derniers jours';

  @override
  String get rptPresetCustom => 'Personnalisé';

  @override
  String get rptFrom => 'DU';

  @override
  String get rptTo => 'AU';

  @override
  String get rptErrFromAfterTo =>
      'La date de début doit précéder la date de fin.';

  @override
  String get rptErrTooLong => 'Un rapport peut couvrir au maximum 365 jours.';

  @override
  String get rptErrFuture => 'La date de fin ne peut pas être dans le futur.';

  @override
  String get rptData => 'DONNÉES À INCLURE';

  @override
  String rptSelectedCount(int count) {
    return '$count sélectionnés';
  }

  @override
  String get rptOptAdherence => 'Observance';

  @override
  String get rptOptVitals => 'Signes vitaux';

  @override
  String get rptOptSideEffects => 'Effets secondaires';

  @override
  String get rptOptAdherenceDesc =>
      'Prises, oublis et doses sautées par jour et par médicament';

  @override
  String get rptOptVitalsDesc =>
      'Tension, glycémie, poids et fréquence cardiaque';

  @override
  String get rptOptSideEffectsDesc => 'Symptômes, intensité et notes';

  @override
  String get rptHealthAccessNote =>
      'Les signes vitaux et les effets secondaires nécessitent l’accès santé à ce profil.';

  @override
  String get rptSelectOne => 'Sélectionnez au moins un type de données.';

  @override
  String get rptSummaryTitle => 'Votre rapport contiendra';

  @override
  String get rptLargeNote =>
      'Une longue période peut demander un peu plus de temps.';

  @override
  String get rptGenerate => 'Générer le rapport';

  @override
  String get rptLoadingData => 'Chargement de vos données…';

  @override
  String get rptBuilding => 'Préparation du PDF et du CSV…';

  @override
  String get rptPrivacyNote =>
      'Le rapport est créé sur ce téléphone. Rien n’est envoyé à un serveur.';

  @override
  String get rptReadyTitle => 'Rapport prêt';

  @override
  String rptSectionNotIncluded(String section) {
    return 'Non inclus : $section';
  }

  @override
  String rptSectionTruncated(String section) {
    return 'Seules les entrées les plus récentes sont incluses : $section';
  }

  @override
  String rptFileInfo(String pdf, String csv) {
    return 'PDF $pdf · CSV $csv';
  }

  @override
  String get rptNoDataTitle => 'Aucune donnée sur cette période';

  @override
  String get rptNoDataBody =>
      'Rien à signaler pour ces dates. Essayez une période plus longue.';

  @override
  String get rptTooLargeTitle => 'Cette période est trop grande';

  @override
  String get rptTooLargeBody =>
      'Choisissez une période plus courte et réessayez.';

  @override
  String get rptErrorTitle => 'Impossible de créer le rapport';

  @override
  String get rptErrorBody => 'Vérifiez votre connexion et réessayez.';

  @override
  String get rptTryAgain => 'Réessayer';

  @override
  String get rptChangeOptions => 'Modifier la période ou les options';

  @override
  String get rptLTitle => 'Rapport de santé MedRemind';

  @override
  String get rptLSubtitle => 'Rapport d’observance des médicaments';

  @override
  String get rptLProfile => 'Profil';

  @override
  String get rptLDateRange => 'Période';

  @override
  String get rptLGeneratedAt => 'Généré le';

  @override
  String get rptLDisclaimerLabel => 'Avertissement';

  @override
  String get rptLDisclaimer =>
      'Ce rapport est établi à partir des informations saisies dans l’appli. Ce n’est pas un diagnostic médical. Parlez-en à votre médecin.';

  @override
  String get rptLAdherenceSummary => 'Résumé de l’observance';

  @override
  String get rptLAdherenceByDay => 'Observance par jour';

  @override
  String get rptLAdherenceByMedication => 'Observance par médicament';

  @override
  String get rptLMissedReasons => 'Doses oubliées et sautées par motif';

  @override
  String get rptLVitals => 'Signes vitaux (résumé quotidien)';

  @override
  String get rptLSideEffects => 'Effets secondaires';

  @override
  String get rptLDate => 'Date';

  @override
  String get rptLDateTime => 'Date et heure';

  @override
  String get rptLMedication => 'Médicament';

  @override
  String get rptLTaken => 'Prises';

  @override
  String get rptLMissed => 'Oubliées';

  @override
  String get rptLSkipped => 'Sautées';

  @override
  String get rptLPending => 'En attente';

  @override
  String get rptLAdherencePercent => 'Observance %';

  @override
  String get rptLReason => 'Motif';

  @override
  String get rptLCount => 'Nombre';

  @override
  String get rptLType => 'Type';

  @override
  String get rptLReadings => 'Mesures';

  @override
  String get rptLAverage => 'Moyenne';

  @override
  String get rptLMin => 'Min';

  @override
  String get rptLMax => 'Max';

  @override
  String get rptLUnit => 'Unité';

  @override
  String get rptLSymptom => 'Symptôme';

  @override
  String get rptLSeverity => 'Intensité (1-5)';

  @override
  String get rptLNotes => 'Notes';

  @override
  String get rptLReasonForgot => 'Oubli';

  @override
  String get rptLReasonSideEffect => 'Effet secondaire';

  @override
  String get rptLReasonRanOut => 'Plus de stock';

  @override
  String get rptLReasonOther => 'Autre';

  @override
  String get rptLReasonUnspecified => 'Aucun motif indiqué';

  @override
  String get rptLVitalBloodPressure => 'Tension artérielle';

  @override
  String get rptLVitalGlucose => 'Glycémie';

  @override
  String get rptLVitalWeight => 'Poids';

  @override
  String get rptLVitalHeartRate => 'Fréquence cardiaque';

  @override
  String get rptLNoData => 'Aucune donnée sur cette période';

  @override
  String get rptLNotAvailable =>
      'Non disponible (pas d’accès, ou chargement impossible)';

  @override
  String get rptLTruncated =>
      'Seules les entrées les plus récentes sont affichées (limite atteinte)';

  @override
  String get rptLOverallAdherence => 'Observance globale';

  @override
  String get rptLDecidedDoses => 'doses avec un résultat';

  @override
  String get rptLDayOverview => 'Jour par jour';

  @override
  String get rptLLegendAllTaken => 'Toutes prises';

  @override
  String get rptLLegendMissed => 'Oubliées';

  @override
  String get rptLLegendSkipped => 'Sautées';

  @override
  String get rptLLegendPending => 'En attente';

  @override
  String get rptLLegendNoDoses => 'Aucune dose';

  @override
  String rptLPage(int page, int pages) {
    return 'Page $page sur $pages';
  }

  @override
  String get rptPreviewPdf => 'Aperçu du PDF';

  @override
  String get rptSharePdf => 'Partager le PDF';

  @override
  String get rptShareCsv => 'Partager le CSV';

  @override
  String get rptShareFailed => 'Impossible de partager le fichier. Réessayez.';

  @override
  String get rptViewerTitle => 'Aperçu du PDF';

  @override
  String get rptShareSubject => 'Rapport de santé MedRemind';

  @override
  String get rptViewerError => 'Impossible d’afficher le PDF.';

  @override
  String get rptProTitle => 'Les rapports plus longs sont une fonction Pro';

  @override
  String get rptProBody =>
      'Les rapports gratuits couvrent les 7 derniers jours. Avec Solo Pro, vous pouvez faire un rapport sur 30 jours, 90 jours ou toute période jusqu’à un an.';

  @override
  String get rptProBadge => 'Pro';

  @override
  String get aiConsentTitle => 'Avant d’utiliser l’assistant IA';

  @override
  String get aiConsentIntro =>
      'L’assistant affiche des conseils de prudence et les informations des notices officielles de vos médicaments. Les réponses rédigées par IA ne sont pas encore disponibles : rien n’est donc envoyé à un service d’IA.';

  @override
  String get aiConsentSentTitle => 'Ce qui est enregistré et partagé';

  @override
  String get aiConsentSentBody =>
      'Vos conversations sont enregistrées dans votre compte MedRemind jusqu’à ce que vous les supprimiez. Pour consulter une notice, le nom du médicament est envoyé au service public de notices de la FDA (openFDA).';

  @override
  String get aiConsentNeverTitle => 'Ce qui n’est pas envoyé avec la recherche';

  @override
  String get aiConsentNeverBody =>
      'Votre nom, date de naissance, e-mail, numéro de téléphone ou toute autre information sur vous.';

  @override
  String get aiConsentLimits =>
      'L’assistant n’est pas un médecin. Il ne modifie jamais vos doses, ne pose jamais de diagnostic et renvoie toujours les questions médicales à votre médecin ou pharmacien. Vous pouvez le désactiver à tout moment dans Réglages > Confidentialité et sécurité.';

  @override
  String get aiConsentAgree => 'J’accepte';

  @override
  String get aiConsentNotNow => 'Pas maintenant';

  @override
  String get aiConsentSaveFailed =>
      'Impossible d’enregistrer votre choix. Vérifiez votre connexion et réessayez.';

  @override
  String get aiSettingTitle => 'Assistant IA';

  @override
  String get aiSettingSubtitle =>
      'Utiliser l’assistant et enregistrer ses conversations dans votre compte';

  @override
  String get aiSettingWithdrawn => 'L’assistant IA est désactivé';

  @override
  String get aiSafetyEmergency =>
      'Cela pourrait être une urgence. Appelez maintenant le numéro d’urgence de votre pays ou demandez de l’aide à quelqu’un près de vous. Je ne peux pas aider en cas d’urgence.';

  @override
  String get aiSafetyDoseChange =>
      'Je ne peux pas vous conseiller de modifier, sauter, arrêter ou doubler un médicament. C’est à votre médecin ou pharmacien d’en décider. Demandez-leur d’abord.';

  @override
  String get aiSafetyDiagnosis =>
      'Je ne peux pas établir de diagnostic ni expliquer ce que signifie une éruption, une douleur ou un résultat. Consultez un médecin qui pourra vous examiner.';

  @override
  String get aiReplyBlocked =>
      'Je ne peux pas répondre à cela en toute sécurité. Demandez à votre médecin ou pharmacien.';

  @override
  String get aiDisclaimer =>
      'Informations générales uniquement, pas un avis médical.';

  @override
  String get aiChatTitle => 'Assistant IA';

  @override
  String get aiChatStatus =>
      'Informations officielles des notices et conseils prudents';

  @override
  String get aiChatInputHint => 'Posez une question sur votre médicament...';

  @override
  String get aiChatFooter =>
      'Pas un avis médical. Demandez toujours à votre médecin ou pharmacien.';

  @override
  String get aiChatCaution =>
      'Les réponses utilisent votre liste de médicaments et les notices officielles de la FDA.';

  @override
  String get aiChatUnavailable =>
      'Les réponses rédigées par l’IA ne sont pas encore disponibles. Vous pouvez quand même demander à quoi sert l’un de vos médicaments, ou ses effets secondaires, avertissements ou interactions, et je vous montrerai la notice officielle de la FDA.';

  @override
  String aiChatLabelNotFound(String name) {
    return 'Je n’ai pas trouvé de notice officielle de la FDA pour $name. Demandez à votre pharmacien.';
  }

  @override
  String get aiChatLabelUnavailable =>
      'Je n’ai pas pu charger la notice de la FDA maintenant. Vérifiez votre connexion et réessayez.';

  @override
  String get aiChatSaveFailed =>
      'Ce message n’a pas pu être enregistré dans votre historique.';

  @override
  String get aiChatFull =>
      'Cette conversation est pleine. Commencez-en une nouvelle.';

  @override
  String get aiChatNewChat => 'Nouvelle conversation';

  @override
  String get aiChatLoadFailed => 'Impossible d’ouvrir cette conversation.';

  @override
  String aiChatAskSideEffects(String name) {
    return 'Quels sont les effets secondaires de $name ?';
  }

  @override
  String aiChatAskUsedFor(String name) {
    return 'À quoi sert $name ?';
  }

  @override
  String aiChatAskWarnings(String name) {
    return 'Quels sont les avertissements pour $name ?';
  }

  @override
  String get aiChatSuggested => 'Questions suggérées';

  @override
  String get aiChatEmptyHint =>
      'Posez une question sur l’un de vos médicaments. Je peux afficher sa notice officielle de la FDA.';

  @override
  String get aiHistoryTitle => 'Historique des conversations';

  @override
  String get aiHistoryNew => 'Nouvelle conversation';

  @override
  String get aiHistoryPast => 'Conversations passées';

  @override
  String get aiHistoryHint => 'Touchez une conversation pour la continuer';

  @override
  String get aiHistorySaved =>
      'Les conversations sont enregistrées dans votre compte. Vous pouvez les supprimer à tout moment.';

  @override
  String get aiHistoryEmpty => 'Aucune conversation';

  @override
  String get aiHistoryEmptyBody =>
      'Vos conversations avec l’assistant apparaîtront ici.';

  @override
  String get aiHistoryError => 'Impossible de charger vos conversations.';

  @override
  String get aiHistoryDeleteTitle => 'Supprimer cette conversation ?';

  @override
  String get aiHistoryDeleteBody =>
      'La conversation et tous ses messages seront supprimés. Action irréversible.';

  @override
  String get aiHistoryDelete => 'Supprimer';

  @override
  String get aiHistoryDeleted => 'Conversation supprimée';

  @override
  String get aiHistoryDeleteFailed =>
      'Impossible de supprimer la conversation.';

  @override
  String get aiHistoryToday => 'Aujourd’hui';

  @override
  String get aiHistoryYesterday => 'Hier';

  @override
  String get communityTitle => 'Communauté';

  @override
  String get communityCreateTitle => 'Créez votre profil de communauté';

  @override
  String get communityEditTitle => 'Modifier le profil';

  @override
  String get communityPrivacyNote =>
      'Ce nom est public. N’utilisez pas votre vrai nom, e-mail ou numéro de téléphone. Personne ne peut voir vos médicaments ni vos données de santé ici.';

  @override
  String get communityPseudonymLabel => 'Pseudonyme';

  @override
  String get communityPseudonymHint => 'p. ex. calm_river';

  @override
  String get communitySuggest => 'Suggérer un nom';

  @override
  String get communityAvatarLabel => 'Choisissez un avatar';

  @override
  String get communityBioLabel => 'À propos de vous (facultatif)';

  @override
  String get communityJoin => 'Rejoindre la communauté';

  @override
  String get communitySave => 'Enregistrer';

  @override
  String get communitySaveFailed =>
      'Impossible d’enregistrer. Vérifiez votre connexion et réessayez.';

  @override
  String get communityLoadFailed =>
      'Impossible d’ouvrir la communauté. Vérifiez votre connexion.';

  @override
  String get communityRetry => 'Réessayer';

  @override
  String get communityYourProfile => 'Votre profil de communauté';

  @override
  String get communityEditAction => 'Modifier le profil';

  @override
  String get communityProfileSaved => 'Profil enregistré';

  @override
  String get communityErrEmpty => 'Veuillez saisir un nom.';

  @override
  String get communityErrTooShort => 'Utilisez au moins 3 caractères.';

  @override
  String get communityErrTooLong => 'C’est trop long.';

  @override
  String get communityErrChars =>
      'Utilisez uniquement des lettres, chiffres, point, tiret et tiret bas.';

  @override
  String get communityErrContact =>
      'N’incluez pas d’e-mail, de numéro de téléphone ni de lien web.';

  @override
  String get communityGroupsTitle => 'Groupes';

  @override
  String get communityGroupsEmpty => 'Aucun groupe pour le moment.';

  @override
  String get communityFeedEmpty =>
      'Aucune publication dans ce groupe pour le moment.';

  @override
  String get communityDeletedAuthor => '[supprimé]';

  @override
  String get communityEdited => 'modifié';

  @override
  String get communityAgoNow => 'à l’instant';

  @override
  String communityAgoMinutes(int n) {
    return 'il y a $n min';
  }

  @override
  String communityAgoHours(int n) {
    return 'il y a $n h';
  }

  @override
  String communityAgoDays(int n) {
    return 'il y a $n j';
  }

  @override
  String get communityLoadMoreFailed =>
      'Impossible de charger plus. Touchez pour réessayer.';

  @override
  String communityVotesLabel(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n votes',
      one: '1 vote',
    );
    return '$_temp0';
  }

  @override
  String get communityNewPost => 'Nouvelle publication';

  @override
  String get communityEditPost => 'Modifier la publication';

  @override
  String get communityPostHint => 'Partagez quelque chose avec le groupe…';

  @override
  String get communityPostButton => 'Publier';

  @override
  String get communityPostSafety =>
      'Ne demandez ni ne donnez de conseils médicaux ici. Parlez-en à votre médecin ou pharmacien.';

  @override
  String get communityDenied =>
      'Impossible d’enregistrer. La publication n’est peut-être plus disponible.';

  @override
  String get communityNoProfile => 'Créez d’abord votre profil de communauté.';

  @override
  String get communityDeletePostTitle => 'Supprimer cette publication ?';

  @override
  String get communityDeleteCommentTitle => 'Supprimer ce commentaire ?';

  @override
  String get communityDeleteBody => 'Cette action est irréversible.';

  @override
  String get communityDelete => 'Supprimer';

  @override
  String get communityEdit => 'Modifier';

  @override
  String get communityCommentsTitle => 'Commentaires';

  @override
  String communityCommentsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n commentaires',
      one: '1 commentaire',
      zero: '0 commentaire',
    );
    return '$_temp0';
  }

  @override
  String get communityNoComments =>
      'Pas encore de commentaires. Soyez le premier.';

  @override
  String get communityCommentHint => 'Écrivez un commentaire…';

  @override
  String get communitySend => 'Envoyer';

  @override
  String get communityEditComment => 'Modifier le commentaire';

  @override
  String get communityPostGone => 'Cette publication n’est plus disponible.';

  @override
  String get communityErrBodyEmpty => 'Veuillez écrire quelque chose.';

  @override
  String communityErrBodyTooLong(int max) {
    return 'C’est trop long ($max caractères maximum).';
  }

  @override
  String get communitySavedTitle => 'Publications enregistrées';

  @override
  String get communitySavedEmpty =>
      'Vous n’avez encore enregistré aucune publication.';

  @override
  String get communitySavePost => 'Enregistrer la publication';

  @override
  String get communityUnsavePost => 'Retirer des enregistrements';

  @override
  String get communityUpvote => 'Voter pour';

  @override
  String get communityRemoveUpvote => 'Retirer le vote';

  @override
  String get communityVoteFailed =>
      'Impossible de mettre à jour votre vote. Veuillez réessayer.';

  @override
  String get communityRemoveFromSaved => 'Retirer de la liste';

  @override
  String get communitySavedButton => 'Enregistrées';

  @override
  String get communityErrInappropriate =>
      'Soyez bienveillant. Ces termes ne sont pas autorisés.';

  @override
  String get communityErrContactPost =>
      'Ne partagez pas d’adresses e-mail ni de liens.';

  @override
  String get communityReport => 'Signaler';

  @override
  String get communityBlock => 'Bloquer';

  @override
  String get communityReportTitle => 'Signaler ceci';

  @override
  String get communityReasonSpam => 'Spam';

  @override
  String get communityReasonAbuse => 'Abus ou harcèlement';

  @override
  String get communityReasonMedical => 'Mauvais conseil médical';

  @override
  String get communityReasonOther => 'Autre chose';

  @override
  String get communityReportSend => 'Envoyer le signalement';

  @override
  String get communityReportThanks => 'Merci. Nous allons l’examiner.';

  @override
  String get communityReportDenied =>
      'Envoi impossible. Vous l’avez peut-être déjà signalé.';

  @override
  String communityBlockTitle(String name) {
    return 'Bloquer $name ?';
  }

  @override
  String get communityBlockBody =>
      'Vous ne verrez plus ses publications ni ses commentaires. Vous pouvez le débloquer dans Personnes bloquées.';

  @override
  String get communityBlockedDone => 'Bloqué.';

  @override
  String get communityBlockFailed =>
      'Impossible de bloquer. Veuillez réessayer.';

  @override
  String get communityBlockedTitle => 'Personnes bloquées';

  @override
  String get communityBlockedEmpty => 'Vous n’avez bloqué personne.';

  @override
  String get communityUnblock => 'Débloquer';

  @override
  String get communityBlockedButton => 'Bloqués';

  @override
  String get communityWarnSelfHarmTitle => 'Vous n’êtes pas seul';

  @override
  String get communityWarnSelfHarmBody =>
      'Si vous pensez à vous faire du mal, parlez à quelqu’un de confiance ou contactez dès maintenant une ligne d’aide locale ou les urgences. Vous pouvez quand même publier si vous le souhaitez.';

  @override
  String get communityWarnMedicalTitle => 'Demandez à votre médecin';

  @override
  String get communityWarnMedicalBody =>
      'Arrêter ou changer des médicaments sur le conseil de quelqu’un peut être dangereux. Suggérez plutôt d’en parler à un médecin ou pharmacien. Publier quand même ?';

  @override
  String get communityPostAnyway => 'Publier quand même';

  @override
  String get communityGoBack => 'Retour';

  @override
  String get communityModerationButton => 'Modération';

  @override
  String get communityModerationTitle => 'Signalements';

  @override
  String get communityModerationEmpty => 'Aucun signalement. Tout va bien.';

  @override
  String communityReportsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n signalements',
      one: '1 signalement',
      zero: '0 signalement',
    );
    return '$_temp0';
  }

  @override
  String get communityHidePost => 'Masquer la publication';

  @override
  String get communityUnhidePost => 'Réafficher';

  @override
  String get communityDismissReports => 'Ignorer les signalements';

  @override
  String get communityHiddenChip => 'Masquée';

  @override
  String get communityAlreadyRemoved => 'Déjà supprimé.';

  @override
  String get communityModerationFailed =>
      'Action impossible. Veuillez réessayer.';

  @override
  String get communityReportedPost => 'Publication signalée';

  @override
  String get communityReportedComment => 'Commentaire signalé';

  @override
  String get appErrorNetwork =>
      'Pas de connexion internet. Vérifiez-la et réessayez.';

  @override
  String get appErrorPermission =>
      'Vous n’y avez pas accès. Si quelque chose a changé, revenez en arrière et reconnectez-vous.';

  @override
  String get appErrorNotFound =>
      'Impossible de trouver cet élément. Il a peut-être été supprimé.';

  @override
  String get appErrorValidation =>
      'Quelque chose ne va pas. Vérifiez et réessayez.';

  @override
  String get appErrorServer =>
      'Un problème est survenu de notre côté. Réessayez dans un instant.';

  @override
  String get appErrorUnknown => 'Une erreur est survenue. Veuillez réessayer.';

  @override
  String get appErrorSessionExpired =>
      'Votre session a expiré. Veuillez vous reconnecter.';

  @override
  String get appErrorRetry => 'Réessayer';

  @override
  String get offlineBannerText =>
      'Hors ligne : les modifications seront synchronisées au retour de la connexion.';

  @override
  String get offlineBackOnline => 'De nouveau en ligne';

  @override
  String get savedQueuedNotice =>
      'Enregistré sur ce téléphone. Synchronisation dès le retour de la connexion.';

  @override
  String get appErrorSignInAgain => 'Se reconnecter';

  @override
  String get queuedWriteRejected =>
      'Une modification faite hors connexion n\'a pas pu être enregistrée.';

  @override
  String get accessLostNotice =>
      'Vous n\'avez plus accès à ce profil. Votre propre profil est affiché.';

  @override
  String get alarmScreenTitle => 'C’est l’heure de votre médicament';

  @override
  String alarmHiddenItem(int number) {
    return 'Médicament $number';
  }

  @override
  String get alarmActionFailed =>
      'Enregistrement impossible. Veuillez réessayer.';

  @override
  String get alarmOpenApp => 'Ouvrir l’application';

  @override
  String get alarmStyleSection => 'Comment sonnent les rappels';

  @override
  String get alarmStyleAlarm => 'Alarme';

  @override
  String get alarmStyleAlarmDesc =>
      'Sonne comme une alarme pendant 2 minutes au plus et peut s’ouvrir sur l’écran verrouillé.';

  @override
  String get alarmStyleNotify => 'Notification seulement';

  @override
  String get alarmStyleNotifyDesc =>
      'Un son et une notification, comme les autres applications.';

  @override
  String get alarmStylePhoneOnly =>
      'Ce choix s’applique à ce téléphone et est enregistré aussitôt.';

  @override
  String get alarmTestButton => 'Envoyer un test';

  @override
  String get alarmTestSent =>
      'Le test arrive dans 10 secondes. Verrouillez le téléphone pour le voir ainsi.';

  @override
  String get alarmTestNotAllowed =>
      'Les notifications sont désactivées, rien ne peut sonner. Autorisez-les dans les réglages du téléphone.';

  @override
  String get alarmTestFailed =>
      'Le test n’a pas pu être programmé. Veuillez réessayer.';

  @override
  String get alarmTestName => 'Rappel de test';

  @override
  String get notifChannelDosePlain => 'Notifications de prise';

  @override
  String get sharedAlarmsTitle => 'Rappels des personnes que vous aidez';

  @override
  String get sharedAlarmsBody =>
      'Vos profils vous rappellent toujours. Activez un profil partagé pour recevoir aussi ses rappels sur ce téléphone.';

  @override
  String get reminderGenericTitle => 'Rappel de médicament';

  @override
  String get reminderGenericBody =>
      'C\'est l\'heure de prendre votre médicament';

  @override
  String get apptNotifBodyHidden => 'Vous avez un rendez-vous à venir';

  @override
  String get notifPrivacyTitle => 'Masquer les détails sur l\'écran verrouillé';

  @override
  String get notifPrivacyBody =>
      'Les rappels affichent « Rappel de médicament » au lieu du nom du médicament ou du médecin.';

  @override
  String get dailyLimitReached =>
      'Vous avez atteint la limite d\'aujourd\'hui pour cette action. Réessayez demain.';

  @override
  String get streaksTitle => 'Séries et statistiques';

  @override
  String get streaksShareTooltip => 'Partager';

  @override
  String streaksBannerKeepUp(String name) {
    return '🔥 Continuez comme ça, $name !';
  }

  @override
  String get streaksBannerKeepUpNoName => '🔥 Continuez comme ça !';

  @override
  String get streaksBannerKeepUpBody =>
      'Vous construisez une bonne routine de traitement.';

  @override
  String streaksBannerStart(String name) {
    return 'Chaque prise compte, $name';
  }

  @override
  String get streaksBannerStartNoName => 'Chaque prise compte';

  @override
  String get streaksBannerStartBody =>
      'Prenez votre prochaine dose à l\'heure pour commencer une nouvelle série.';

  @override
  String get streaksCurrent => 'Série actuelle';

  @override
  String streaksDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '$count jour',
    );
    return '$_temp0';
  }

  @override
  String streaksGoal(int days) {
    return 'Objectif : $days jours';
  }

  @override
  String streaksMoreToGoal(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Encore $days jours pour atteindre votre objectif ! 🎉',
      one: 'Encore 1 jour pour atteindre votre objectif ! 🎉',
    );
    return '$_temp0';
  }

  @override
  String get streaksGoalReached => 'Objectif atteint — gardez la série ! 🎉';

  @override
  String get streaksBest => 'Meilleure série';

  @override
  String get streaksBestFooter => 'Votre record 🏆';

  @override
  String get streaksNoStreakYet => 'Pas encore de série';

  @override
  String get streaksThisMonth => 'Ce mois-ci';

  @override
  String get streaksAdherenceRate => 'Taux d\'observance';

  @override
  String get streaksTrendTitle => 'Tendance d\'observance';

  @override
  String get streaksRange30 => '30 j';

  @override
  String get streaksRange90 => '90 j';

  @override
  String get streaksTrendNoData => 'Aucune donnée de tendance';

  @override
  String streaksTarget(int percent) {
    return 'Objectif $percent %';
  }

  @override
  String streaksTrendSemantics(int percent) {
    return 'Graphique de tendance d\'observance, dernière valeur $percent %';
  }

  @override
  String get streaksAchievements => 'Réussites';

  @override
  String get streaksAchievementsEmpty =>
      'Continuez pour débloquer des réussites';

  @override
  String streaksAchStreakTitle(int days) {
    return 'Série de $days jours';
  }

  @override
  String get streaksAchStreak3Sub => 'Vous prenez de l\'élan — continuez !';

  @override
  String get streaksAchStreak7Sub =>
      'Une semaine entière de prises à l\'heure !';

  @override
  String get streaksAchStreak14Sub => 'Deux semaines de suite — continuez !';

  @override
  String get streaksAchStreak30Sub =>
      'Un mois entier de régularité — bravo ! 🔥';

  @override
  String get streaksAchPerfectWeekTitle => 'Semaine parfaite';

  @override
  String get streaksAchPerfectWeekSub => '7 jours sans aucune dose manquée 🌟';

  @override
  String get streaksAchConsistencyTitle => 'Champion de la régularité';

  @override
  String get streaksAchConsistencySub =>
      '30 doses prises — vous prenez une habitude !';

  @override
  String get streaksAchFirstStepsTitle => 'Premiers pas';

  @override
  String get streaksAchFirstStepsSub =>
      'Vous avez commencé votre suivi de traitement 💊';

  @override
  String get streaksNoProfile => 'Aucun profil n\'est sélectionné.';

  @override
  String streaksShareText(String current, String best, int percent) {
    return '🔥 Ma série MedRemind : $current d\'affilée. Record : $best. Ce mois-ci : $percent % des doses prises.';
  }

  @override
  String get streaksShareFailed =>
      'Impossible d\'ouvrir le partage. Réessayez.';

  @override
  String get vitalsChartTitleBp => 'Évolution de la tension artérielle';

  @override
  String get vitalsChartTitleGlucose => 'Évolution de la glycémie';

  @override
  String get vitalsChartTitleWeight => 'Évolution du poids';

  @override
  String get vitalsChartTitleHr => 'Évolution de la fréquence cardiaque';

  @override
  String get vitalsChartSeriesBp => 'Systolique / Diastolique';

  @override
  String get vitalsChartSeriesGlucose => 'Glycémie';

  @override
  String get vitalsChartSeriesWeight => 'Poids';

  @override
  String get vitalsChartSeriesHr => 'Fréquence cardiaque';

  @override
  String get vitalsChartSystolic => 'Systolique';

  @override
  String get vitalsChartDiastolic => 'Diastolique';

  @override
  String get vitalsChartRefBp => 'Cible <120/80';

  @override
  String get vitalsChartRefGlucose => 'Référence 70–140';

  @override
  String get vitalsChartRefHr => 'Au repos 60–100';

  @override
  String vitalsChartRange(int days) {
    return '$days j';
  }

  @override
  String vitalsChartAvg(String value) {
    return 'MOY. $value';
  }

  @override
  String get vitalsChartNoReadings => 'Aucune mesure sur cette période.';

  @override
  String get vitalsChartTapHint => 'Touchez un point pour voir chaque mesure';

  @override
  String get vitalsChartLatest => 'Dernière mesure';

  @override
  String get vitalsChartNoLatest => 'Aucune mesure récente.';

  @override
  String vitalsChartPulse(String value) {
    return 'Pouls $value bpm';
  }

  @override
  String vitalsChartToday(String time) {
    return 'Aujourd\'hui, $time';
  }

  @override
  String get vitalsChartStatusNormal => 'Normal';

  @override
  String get vitalsChartStatusElevated => 'Élevée';

  @override
  String get vitalsChartStatusReview => 'À vérifier';

  @override
  String get vitalsChartStatusRecorded => 'Enregistré';

  @override
  String get vitalsChartTrendNotEnough =>
      'Ajoutez des mesures pour voir une tendance.';

  @override
  String get vitalsChartTrendNotEnoughDetail =>
      'Continuez à enregistrer des mesures pour voir leur évolution.';

  @override
  String vitalsChartTrendStable(int days) {
    return 'Stable sur les $days derniers jours';
  }

  @override
  String vitalsChartTrendUp(String metric, int days) {
    return '$metric en hausse sur les $days derniers jours';
  }

  @override
  String vitalsChartTrendDown(String metric, int days) {
    return '$metric en baisse sur les $days derniers jours';
  }

  @override
  String get vitalsChartMetricBp => 'Tension artérielle';

  @override
  String get vitalsChartMetricGlucose => 'Glycémie';

  @override
  String get vitalsChartMetricWeight => 'Poids';

  @override
  String get vitalsChartMetricHr => 'Fréquence cardiaque';

  @override
  String get vitalsChartDetailInRange =>
      'Votre dernière mesure est dans la plage de référence du graphique.';

  @override
  String get vitalsChartDetailOutRange =>
      'Votre dernière mesure est hors de la plage de référence du graphique. Si cela vous inquiète, parlez-en à votre médecin.';

  @override
  String get vitalsChartDetailNoRange =>
      'Continuez à enregistrer régulièrement pour voir les changements à long terme.';

  @override
  String get vitalsChartLogNew => 'Enregistrer une mesure';

  @override
  String get vitalsChartBack => 'Retour aux constantes';

  @override
  String get vitalsChartSaved => 'Mesure enregistrée ✓';

  @override
  String vitalsChartSemantics(String title, String value, String unit) {
    return '$title, dernière valeur $value $unit';
  }

  @override
  String get vitalsListTitle => 'Liste des constantes';

  @override
  String get vitalsListProfile => 'Profil';

  @override
  String vitalsListTracked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mesures suivies',
      one: '1 mesure suivie',
    );
    return '$_temp0';
  }

  @override
  String get vitalsListNoneLogged => 'Aucune constante enregistrée';

  @override
  String vitalsListLastUpdated(String when) {
    return 'Dernière mise à jour : $when';
  }

  @override
  String vitalsWhenToday(String time) {
    return 'aujourd\'hui, $time';
  }

  @override
  String vitalsWhenYesterday(String time) {
    return 'hier, $time';
  }

  @override
  String vitalsCardYesterday(String time) {
    return 'Hier, $time';
  }

  @override
  String get vitalsListHint => 'Touchez une carte pour voir l\'historique';

  @override
  String get vitalsDetailBp => 'Cible : <120/80';

  @override
  String get vitalsDetailGlucose => 'Référence : 70–140 mg/dL';

  @override
  String get vitalsDetailHr => 'Au repos : 60–100 bpm';

  @override
  String get vitalsDetailFirst => 'Première mesure';

  @override
  String get vitalsDetailNoChange =>
      'Aucun changement depuis la dernière mesure';

  @override
  String vitalsDetailChange(String change) {
    return '$change kg depuis la dernière mesure';
  }

  @override
  String get vitalsNameBp => 'Tension artérielle';

  @override
  String get vitalsNameGlucose => 'Glycémie';

  @override
  String get vitalsNameWeight => 'Poids';

  @override
  String get vitalsNameHr => 'Fréquence cardiaque';

  @override
  String get vitalsAddTitle => 'Enregistrer des constantes';

  @override
  String get vitalsAddType => 'Type de constante';

  @override
  String get vitalsAddValuesBp => 'Valeurs de tension artérielle';

  @override
  String vitalsAddValue(String name) {
    return 'Valeur : $name';
  }

  @override
  String vitalsAddTarget(String target) {
    return 'Cible : $target';
  }

  @override
  String get vitalsAddSystolic => 'Systolique (haut)';

  @override
  String get vitalsAddDiastolic => 'Diastolique (bas)';

  @override
  String get vitalsAddPulse => 'Pouls au même moment';

  @override
  String get vitalsAddWhen => 'Quand';

  @override
  String get vitalsAddTime => 'Heure de la mesure';

  @override
  String get vitalsAddChange => 'Modifier';

  @override
  String get vitalsAddTimeNote =>
      'Commence à l\'heure actuelle de votre téléphone';

  @override
  String get vitalsAddTip =>
      'Mesurez à peu près à la même heure chaque jour pour pouvoir comparer vos mesures.';

  @override
  String get vitalsAddTipBp =>
      'Pour la tension, asseyez-vous et reposez-vous environ 5 minutes avant de mesurer.';

  @override
  String get vitalsAddSave => 'Enregistrer';

  @override
  String get schedTitle => 'Planning';

  @override
  String get schedSave => 'Enregistrer';

  @override
  String get schedTypeTitle => 'Type de planning';

  @override
  String get schedTypeDaily => 'Quotidien';

  @override
  String get schedTypeWeekdays => 'Jours précis';

  @override
  String get schedTypeCyclical => 'Cyclique (jours avec et sans prise)';

  @override
  String get schedTypePrn => 'Si besoin (PRN)';

  @override
  String get schedTypeTaper => 'Diminution progressive';

  @override
  String get schedDescDaily => 'Tous les jours à heures fixes';

  @override
  String get schedDescWeekdays => 'Certains jours de la semaine';

  @override
  String get schedDescCyclical =>
      'Quelques jours avec, puis quelques jours sans';

  @override
  String get schedDescPrn => 'À prendre seulement si besoin';

  @override
  String get schedDescTaper => 'Diminuer la dose progressivement';

  @override
  String get schedTimes => 'Heures';

  @override
  String get schedAddTime => 'Ajouter une heure';

  @override
  String get schedNoTimes =>
      'Aucune heure ajoutée. Touchez « Ajouter une heure » pour en ajouter une.';

  @override
  String get schedPickTimeHelp => 'Choisissez l\'heure de la prise';

  @override
  String get schedDaysOfWeek => 'Jours de la semaine';

  @override
  String get schedCycleTitle => 'Réglages du cycle';

  @override
  String get schedDaysOn => 'Jours avec prise';

  @override
  String get schedDaysOff => 'Jours sans prise';

  @override
  String get schedCycleStart => 'Début du cycle';

  @override
  String schedExample(String value) {
    return 'ex. : $value';
  }

  @override
  String get schedPrnBody =>
      'Ce médicament se prend seulement si besoin, aucune heure n\'est donc nécessaire. Ajoutez les consignes dans les détails du médicament.';

  @override
  String get schedTaperTitle => 'Étapes de la diminution';

  @override
  String get schedAddStep => 'Ajouter une étape';

  @override
  String get schedNoSteps =>
      'Aucune étape. Ajoutez des étapes pour diminuer la dose progressivement.';

  @override
  String schedStepN(int n) {
    return 'Étape $n';
  }

  @override
  String get schedStepDays => 'Jours';

  @override
  String get schedStepDose => 'Quantité par prise';

  @override
  String get schedAddStepTime => '+ Heure';

  @override
  String schedDeleteStep(int n) {
    return 'Supprimer l\'étape $n';
  }

  @override
  String get schedMealTitle => 'Rapport aux repas';

  @override
  String get schedMealBefore => 'Avant le repas';

  @override
  String get schedMealAfter => 'Après le repas';

  @override
  String get schedMealWith => 'Pendant le repas';

  @override
  String get schedMealNone => 'Aucun rapport précis';

  @override
  String get schedDuration => 'Durée';

  @override
  String get schedStartDate => 'Date de début';

  @override
  String get schedEndDate => 'Date de fin (facultatif)';

  @override
  String get schedSelectDate => 'Choisissez une date';

  @override
  String get schedClearDate => 'Effacer la date';

  @override
  String get schedErrNeedTime => 'Ajoutez au moins une heure de prise.';

  @override
  String get schedErrNeedDay => 'Choisissez au moins un jour de la semaine.';

  @override
  String get schedErrNeedCycle =>
      'Indiquez les jours avec prise, les jours sans prise et le début du cycle.';

  @override
  String get schedErrCycleNotPositive =>
      'Les jours avec et sans prise doivent être supérieurs à zéro.';

  @override
  String get schedErrNeedStep => 'Ajoutez au moins une étape.';

  @override
  String get schedErrStepDays => 'Chaque étape doit durer plus de zéro jour.';

  @override
  String get schedErrStepDose =>
      'Chaque étape doit avoir une dose supérieure à zéro.';

  @override
  String get schedErrStepTime => 'Chaque étape doit avoir au moins une heure.';

  @override
  String get schedErrEndBeforeStart =>
      'La date de fin ne peut pas précéder la date de début.';

  @override
  String get schedErrInvalid => 'Ce planning n\'est pas valide.';

  @override
  String get medFormEditTitle => 'Modifier le médicament';

  @override
  String get medFormSave => 'Enregistrer';

  @override
  String get medFormDrug => 'Médicament';

  @override
  String get medFormDrugName => 'Nom du médicament *';

  @override
  String get medFormStrength => 'Dosage';

  @override
  String get medFormForm => 'Forme';

  @override
  String get medFormDose => 'Dose';

  @override
  String get medFormAmount => 'Quantité';

  @override
  String get medFormUnit => 'Unité';

  @override
  String get medFormInstructions => 'Consignes';

  @override
  String get medFormDirections => 'Mode d\'emploi';

  @override
  String get medFormDirectionsHint =>
      'ex. : À prendre pendant le repas, deux fois par jour';

  @override
  String get medFormExampleForm => 'Comprimé';

  @override
  String get medFormExampleUnit => 'comprimé';

  @override
  String get medFormSetSchedule => 'Touchez pour définir le planning';

  @override
  String get medFormSearchTooltip =>
      'Rechercher dans le catalogue de médicaments';

  @override
  String get medFormSourceSearch => 'Du catalogue de médicaments';

  @override
  String get medFormSourceScan => 'D\'un scan d\'étiquette';

  @override
  String get medFormNameRequired => 'Saisissez le nom du médicament.';

  @override
  String get medFormScheduleRequired =>
      'Définissez un planning avant d\'enregistrer.';

  @override
  String get medFormAmountInvalid =>
      'Saisissez la quantité sous forme de nombre, par exemple 1 ou 0,5.';

  @override
  String get medFormSaved => 'Médicament enregistré.';

  @override
  String get medFormUpdated => 'Médicament mis à jour.';

  @override
  String get medFormNotFound => 'Ce médicament est introuvable.';

  @override
  String get medFormEditNote =>
      'Pour changer de médicament, arrêtez celui-ci et ajoutez-en un nouveau.';

  @override
  String schedSumCycle(int on, int off) {
    return '$on jours avec prise, $off sans prise';
  }

  @override
  String schedSumTaper(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count étapes',
      one: '1 étape',
    );
    return '$_temp0';
  }

  @override
  String get medSearchTitle => 'Rechercher un médicament';

  @override
  String get medSearchStart => 'Commencez à saisir le nom d\'un médicament';

  @override
  String get medSearchTryOther =>
      'Essayez un autre nom ou une autre orthographe';

  @override
  String get warnTitleInteraction => 'Avertissement d\'interaction';

  @override
  String get warnTitleDuplicate => 'Déjà ajouté';

  @override
  String get warnCardInteraction => 'Interaction médicamenteuse possible';

  @override
  String get warnCardDuplicate => 'Ce médicament est déjà dans votre liste';

  @override
  String get warnSeverityModerate => 'Interaction modérée';

  @override
  String get warnSeveritySevere => 'Interaction grave';

  @override
  String warnExplainInteraction(String drug, String others) {
    return '$drug peut interagir avec $others. Les prendre ensemble pourrait provoquer des effets indésirables inattendus.';
  }

  @override
  String warnExplainDuplicate(String drug) {
    return '$drug figure déjà dans ce profil. L\'ajouter à nouveau pourrait conduire à le prendre deux fois.';
  }

  @override
  String get warnDisclaimer =>
      'Ceci n\'est pas un avis médical, et cette vérification ne couvre que certaines interactions connues : l\'absence d\'avertissement ne signifie pas l\'absence de risque. Demandez conseil à votre médecin ou pharmacien avant de modifier votre traitement.';

  @override
  String get warnProceed => 'J\'ai compris, continuer quand même';

  @override
  String get warnProceedDuplicate => 'L\'ajouter quand même';

  @override
  String get warnGoBack => 'Retour';

  @override
  String get medDetActive => 'Actif';

  @override
  String get medDetArchived => 'Archivé';

  @override
  String get medDetEdit => 'Modifier';

  @override
  String get medDetSecMedicine => 'Médicament';

  @override
  String get medDetSecSchedule => 'Horaire';

  @override
  String get medDetSecSafety => 'Sécurité';

  @override
  String get medDetName => 'Nom';

  @override
  String get medDetStrength => 'Dosage';

  @override
  String get medDetForm => 'Forme';

  @override
  String get medDetDose => 'Dose';

  @override
  String get medDetInstructions => 'Instructions';

  @override
  String get medDetSource => 'Ajouté via';

  @override
  String get medDetType => 'Type';

  @override
  String get medDetSummary => 'Résumé';

  @override
  String get medDetMeal => 'Repas';

  @override
  String get medDetStarts => 'Début';

  @override
  String get medDetEnds => 'Fin';

  @override
  String get medDetNextDose => 'Prochaine dose';

  @override
  String medDetNextToday(String time) {
    return 'Aujourd\'hui $time';
  }

  @override
  String get medDetNextPrn => 'À prendre seulement si nécessaire';

  @override
  String get medDetNextNone => 'Aucune dose dans les 5 prochaines semaines';

  @override
  String get medDetSafetyAllergyTitle => 'Allergie enregistrée';

  @override
  String medDetSafetyAllergyBody(String name, String allergens) {
    return '$name correspond à une allergie enregistrée : $allergens.';
  }

  @override
  String get medDetSafetyInteractionTitle => 'Interaction possible';

  @override
  String medDetSafetyInteractionBody(String name, String others) {
    return '$name peut interagir avec : $others.';
  }

  @override
  String get medDetSafetyLowTitle => 'Stock bas';

  @override
  String get medDetSafetyLowBody => 'Le stock diminue. Pensez à le renouveler.';

  @override
  String get medDetSafetyNone =>
      'Aucune allergie, interaction ou stock bas trouvé.';

  @override
  String get medDetSafetyFailedTitle => 'Vérification de sécurité indisponible';

  @override
  String get medDetSafetyFailedBody =>
      'Impossible de lire les allergies et les autres médicaments. Vérifiez votre connexion et réessayez.';

  @override
  String get medDetNotFoundTitle => 'Médicament introuvable';

  @override
  String get medDetNotFoundBody =>
      'Ce médicament a peut-être été supprimé, ou vous n\'y avez pas accès.';

  @override
  String get inventoryDecrease => 'Diminuer la quantité';

  @override
  String get inventoryIncrease => 'Augmenter la quantité';

  @override
  String get inventoryCountField => 'Quantité disponible';

  @override
  String get inventoryReasonLabel => 'Pourquoi la modifiez-vous ?';

  @override
  String get inventoryReasonRefill => 'Réapprovisionné';

  @override
  String get inventoryReasonCorrection => 'Quantité corrigée';

  @override
  String get inventoryReasonLost => 'Perdu ou abîmé';

  @override
  String inventoryEnoughFor(String days) {
    return 'Suffisant pour $days';
  }

  @override
  String get inventoryNoEstimate =>
      'Impossible de calculer les jours restants : l\'usage quotidien est inconnu.';

  @override
  String get refillTitle => 'Détail de l\'alerte de réapprovisionnement';

  @override
  String refillUnitsRemaining(String unit) {
    return '$unit restant(e)s';
  }

  @override
  String get refillRunsOut => 'Fin estimée le';

  @override
  String get refillRunOutUnknown =>
      'Impossible à calculer : l\'usage quotidien est inconnu';

  @override
  String get refillStatusLow => 'Le stock diminue';

  @override
  String get refillStatusOk => 'Stock disponible';

  @override
  String get refillYourPharmacy => 'Votre pharmacie';

  @override
  String get refillMarkRefilled => 'Marquer comme renouvelé';

  @override
  String get refillCallPharmacy => 'Appeler la pharmacie';

  @override
  String get pharmacyTitle => 'Détails de la pharmacie';

  @override
  String get pharmacyOpenNowBadge => 'OUVERTE';

  @override
  String get pharmacyClosedBadge => 'FERMÉE';

  @override
  String pharmacyOpenUntil(String time) {
    return 'Ouverte jusqu\'à $time';
  }

  @override
  String get pharmacyOpenNowText => 'Ouverte maintenant';

  @override
  String get pharmacyClosedText => 'Fermée';

  @override
  String get pharmacyContact => 'Contact';

  @override
  String get pharmacyPrimary => 'Pharmacie principale';

  @override
  String get pharmacyCall => 'Appeler';

  @override
  String get pharmacyDirections => 'Itinéraire';

  @override
  String get pharmacyLinkedTitle => 'Médicaments associés';

  @override
  String pharmacyLinkedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count médicaments',
      one: '1 médicament',
    );
    return '$_temp0';
  }

  @override
  String get pharmacyNoneLinked => 'Aucun médicament associé';

  @override
  String pharmacyLowIn(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '1 jour',
    );
    return '$name doit être renouvelé dans $_temp0.';
  }

  @override
  String pharmacyLowNow(String name) {
    return '$name est presque épuisé.';
  }

  @override
  String get pharmacyHoursTitle => 'Horaires d\'ouverture';

  @override
  String get pharmacyEditDetails => 'Modifier les détails de la pharmacie';

  @override
  String get pharmacyAddAnother => 'Ajouter une autre pharmacie';

  @override
  String get pharmacyFormEditTitle => 'Modifier la pharmacie';

  @override
  String get pharmacyFormSectionDetails => 'Détails de la pharmacie';

  @override
  String get pharmacyFormName => 'Nom de la pharmacie';

  @override
  String get pharmacyFormNameHint => 'p. ex. Pharmacie du Centre';

  @override
  String get pharmacyFormPhone => 'Numéro de téléphone';

  @override
  String get pharmacyFormPhoneHint => 'p. ex. +33 6 12 34 56 78';

  @override
  String get pharmacyFormAddress => 'Adresse (facultative)';

  @override
  String get pharmacyFormAddressHint => 'Rue, ville';

  @override
  String get pharmacyFormErrNameEmpty => 'Saisissez le nom de la pharmacie';

  @override
  String get pharmacyFormErrNameShort => 'Le nom est trop court';

  @override
  String get pharmacyFormErrPhoneEmpty => 'Saisissez un numéro de téléphone';

  @override
  String get pharmacyFormErrPhoneShort =>
      'Saisissez un numéro valide (au moins 7 chiffres)';

  @override
  String get pharmacyFormPrimary => 'Pharmacie principale';

  @override
  String get pharmacyFormPrimaryHelp =>
      'Affichée en premier et utilisée pour les médicaments non associés à une autre pharmacie.';

  @override
  String get pharmacyFormPrimaryLocked =>
      'C\'est la pharmacie principale. Pour la changer, rendez une autre pharmacie principale.';

  @override
  String get pharmacyFormLinkTitle => 'Médicaments fournis par cette pharmacie';

  @override
  String get pharmacyFormLinkHelp =>
      'Choisissez les médicaments que vous obtenez dans cette pharmacie.';

  @override
  String pharmacyFormSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sélectionnés',
      one: '1 sélectionné',
    );
    return '$_temp0';
  }

  @override
  String get pharmacyFormNoMedicines =>
      'Aucun médicament actif à associer pour le moment';

  @override
  String get pharmacyFormSharedNote =>
      'Les personnes qui peuvent voir ce profil voient aussi ces détails.';

  @override
  String get pharmacyFormSave => 'Enregistrer la pharmacie';

  @override
  String get pharmacyFormSaving => 'Enregistrement…';

  @override
  String get warnTitleAllergy => 'Avertissement d\'allergie';

  @override
  String get warnCardAllergy =>
      'Ce médicament correspond à une allergie enregistrée';

  @override
  String warnExplainAllergy(String drug, String allergens) {
    return '$drug correspond à une allergie enregistrée : $allergens. Le prendre pourrait provoquer une réaction allergique.';
  }

  @override
  String get warnDisclaimerAllergy =>
      'Cette vérification compare seulement les noms. Elle ne connaît pas les médicaments apparentés : l\'absence d\'avertissement ne signifie pas l\'absence de risque. Demandez à votre médecin ou pharmacien.';

  @override
  String addAllergyDuplicate(String name) {
    return '$name figure déjà dans votre liste d\'allergies.';
  }

  @override
  String get sideEffectsMedicineUnknown => 'Médicament associé introuvable';

  @override
  String get sideEffectsDelete => 'Supprimer l\'entrée';

  @override
  String sideEffectsDeleteTitle(String symptom) {
    return 'Supprimer $symptom ?';
  }

  @override
  String get sideEffectsDeleteBody =>
      'Elle est retirée des effets indésirables de ce profil et ne figurera pas dans les rapports faits ensuite.';

  @override
  String get sideEffectsDeleteConfirm => 'Supprimer';

  @override
  String get sideEffectsDeleted => 'Entrée supprimée';

  @override
  String get sideEffectsEditNote => 'Modifier la note';

  @override
  String get sideEffectsNoteHint => 'Ajoutez une note (facultatif)';

  @override
  String get sideEffectsSaveNote => 'Enregistrer la note';

  @override
  String get sideEffectsNoteSaved => 'Note enregistrée';

  @override
  String get addSymptomMedsLoadFailed =>
      'Impossible de charger vos médicaments. Vérifiez votre connexion et réessayez.';

  @override
  String doctorsCall(String name) {
    return 'Appeler $name';
  }

  @override
  String get doctorsAppointmentsUnknown =>
      'Ouvrez la liste pour voir vos rendez-vous';

  @override
  String get apptRemindersOff =>
      'Rendez-vous enregistré, mais les notifications sont désactivées sur ce téléphone : ses rappels ne sonneront pas. Activez-les dans les réglages du téléphone.';

  @override
  String get apptRemindersFailed =>
      'Rendez-vous enregistré, mais ses rappels n\'ont pas pu être programmés sur ce téléphone.';

  @override
  String get apptRemindersPassed =>
      'Rendez-vous enregistré. Les heures de rappel choisies sont déjà passées : aucun rappel n\'a été programmé.';

  @override
  String get notesDeleteFailed =>
      'Impossible de supprimer. Vérifiez votre connexion et réessayez.';

  @override
  String get profilesTitle => 'Profils';

  @override
  String profilesManagedTitle(int count) {
    return 'Profils gérés ($count)';
  }

  @override
  String get profilesHint =>
      'Touchez un profil pour y passer et gérer ses médicaments.';

  @override
  String get profilesEmptyTitle => 'Aucun profil pour l\'instant';

  @override
  String get profilesEmptyMessage => 'Vos profils apparaîtront ici.';

  @override
  String get profilesActive => 'Actif';

  @override
  String profilesMedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count médicaments actifs',
      one: '1 médicament actif',
    );
    return '$_temp0';
  }

  @override
  String profilesPermissionsFor(String name) {
    return 'Autorisations de $name';
  }

  @override
  String get profilesAddInvite => 'Ajouter / inviter un proche';

  @override
  String get profilesAccessNote =>
      'Ce que chaque personne peut voir ou modifier dépend des autorisations que vous lui donnez. Ouvrez Autorisations sur un profil pour les vérifier.';

  @override
  String get relSelf => 'Moi';

  @override
  String get relMember => 'Proche';

  @override
  String get relMother => 'Mère';

  @override
  String get relFather => 'Père';

  @override
  String get relSon => 'Fils';

  @override
  String get relDaughter => 'Fille';

  @override
  String get relOther => 'Autre';

  @override
  String obStepOf(int step, int total) {
    return 'Étape $step sur $total';
  }

  @override
  String get obSkip => 'Passer';

  @override
  String get hpTitle => 'Votre profil de santé';

  @override
  String get hpSubtitle =>
      'Facultatif. Les allergies ajoutées ici sont vérifiées quand vous ajoutez un médicament.';

  @override
  String get hpCommonConditions => 'Affections courantes';

  @override
  String get hpKnownAllergies => 'Allergies connues';

  @override
  String get hpAddOther => 'Ajouter une autre affection';

  @override
  String get hpAddConditionTitle => 'Ajouter une affection';

  @override
  String get hpConditionName => 'Nom de l\'affection';

  @override
  String get hpConditionHint => 'p. ex., Arthrite';

  @override
  String get hpConditionEmpty => 'Saisissez le nom de l\'affection.';

  @override
  String get hpAllergyHint => 'Saisissez une allergie (p. ex., Pénicilline)';

  @override
  String get hpAddAllergy => 'Ajouter l\'allergie';

  @override
  String hpRemoveAllergy(String name) {
    return 'Retirer $name';
  }

  @override
  String hpAllergyDuplicate(String name) {
    return '$name est déjà dans votre liste.';
  }

  @override
  String get hpAllergyEmpty => 'Saisissez d\'abord le nom d\'une allergie.';

  @override
  String get hpAllergyNote =>
      'Vous pourrez préciser le type, la gravité et la réaction plus tard dans l\'écran Allergies.';

  @override
  String get hpContinue => 'Continuer';

  @override
  String get hpSaving => 'Enregistrement...';

  @override
  String get hpRetry => 'Réessayer';

  @override
  String get hpLoadFailed =>
      'Impossible de charger vos informations de santé. Vérifiez votre connexion et réessayez.';

  @override
  String get hpSaveFailed =>
      'Impossible d\'enregistrer votre profil de santé. Vérifiez votre connexion et réessayez.';

  @override
  String get hpNoProfile => 'Aucun profil n\'a été trouvé pour votre compte.';

  @override
  String get hpCondDiabetes => 'Diabète';

  @override
  String get hpCondHypertension => 'Hypertension';

  @override
  String get hpCondHeartDisease => 'Maladie cardiaque';

  @override
  String get hpCondThyroid => 'Thyroïde';

  @override
  String get hpCondAsthma => 'Asthme';

  @override
  String get hpCondDepression => 'Dépression';

  @override
  String get nsTitle => 'Restez à l\'heure';

  @override
  String get nsSubtitle =>
      'Autorisez les notifications pour que MedRemind vous rappelle vos prises et rendez-vous.';

  @override
  String get nsBenefitDose => 'Rappels de dose aux heures prévues';

  @override
  String get nsBenefitAppointment => 'Rappels avant vos rendez-vous médicaux';

  @override
  String get nsBenefitRepeat => 'Rappels répétés si vous ne répondez pas';

  @override
  String get nsHint =>
      'Pas maintenant ? Vous pourrez autoriser les notifications plus tard dans les réglages du téléphone.';

  @override
  String get nsAllow => 'Autoriser les notifications';

  @override
  String get nsNotNow => 'Pas maintenant';

  @override
  String get nsDenied =>
      'Les notifications sont désactivées : vos rappels ne sonneront pas. Vous pourrez les activer plus tard dans les réglages du téléphone.';

  @override
  String get nsFailed =>
      'Impossible de demander l\'autorisation des notifications. Vous pourrez les autoriser plus tard dans les réglages du téléphone.';

  @override
  String get invTitle => 'Inviter un membre';

  @override
  String get invTypeSection => 'Qui ajoutez-vous ?';

  @override
  String get invTypeAdult => 'Inviter un adulte';

  @override
  String get invTypeAdultSub =>
      'Il utilise son propre compte et voit ce profil sur son téléphone';

  @override
  String get invTypeDependent => 'Créer un profil de personne à charge';

  @override
  String get invTypeDependentSub =>
      'Pour une personne dont vous vous occupez, comme un enfant. Vous gérez tout pour elle';

  @override
  String invSharing(String name) {
    return 'Partage : $name';
  }

  @override
  String invOnlyOwner(String name) {
    return 'Seul le propriétaire de $name peut y inviter des personnes.';
  }

  @override
  String get invNoProfile => 'Choisissez d\'abord un profil.';

  @override
  String get invAccessSection => 'Que peut-il faire ?';

  @override
  String get invViewer => 'Lecteur';

  @override
  String get invViewerSub =>
      'Peut voir les médicaments et les doses de ce profil. Ne peut rien modifier';

  @override
  String get invCaregiver => 'Aidant';

  @override
  String get invCaregiverSub =>
      'Peut aider à s\'occuper de ce profil, selon ce qui est autorisé ci-dessous';

  @override
  String get invPermEdit => 'Ajouter et modifier des médicaments';

  @override
  String get invPermLog => 'Enregistrer les doses prises ou sautées';

  @override
  String get invPermHealth =>
      'Voir les données de santé (constantes, symptômes, médecins)';

  @override
  String get invRelationship => 'Lien de parenté (facultatif)';

  @override
  String get invCreate => 'Créer un code d\'invitation';

  @override
  String get invCreating => 'Création...';

  @override
  String get invCodeTitle => 'Code d\'invitation';

  @override
  String invCodeNote(int days) {
    return 'Valable $days jours et pour une seule personne. Quiconque a ce code peut rejoindre tant qu\'il n\'est pas utilisé : ne le partagez qu\'avec la bonne personne.';
  }

  @override
  String get invCopy => 'Copier le code';

  @override
  String get invShare => 'Partager';

  @override
  String get invCopied => 'Code copié';

  @override
  String invShareText(String profile, String code) {
    return 'Rejoignez $profile sur MedRemind. Ouvrez MedRemind, allez dans Profils, choisissez \"Rejoindre avec un code\" et saisissez : $code';
  }

  @override
  String get invAnother => 'En créer un autre';

  @override
  String get invOpenSection => 'Invitations ouvertes';

  @override
  String invOpenItem(String role, String date) {
    return '$role · jusqu\'au $date';
  }

  @override
  String get invRevoke => 'Révoquer';

  @override
  String invRevokeCode(String code) {
    return 'Révoquer l\'invitation $code';
  }

  @override
  String get invRevokeTitle => 'Révoquer cette invitation ?';

  @override
  String get invRevokeBody =>
      'Le code ne fonctionne plus. Les personnes déjà inscrites gardent leur accès.';

  @override
  String get invRevoked => 'Invitation révoquée';

  @override
  String get invFailed =>
      'Impossible de créer l\'invitation. Vérifiez votre connexion et réessayez.';

  @override
  String get invRevokeFailed =>
      'Impossible de révoquer l\'invitation. Vérifiez votre connexion et réessayez.';

  @override
  String get invLoadFailed => 'Impossible de charger vos invitations ouvertes.';

  @override
  String get invDepName => 'Nom';

  @override
  String get invDepNameHint => 'p. ex., Sara';

  @override
  String get invDepNameEmpty => 'Saisissez un nom.';

  @override
  String get invDepNote =>
      'Une personne à charge n\'a pas de connexion. Vous voyez et gérez ses médicaments depuis votre compte.';

  @override
  String get invDepCreate => 'Créer le profil';

  @override
  String invDepCreated(String name) {
    return 'Le profil de $name a été créé';
  }

  @override
  String get invDepFailed =>
      'Impossible de créer le profil. Vérifiez votre connexion et réessayez.';

  @override
  String get profilesJoin => 'Rejoindre avec un code';

  @override
  String get profilesJoinSub => 'On vous a invité ? Saisissez son code';

  @override
  String get joinTitle => 'Rejoindre avec un code';

  @override
  String get joinHint => 'Saisissez le code d\'invitation reçu.';

  @override
  String get joinCodeLabel => 'Code d\'invitation';

  @override
  String get joinLookUp => 'Vérifier le code';

  @override
  String get joinChecking => 'Vérification...';

  @override
  String get joinBadCode =>
      'Ce code n\'est pas valide. Il comporte 12 lettres et chiffres.';

  @override
  String get joinNotFound =>
      'Aucune invitation trouvée pour ce code. Vérifiez-le et réessayez.';

  @override
  String get joinOwnInvite =>
      'C\'est votre propre invitation. Envoyez le code à la personne que vous souhaitez inviter.';

  @override
  String get joinUsed => 'Cette invitation a déjà été utilisée.';

  @override
  String get joinRevoked => 'Le propriétaire a annulé cette invitation.';

  @override
  String get joinExpired =>
      'Cette invitation a expiré. Demandez-en une nouvelle au propriétaire.';

  @override
  String get joinAlready => 'Vous avez déjà accès à ce profil.';

  @override
  String get joinLookupFailed =>
      'Impossible de vérifier le code. Vérifiez votre connexion et réessayez.';

  @override
  String joinFrom(String name, String profile) {
    return '$name vous a invité au profil de $profile';
  }

  @override
  String joinFromUnknown(String profile) {
    return 'Vous avez été invité au profil de $profile';
  }

  @override
  String get joinYouCan => 'Vous pourrez :';

  @override
  String get joinCanView => 'Voir les médicaments et les doses de ce profil';

  @override
  String get joinCannotChange => 'Vous ne pourrez rien modifier';

  @override
  String joinUntil(String date) {
    return 'Valable jusqu\'au $date';
  }

  @override
  String get joinAccept => 'Accepter et rejoindre';

  @override
  String get joinJoining => 'Inscription...';

  @override
  String get joinFailed =>
      'Impossible de rejoindre. L\'invitation vient peut-être d\'être utilisée ou le profil est complet. Réessayez ou demandez un nouveau code.';

  @override
  String joinDone(String profile) {
    return 'Vous avez rejoint le profil de $profile';
  }

  @override
  String get joinOpen => 'Ouvrir ce profil';

  @override
  String get joinDoneButton => 'Terminé';

  @override
  String get mpTitle => 'Autorisations';

  @override
  String mpSubtitle(String name) {
    return 'Personnes ayant accès à $name';
  }

  @override
  String mpEmpty(String name) {
    return 'Personne d\'autre n\'a encore accès à $name.';
  }

  @override
  String get mpEmptyHint => 'Invitez quelqu\'un à partager ce profil.';

  @override
  String get mpInvite => 'Inviter quelqu\'un';

  @override
  String get mpMemberFallback => 'Membre';

  @override
  String mpJoined(String date) {
    return 'A rejoint le $date';
  }

  @override
  String get mpReadOnly => 'Lecture seule';

  @override
  String mpOnlyOwner(String name) {
    return 'Seul le propriétaire de $name peut modifier qui a accès.';
  }

  @override
  String get mpLoadFailed =>
      'Impossible de charger les personnes ayant accès. Vérifiez votre connexion et réessayez.';

  @override
  String mpEditTitle(String name) {
    return 'Accès de $name';
  }

  @override
  String get mpSave => 'Enregistrer les modifications';

  @override
  String get mpSaving => 'Enregistrement...';

  @override
  String get mpSaved => 'Accès mis à jour';

  @override
  String get mpSaveFailed =>
      'Impossible d\'enregistrer les modifications. Vérifiez votre connexion et réessayez.';

  @override
  String get mpRemove => 'Retirer l\'accès';

  @override
  String mpRemoveTitle(String name) {
    return 'Retirer $name ?';
  }

  @override
  String mpRemoveBody(String name, String profile) {
    return '$name perdra immédiatement l\'accès à $profile. Ce qu\'il a enregistré reste dans le profil.';
  }

  @override
  String mpRemoved(String name) {
    return '$name n\'a plus accès';
  }

  @override
  String get mpRemoveFailed =>
      'Impossible de retirer l\'accès. Vérifiez votre connexion et réessayez.';

  @override
  String get leaveAction => 'Quitter le profil';

  @override
  String leaveTooltip(String name) {
    return 'Quitter $name';
  }

  @override
  String leaveTitle(String name) {
    return 'Quitter $name ?';
  }

  @override
  String leaveBody(String name) {
    return 'Vous perdrez l\'accès à $name immédiatement. Pour revenir, le propriétaire doit vous inviter à nouveau.';
  }

  @override
  String leaveDone(String name) {
    return 'Vous avez quitté $name';
  }

  @override
  String get leaveFailed =>
      'Impossible de quitter le profil. Vérifiez votre connexion et réessayez.';

  @override
  String get fsTitle => 'Connectez votre famille';

  @override
  String get fsSubtitle =>
      'Partagez vos médicaments avec un proche ou un aidant, ou rejoignez le profil de quelqu\'un d\'autre. Vous pourrez aussi le faire plus tard depuis Profils.';

  @override
  String get fsInviteTitle => 'Inviter un aidant ou un proche';

  @override
  String get fsInviteSub =>
      'Vous obtenez un code à leur donner. Ils le saisissent sur leur propre téléphone';

  @override
  String get fsFinish => 'Terminer la configuration';

  @override
  String communityAvatarOption(int n) {
    return 'Avatar $n';
  }

  @override
  String get communityRulesNote =>
      'Soyez bienveillant. Ne donnez ni ne demandez de conseil médical. Les publications peuvent être signalées et les modérateurs peuvent supprimer ce qui enfreint ces règles.';

  @override
  String get communityLoadMore => 'Charger plus';

  @override
  String get communityRefreshFailed =>
      'Actualisation impossible. Les publications déjà chargées sont affichées.';

  @override
  String get communityAllBlocked =>
      'Les publications ici viennent de personnes que vous avez bloquées.';

  @override
  String get communityPostUnconfirmed =>
      'Nous n’avons pas pu confirmer votre publication. Elle peut encore être envoyée au retour de la connexion ; vérifiez le groupe avant de republier.';

  @override
  String get communityDiscardTitle => 'Abandonner votre texte ?';

  @override
  String get communityDiscard => 'Abandonner';

  @override
  String get communityKeepWriting => 'Continuer à écrire';

  @override
  String get communityMoreOptions => 'Plus d’options';

  @override
  String get communityCommentUnconfirmed =>
      'Nous n’avons pas pu confirmer votre commentaire. Il peut encore être envoyé au retour de la connexion ; vérifiez les commentaires avant de le renvoyer.';

  @override
  String get communityCommentsAllBlocked =>
      'Les commentaires ici viennent de personnes que vous avez bloquées.';

  @override
  String get communitySavedAllBlocked =>
      'Vos publications enregistrées viennent de personnes que vous avez bloquées.';

  @override
  String get communityDismissTitle => 'Rejeter ces signalements ?';

  @override
  String get communityDismissBody =>
      'La publication ou le commentaire reste. Les signalements sont supprimés définitivement.';

  @override
  String get communityDismissHiddenBody =>
      'Cette publication restera masquée. Sans signalement, vous ne pourrez plus la réafficher d’ici. Pour l’afficher, annulez et choisissez d’abord de la réafficher.';

  @override
  String get splashTagline => 'Votre santé. Votre famille. À l’heure.';

  @override
  String get splashFooter => '© 2026 MedRemind · Sûr et privé';

  @override
  String get onboardTitle1 => 'Ne manquez aucune dose';

  @override
  String get onboardBody1 =>
      'Des rappels pour chaque médicament, pour vous et votre famille.';

  @override
  String get onboardTitle2 => 'Gardez le cap';

  @override
  String get onboardBody2 =>
      'Un programme de médicaments simple et clair, chaque jour.';

  @override
  String get onboardTitle3 => 'Prenez soin des vôtres';

  @override
  String get onboardBody3 =>
      'Gérez les rappels de vos proches depuis un seul endroit.';

  @override
  String get onboardTitle4 => 'Votre santé, simplifiée';

  @override
  String get onboardBody4 =>
      'Prenez de bonnes habitudes avec des rappels adaptés à votre routine.';

  @override
  String get onboardNext => 'Suivant';

  @override
  String get onboardStart => 'Commencer';

  @override
  String get onboardSkip => 'Passer';

  @override
  String onboardPage(int page, int total) {
    return 'Page $page sur $total';
  }

  @override
  String get appBlockedStoreError =>
      'Impossible d’ouvrir la boutique. Ouvrez votre boutique d’applications et mettez MedRemind à jour.';

  @override
  String get appBlockedStillBlocked =>
      'Rien n’a encore changé. Réessayez plus tard.';

  @override
  String get aiConsentLater =>
      'Si des réponses rédigées par IA sont ajoutées plus tard, nous vous redemanderons d’abord votre accord.';

  @override
  String get aiChatSend => 'Envoyer';

  @override
  String get aiLabelBoxed => 'Mise en garde encadrée';

  @override
  String get aiLabelUses => 'À quoi il sert';

  @override
  String get aiLabelDoNotUse => 'Ne pas utiliser si';

  @override
  String get aiLabelWarnings => 'Mises en garde';

  @override
  String get aiLabelSideEffects => 'Effets secondaires';

  @override
  String get aiLabelInteractions => 'Interactions';

  @override
  String get aiLabelStorage => 'Conservation';

  @override
  String get aiLabelEnglish => 'Le texte officiel de la notice est en anglais.';

  @override
  String get aiHistoryDeleteUnconfirmed =>
      'La suppression n’a pas pu être confirmée. Vérifiez votre connexion et rouvrez cette liste.';

  @override
  String aiChatAssumedMedicine(String name) {
    return 'Ceci concerne $name, le médicament de votre liste. Pour un autre médicament, demandez à votre pharmacien.';
  }

  @override
  String get notifActionTaken => 'Pris';

  @override
  String get notifActionSkip => 'Ignorer';

  @override
  String get notifActionSnooze => 'Reporter';

  @override
  String get notifChannelDoseQuiet => 'Rappels d’alarmes sans réponse';

  @override
  String get notifChannelDose => 'Rappels de prise';

  @override
  String get notifChannelDoseDesc => 'Rappels de médicaments programmés';

  @override
  String get accountPurgeLoginRemains =>
      'Vos données ont été supprimées et vous êtes déconnecté, mais votre identifiant (e-mail et mot de passe) n’a pas pu être retiré. Contactez l’assistance pour le supprimer.';

  @override
  String get scanCameraDenied =>
      'L’accès à l’appareil photo n’est pas autorisé';

  @override
  String get scanOpenSettings => 'Ouvrir les réglages';

  @override
  String get photoTitle => 'Photo de profil';

  @override
  String get photoSubtitle => 'La photo reste sur ce téléphone.';

  @override
  String get photoGallery => 'Choisir dans la galerie';

  @override
  String get photoGalleryHint => 'Utiliser une photo de ce téléphone';

  @override
  String get photoCamera => 'Prendre une photo';

  @override
  String get photoCameraHint => 'Utiliser l’appareil photo';

  @override
  String get photoRemove => 'Supprimer la photo';

  @override
  String get photoRemoveHint => 'Afficher l’icône par défaut';

  @override
  String get photoUpdated => 'Photo de profil mise à jour';

  @override
  String get photoRemoved => 'Photo de profil supprimée';

  @override
  String get photoUpdateFailed =>
      'Impossible de mettre à jour la photo. Réessayez.';

  @override
  String get photoRemoveFailed =>
      'Impossible de supprimer la photo. Réessayez.';

  @override
  String get photoAccessDenied =>
      'L’accès n’a pas été autorisé. Vous pouvez l’autoriser dans les réglages du téléphone.';

  @override
  String get passwordShow => 'Afficher le mot de passe';

  @override
  String get passwordHide => 'Masquer le mot de passe';

  @override
  String get loadingLabel => 'Chargement';
}
