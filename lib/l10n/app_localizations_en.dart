// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get adherenceTitle => 'Adherence Detail';

  @override
  String get adherenceExport => 'Export';

  @override
  String get adherenceRange7 => '7 Days';

  @override
  String get adherenceRange30 => '30 Days';

  @override
  String get adherenceRange90 => '90 Days';

  @override
  String get adherenceRangeCustom => 'Custom';

  @override
  String get adherenceOverall => 'Overall Adherence';

  @override
  String get adherenceLast7 => 'Last 7 days';

  @override
  String get adherenceLast30 => 'Last 30 days';

  @override
  String get adherenceLast90 => 'Last 90 days';

  @override
  String adherenceCustomRange(String from, String to) {
    return '$from - $to';
  }

  @override
  String get adherenceAllMedications => 'All Medications';

  @override
  String adherenceVsPrevious(String change) {
    return '$change vs previous period';
  }

  @override
  String adherenceGoal(int percent) {
    return 'GOAL $percent%';
  }

  @override
  String get adherenceTaken => 'Taken';

  @override
  String get adherenceMissed => 'Missed';

  @override
  String get adherenceSkipped => 'Skipped';

  @override
  String get adherencePerMedication => 'Per Medication';

  @override
  String get adherenceNoData => 'No adherence data';

  @override
  String get adherenceFilterTooltip => 'Filter medication';

  @override
  String get adherenceAllMeds => 'All Meds';

  @override
  String get adherenceExportView => 'Export This View to Reports';

  @override
  String adherenceTakenCount(int count) {
    return '$count taken';
  }

  @override
  String adherenceMissedCount(int count) {
    return '$count missed';
  }

  @override
  String adherenceSkippedCount(int count) {
    return '$count skipped';
  }

  @override
  String get missedReasonTitle => 'Missed Dose';

  @override
  String get missedReasonQuestion => 'Why was this dose missed?';

  @override
  String get missedReasonHelp =>
      'This helps track patterns and improve your routine.';

  @override
  String get missedReasonForgot => 'Forgot';

  @override
  String get missedReasonSideEffect => 'Side effect';

  @override
  String get missedReasonRanOut => 'Ran out';

  @override
  String get missedReasonOther => 'Other';

  @override
  String get missedReasonOtherHint => 'Type why this dose was missed...';

  @override
  String get missedReasonNotesLabel => 'Additional notes (optional)';

  @override
  String get missedReasonNotesHint =>
      'Add more details about why this dose was missed...';

  @override
  String get missedReasonSave => 'Save Reason';

  @override
  String get missedReasonSkip => 'Skip for now';

  @override
  String get missedReasonPick => 'Please select a reason or choose Other.';

  @override
  String get missedReasonTypeIt => 'Please type the reason.';

  @override
  String get missedReasonBarrier => 'Close missed dose reason';

  @override
  String get missedReasonClose => 'Close';

  @override
  String get calendarTitle => 'Calendar';

  @override
  String get calendarMonth => 'Month';

  @override
  String get calendarWeek => 'Week';

  @override
  String get calendarToday => 'Today';

  @override
  String get calendarLegendTaken => 'Taken';

  @override
  String get calendarLegendPartial => 'Partial';

  @override
  String get calendarLegendMissed => 'Missed';

  @override
  String calendarTodayDate(String date) {
    return 'Today · $date';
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
  String get calendarViewReport => 'View Full Adherence Report';

  @override
  String get calendarNoDoses => 'No doses scheduled for this day';

  @override
  String get calendarNoProfileTitle => 'No profile found';

  @override
  String get calendarNoProfileBody =>
      'Please log in or select a profile to view your calendar.';

  @override
  String calendarReasonSaved(String reason) {
    return 'Reason saved: $reason';
  }

  @override
  String get calendarTapAddReason => 'Tap to add missed-dose reason';

  @override
  String get calendarTapUpdateReason => 'Tap to update missed-dose reason';

  @override
  String get calendarStatusTaken => 'Taken';

  @override
  String get calendarStatusMissed => 'Missed';

  @override
  String get calendarStatusPending => 'Pending';

  @override
  String get calendarStatusUpcoming => 'Upcoming';

  @override
  String get calendarPreviousTooltip => 'Previous';

  @override
  String get calendarNextTooltip => 'Next';

  @override
  String get addSymptomTitle => 'Add Symptom';

  @override
  String get addSymptomNameLabel => 'Symptom Name';

  @override
  String get addSymptomNameHint => 'e.g. Headache, Nausea, Dizziness';

  @override
  String get symptomChipNausea => 'Nausea';

  @override
  String get symptomChipHeadache => 'Headache';

  @override
  String get symptomChipDizziness => 'Dizziness';

  @override
  String get symptomChipFatigue => 'Fatigue';

  @override
  String get symptomChipStomach => 'Stomach upset';

  @override
  String get addSymptomSeverityLabel => 'Severity Level';

  @override
  String addSymptomLevel(int level) {
    return 'Level $level of 5';
  }

  @override
  String get addSymptomSev1 => 'Very mild';

  @override
  String get addSymptomSev2 => 'Mild';

  @override
  String get addSymptomSev3 => 'Moderate';

  @override
  String get addSymptomSev4 => 'Significant';

  @override
  String get addSymptomSev5 => 'Severe';

  @override
  String get addSymptomMedicationLabel => 'Linked Medication';

  @override
  String get addSymptomMedicationHelp =>
      'Select which medication this symptom is linked to';

  @override
  String get addSymptomNotesLabel => 'Notes (Optional)';

  @override
  String get addSymptomNotesHint =>
      'Any additional details about this symptom (e.g. onset, with food)...';

  @override
  String get addSymptomSave => 'Save Symptom';

  @override
  String get addAllergyThisAllergen => 'this allergen';

  @override
  String get addAllergyTitle => 'Add Allergy';

  @override
  String get addAllergyCritical => 'Critical safety record';

  @override
  String get addAllergyRequired => 'Required';

  @override
  String get addAllergySearchHint => 'Type an allergen, or search medicines…';

  @override
  String addAllergySubBrandGeneric(String generic) {
    return 'Brand • Generic: $generic';
  }

  @override
  String get addAllergySubIngredient => 'Active ingredient';

  @override
  String get addAllergySubMedication => 'Medication';

  @override
  String get addAllergyReactionLabel => 'Reaction details';

  @override
  String get addAllergyOptional => 'Optional';

  @override
  String get addAllergyReactionHint =>
      'Describe symptoms, past occurrences, or onset time...';

  @override
  String get addAllergySeverityLabel => 'Severity level';

  @override
  String get addAllergyTypeLabel => 'Type of allergen';

  @override
  String get allergyCategoryMedication => 'Medicine';

  @override
  String get allergyCategoryFood => 'Food';

  @override
  String get allergyCategoryEnvironmental => 'Environment';

  @override
  String get allergyCategoryOther => 'Other';

  @override
  String get addAllergyGuardTitle => 'Allergy check';

  @override
  String addAllergyGuardBody(String allergen) {
    return 'A medicine is checked against $allergen by name, when you add it and when you open it.';
  }

  @override
  String get addAllergySave => 'Save allergy';

  @override
  String get addAllergyCancel => 'Cancel';

  @override
  String addAllergySaved(String name) {
    return '$name saved to your allergy list';
  }

  @override
  String get sideEffectsTitle => 'Side Effects';

  @override
  String sideEffectsThisMonth(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries this month',
      one: '1 entry this month',
    );
    return '$_temp0';
  }

  @override
  String get sideEffectsSeverityTitle => 'Severity';

  @override
  String get sideEffectSeverityMild => 'Mild';

  @override
  String get sideEffectSeverityModerate => 'Moderate';

  @override
  String get sideEffectSeveritySevere => 'Severe';

  @override
  String sideEffectSeverityLabel(String name, int level) {
    return '$name ($level/5)';
  }

  @override
  String sideEffectsToday(String time) {
    return 'Today, $time';
  }

  @override
  String sideEffectsYesterday(String time) {
    return 'Yesterday, $time';
  }

  @override
  String get sideEffectsEmpty => 'No side effects recorded';

  @override
  String get sideEffectsAddTooltip => 'Add a side effect';

  @override
  String get sideEffectsTapHint => 'Tap an entry to see its details';

  @override
  String get sideEffectsExportTitle => 'Export Doctor Summary';

  @override
  String get sideEffectsExportBody =>
      'Make a PDF report of your side effects to share with your doctor.';

  @override
  String get sideEffectsExportButton => 'Export';

  @override
  String get sideEffectsDetailMedicine => 'Medication';

  @override
  String get sideEffectsDetailWhen => 'When';

  @override
  String get sideEffectsDetailNote => 'Note';

  @override
  String get sideEffectsDetailNoNote => 'No note';

  @override
  String allergiesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count allergies on file',
      one: '1 allergy on file',
    );
    return '$_temp0';
  }

  @override
  String get allergiesEmpty => 'No allergies on file';

  @override
  String get allergiesSafetyNote =>
      'A medicine is checked against this list by name, when you add it and when you open it. Related medicines (for example another antibiotic of the same family) are not recognised: ask your doctor or pharmacist.';

  @override
  String allergiesAdded(String date) {
    return 'Added $date';
  }

  @override
  String get allergySeverityMild => 'Mild';

  @override
  String get allergySeverityModerate => 'Moderate';

  @override
  String get allergySeverityHigh => 'High';

  @override
  String allergiesSeverityLine(String severity) {
    return 'Severity: $severity';
  }

  @override
  String allergiesSeverityWithSymptoms(String severity, String symptoms) {
    return 'Severity: $severity — $symptoms';
  }

  @override
  String get allergiesOtherTitle => 'Have non-drug allergies?';

  @override
  String get allergiesOtherBody =>
      'You can also track food, environmental, and other sensitivities here.';

  @override
  String get allergiesAddNew => 'Add New Allergy';

  @override
  String get allergiesTapHint => 'Tap an allergy to edit or remove it';

  @override
  String get allergySheetEditTitle => 'Edit Allergy';

  @override
  String get allergySheetAddTitle => 'Add Allergy';

  @override
  String get allergySheetNote =>
      'A medicine with this name is flagged when you add it or open it.';

  @override
  String get allergySheetNameLabel => 'Allergen Name';

  @override
  String get allergySheetSeverityLabel => 'Reaction Severity';

  @override
  String get allergySheetSymptomsLabel => 'Observed Symptoms';

  @override
  String get allergySheetNameHint => 'e.g. Penicillin, Peanuts, Latex';

  @override
  String get allergySheetSymptomsHint =>
      'e.g. rash, swelling, difficulty breathing';

  @override
  String get allergySheetNameRequired => 'Please enter an allergen name.';

  @override
  String get allergySheetSave => 'Save Changes';

  @override
  String get allergySheetSaveNew => 'Save Allergy Record';

  @override
  String get allergySheetRemove => 'Remove this allergy';

  @override
  String allergyRemoveTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String get allergyRemoveBody =>
      'It will be taken off this profile\'s allergy list.';

  @override
  String get allergyRemoveConfirm => 'Remove';

  @override
  String medsDiscontinueTitle(String name) {
    return 'Discontinue $name?';
  }

  @override
  String get medsDiscontinueBody =>
      'It moves to Archived. You can still see it there, but it will no longer remind you or appear in your active medicines.';

  @override
  String get medsDiscontinueReasonLabel => 'Reason (optional)';

  @override
  String get medsDiscontinueReasonHint =>
      'e.g., Course completed, switched medicine';

  @override
  String get medsDiscontinuedByUser => 'Discontinued by you';

  @override
  String get medsClearSearch => 'Clear search';

  @override
  String medsNextTomorrow(String time) {
    return 'Next: Tomorrow, $time';
  }

  @override
  String medsNextOn(String day, String time) {
    return 'Next: $day, $time';
  }

  @override
  String get inventoryCountNotSet => 'Count not set';

  @override
  String get inventoryCountNotSetHelp =>
      'Enter how many you have to see your supply.';

  @override
  String get inventorySetCount => 'Set count';

  @override
  String get medsNoMatches => 'No medicines match your search.';

  @override
  String get medsNoProfile => 'No profile found. Please sign in again.';

  @override
  String get addMedStockTitle => 'In stock';

  @override
  String get addMedStockLabel => 'How many do you have now?';

  @override
  String get addMedStockHint => 'e.g., 30';

  @override
  String get addMedStockHelp =>
      'Inventory uses this to show your real supply and warn you before it runs out. You can change it later in Inventory.';

  @override
  String get addMedStockTooBig => 'Enter a number up to 100000.';

  @override
  String get addMedStockSaveFailed =>
      'Medication saved, but its stock count could not be saved. Set it in Inventory.';

  @override
  String get pharmacyEmpty =>
      'No pharmacy saved yet. Add your pharmacy to call it and see which medicines it supplies.';

  @override
  String get pharmacyAdd => 'Add Pharmacy';

  @override
  String get pharmacySaved => 'Pharmacy details saved';

  @override
  String get pharmacySaveFailed => 'Could not save the pharmacy.';

  @override
  String get pharmacyCannotOpenPhone =>
      'Could not open the phone app for this number.';

  @override
  String get pharmacyCannotOpenMaps => 'Could not open maps.';

  @override
  String get pharmacyNoAddress =>
      'This pharmacy has no address saved. Edit it to add one.';

  @override
  String get refillNoPharmacy => 'No pharmacy saved';

  @override
  String get refillSaveFailed => 'Could not save the refill.';

  @override
  String refillMarked(String name) {
    return '$name marked as refilled';
  }

  @override
  String get inventoryEmpty =>
      'No medications yet. Add a medication to track its supply.';

  @override
  String get inventoryCountSaveFailed =>
      'Could not save the new count. Please try again.';

  @override
  String get signupTitle => 'Create Account';

  @override
  String get signupSubtitle => 'Start your health journey today';

  @override
  String get signupNameLabel => 'Full Name';

  @override
  String get signupNameHint => 'Sarah Johnson';

  @override
  String get signupEmailLabel => 'Email Address';

  @override
  String get signupEmailHint => 'sarah@email.com';

  @override
  String get signupPasswordLabel => 'Password';

  @override
  String get signupPasswordHint => '8-64 characters';

  @override
  String get signupNameRequired => 'Enter your name.';

  @override
  String get signupPasswordRule => 'Use 8 to 64 characters.';

  @override
  String get signupStrengthWeak => 'Weak';

  @override
  String get signupStrengthGood => 'Good';

  @override
  String get signupStrengthStrong => 'Strong';

  @override
  String get signupButton => 'Create Account';

  @override
  String get signupCreating => 'Creating Account...';

  @override
  String get signupHaveAccount => 'Already have an account?';

  @override
  String get signupLogIn => 'Log In';

  @override
  String get signupEmailInUse =>
      'An account with this email already exists. Try logging in.';

  @override
  String get signupWeakPassword =>
      'This password is too weak. Choose a stronger one.';

  @override
  String signupAgree(String terms, String privacy) {
    return 'I agree to the $terms and the $privacy';
  }

  @override
  String get loginTitle => 'Welcome Back';

  @override
  String get loginSubtitle => 'Log in to continue your health journey';

  @override
  String get loginEmailHint => 'Email Address';

  @override
  String get loginPasswordHint => 'Password';

  @override
  String get loginEmailRequired => 'Enter your email address.';

  @override
  String get loginPasswordRequired => 'Enter your password.';

  @override
  String get loginForgot => 'Forgot Password?';

  @override
  String get loginButton => 'Log In';

  @override
  String get loginLoggingIn => 'Logging in...';

  @override
  String get loginNoAccount => 'Don\'t have an account?';

  @override
  String get loginSignUp => 'Sign Up';

  @override
  String get loginWelcomeBack => 'Welcome back!';

  @override
  String get loginBadCredentials => 'Incorrect email or password.';

  @override
  String get loginNotVerified =>
      'Your email is not verified yet. Check your inbox for the verification link.';

  @override
  String get loginTooManyAttempts =>
      'Too many attempts. Please wait a few minutes and try again.';

  @override
  String get loginAccountDisabled =>
      'This account has been disabled. Please contact support.';

  @override
  String get loginResendAction => 'Resend Email';

  @override
  String get resendTitle => 'Resend Verification Email';

  @override
  String get resendBody => 'We will resend the verification link to:';

  @override
  String get resendPasswordPrompt => 'Enter your password to confirm:';

  @override
  String get resendCancel => 'Cancel';

  @override
  String get resendConfirm => 'Resend';

  @override
  String get resendSent => 'Verification email sent! Please check your inbox.';

  @override
  String get alarmSoundStop => 'Stop sound';

  @override
  String get notifChannelDoseAppSound => 'Medicine alarms (sound by the app)';

  @override
  String get alarmSoundRinging => 'Medicine alarm ringing';

  @override
  String get notifChannelAlarmSound => 'Alarm sound';

  @override
  String get schedEditTime => 'Change time';

  @override
  String get schedEditTimeHint => 'Tap a time to change it.';

  @override
  String get pillColorWhite => 'White';

  @override
  String get pillColorYellow => 'Yellow';

  @override
  String get pillColorPink => 'Pink';

  @override
  String get pillColorBlue => 'Blue';

  @override
  String get pillColorOrange => 'Orange';

  @override
  String get pillColorRed => 'Red';

  @override
  String get pillColorGreen => 'Green';

  @override
  String get addMedStepDetails => 'Step 2 of 3 · Details';

  @override
  String get addMedStepReview => 'Step 3 of 3 · Review';

  @override
  String get addMedDetailsSection => 'Medication details';

  @override
  String get addMedCatalogBadge => 'In catalog';

  @override
  String get addMedCatalogMatch => 'Matches the medicine catalog';

  @override
  String addMedAlsoKnownAs(String names) {
    return 'Also known as $names';
  }

  @override
  String get addMedNameLabel => 'Medication name';

  @override
  String get addMedUnitMenu => 'Strength unit';

  @override
  String get addMedFormTitle => 'Medication form';

  @override
  String get addMedColorTitle => 'Color (optional)';

  @override
  String get addMedOptional => 'Optional';

  @override
  String get addMedInstructionsHint => 'e.g. Take with food after breakfast';

  @override
  String get addMedSafetyTitle => 'Automatic safety check';

  @override
  String get addMedSafetyBody =>
      'When you save, this medicine is checked against the other medicines and the allergies on this profile.';

  @override
  String get addMedContinueSchedule => 'Continue to Schedule';

  @override
  String get addMedSaveMedicine => 'Save medicine';

  @override
  String get familySomeone => 'Someone';

  @override
  String get familyChannelName => 'Family updates';

  @override
  String get familyChannelDesc => 'When someone joins a profile you share';

  @override
  String get familyJoinedTitle => 'New family member';

  @override
  String familyJoinedBody(String name, String profile) {
    return '$name joined $profile\'s profile with your invite code.';
  }

  @override
  String profilesSharedWith(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Shared with $count people',
      one: 'Shared with 1 person',
    );
    return '$_temp0';
  }

  @override
  String get accessReadOnly => 'You can view this profile, but not change it.';

  @override
  String get authOr => 'or';

  @override
  String get authContinueGoogle => 'Continue with Google';

  @override
  String get verifyTitle => 'Verify your email';

  @override
  String verifyBody(String email) {
    return 'We sent a verification link to $email. Open the email, tap the link, then come back here.';
  }

  @override
  String verifyBodyNotSent(String email) {
    return 'Your account was created, but we could not send the verification link to $email. Tap \"Send the link again\".';
  }

  @override
  String get verifySpamHint =>
      'Can\'t find it? Check your spam or junk folder.';

  @override
  String get verifyCheckButton => 'I have verified';

  @override
  String get verifyNotYet =>
      'Not verified yet. Open the link in the email first.';

  @override
  String get verifyResend => 'Send the link again';

  @override
  String verifyResendWait(int seconds) {
    return 'Send again in $seconds s';
  }

  @override
  String get verifyBackToLogin => 'Back to Log In';

  @override
  String get verifyDone => 'Email verified. Log in to continue.';

  @override
  String get resendAlreadyVerified =>
      'This email is already verified. You can log in.';

  @override
  String get resetTitle => 'Reset Password';

  @override
  String get resetSubtitle =>
      'Enter your email address and we\'ll send you a secure reset link.';

  @override
  String get resetEmailLabel => 'Email Address';

  @override
  String get resetEmailHint => 'your@email.com';

  @override
  String get resetEmailInvalid => 'Enter a valid email address.';

  @override
  String get resetSendButton => 'Send Reset Link';

  @override
  String get resetSending => 'Sending...';

  @override
  String get resetSentTitle => 'Reset link sent!';

  @override
  String get resetSentBody =>
      'If an account exists for this email, check your inbox (and spam folder).';

  @override
  String get resetBackToLogin => 'Back to Log In';

  @override
  String get resetBackTooltip => 'Back';

  @override
  String get homeStatusMissed => 'MISSED';

  @override
  String get inboxTitle => 'Notifications';

  @override
  String get inboxChipApp => 'App';

  @override
  String get inboxChipMedicine => 'Medicine';

  @override
  String get inboxEmptyApp => 'No app notifications. You are all caught up.';

  @override
  String get inboxEmptyMedicine =>
      'No medicine alerts. Stock and side effects look fine.';

  @override
  String inboxMissedDose(String name) {
    return '$name was missed';
  }

  @override
  String inboxMissedDoseBody(String time) {
    return 'It was due at $time.';
  }

  @override
  String inboxCaregiverTaken(String name) {
    return '$name was marked taken by someone else';
  }

  @override
  String inboxCaregiverSkipped(String name) {
    return '$name was skipped by someone else';
  }

  @override
  String inboxLoggedAt(String time) {
    return 'Logged at $time';
  }

  @override
  String inboxAppointmentTitle(String type) {
    return 'Appointment: $type';
  }

  @override
  String inboxOutOfStock(String name) {
    return '$name is out of stock';
  }

  @override
  String get inboxOutOfStockBody => 'Refill it as soon as you can.';

  @override
  String inboxLowStock(String name) {
    return '$name is running low';
  }

  @override
  String inboxLowStockBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'About $count days left',
      one: 'About 1 day left',
      zero: 'Less than a day left',
    );
    return '$_temp0';
  }

  @override
  String inboxSideEffect(String symptom) {
    return 'Side effect: $symptom';
  }

  @override
  String inboxSideEffectBody(int severity) {
    return 'Severity $severity/5';
  }

  @override
  String inboxSideEffectBodyWithMed(int severity, String medicine) {
    return 'Severity $severity/5 · $medicine';
  }

  @override
  String get inboxPartial =>
      'Some items could not be loaded. Pull down to try again.';

  @override
  String get inboxBellLabel => 'Notifications';

  @override
  String get homeSheetMarkTaken => 'Mark Taken';

  @override
  String homeSheetSnooze(int minutes) {
    return 'Snooze $minutes min';
  }

  @override
  String get homeSheetUndo => 'Undo';

  @override
  String get homeNoDosesToday => 'No doses scheduled for today.';

  @override
  String get skipSheetTitle => 'Why are you skipping this dose?';

  @override
  String get skipSheetNoReason => 'Skip without reason';

  @override
  String get skipSheetSave => 'Save';

  @override
  String get skipSheetOther => 'Other';

  @override
  String get skipSheetOtherHint => 'Tell us why (optional)';

  @override
  String get skipReasonForgot => 'Forgot';

  @override
  String get skipReasonSideEffect => 'Side effect';

  @override
  String get skipReasonFeltBetter => 'Felt better';

  @override
  String get skipReasonFeltWorse => 'Felt worse';

  @override
  String get skipReasonOutOfStock => 'Out of stock';

  @override
  String get skipReasonAway => 'Away from home';

  @override
  String get reminderSetupCardTitle => 'Reminders may not ring on time';

  @override
  String get reminderSetupCardBody =>
      'Allow a few phone settings so your dose reminders ring on time.';

  @override
  String get reminderSetupCardButton => 'Fix now';

  @override
  String get reminderSetupTitle => 'Make reminders reliable';

  @override
  String get reminderSetupIntro =>
      'Your phone decides whether a reminder may ring. Tap Allow on each line, then choose Allow on the phone screen.';

  @override
  String get reminderStepNotifications => 'Show notifications';

  @override
  String get reminderStepNotificationsDesc =>
      'Without this no reminder can appear.';

  @override
  String get reminderStepExact => 'Alarms & reminders';

  @override
  String get reminderStepExactDesc =>
      'Lets reminders ring at the exact minute, not minutes late.';

  @override
  String get reminderStepFullScreen => 'Full-screen alarm';

  @override
  String get reminderStepFullScreenDesc =>
      'Lets the alarm open over the lock screen. Without it you get a notification with sound.';

  @override
  String get reminderStepLockScreen => 'Xiaomi: lock screen and pop-ups';

  @override
  String get reminderStepLockScreenDesc =>
      'On Xiaomi, Redmi and Poco phones, open Other permissions and allow Show on Lock screen and Display pop-up windows while running in the background. Without them the alarm cannot open on a locked phone.';

  @override
  String get reminderStepOverlay => 'Show over other apps';

  @override
  String get reminderStepOverlayDesc =>
      'Lets the alarm open on top of the app you are using. Without it you only get a notification at the top of the screen.';

  @override
  String get reminderStepSilence => 'Do Not Disturb: Total silence';

  @override
  String get reminderStepSilenceDesc =>
      'Your phone is set to Total silence, which blocks alarms too. Change it to Alarms only or turn it off.';

  @override
  String get reminderStepOpen => 'Open settings';

  @override
  String get reminderStepBattery => 'Run in the background';

  @override
  String get reminderStepBatteryDesc =>
      'Stops battery saving from delaying or blocking reminders.';

  @override
  String get reminderStepAutostart => 'Autostart / background apps';

  @override
  String get reminderStepAutostartDesc =>
      'Your phone brand may close apps. Switch MedRemind on in the page that opens.';

  @override
  String get reminderStepAllow => 'Allow';

  @override
  String get reminderStepDone => 'Done';

  @override
  String get reminderSetupAllDone => 'All set. These phone settings are ready.';

  @override
  String get reminderSetupClose => 'Close';

  @override
  String get reminderSetupLater => 'Later';

  @override
  String comingSoon(String title) {
    return '$title — coming soon';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get navHome => 'Home';

  @override
  String get navMeds => 'Meds';

  @override
  String get navCalendar => 'Calendar';

  @override
  String get navReports => 'Reports';

  @override
  String get navSettings => 'Settings';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsGroupPreferences => 'Preferences';

  @override
  String get settingsGroupAccountPlan => 'Account & Plan';

  @override
  String get settingsGroupSupportLegal => 'Support & Legal';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsAccessibility => 'Accessibility';

  @override
  String get settingsPrivacySecurity => 'Privacy & Security';

  @override
  String get settingsSubscription => 'Subscription';

  @override
  String get settingsDataExport => 'Data Export';

  @override
  String get settingsDataExportTrailing => 'ZIP';

  @override
  String get settingsHelpSupport => 'Help & Support';

  @override
  String get settingsAbout => 'About';

  @override
  String get settingsAboutTrailing => 'v1.2.0';

  @override
  String get settingsPro => 'PRO';

  @override
  String get settingsLogoutTitle => 'Log out?';

  @override
  String get settingsLogoutMessage =>
      'Reminders on this phone will stop until you sign in again.';

  @override
  String get settingsSignOutFailed => 'Could not sign out. Please try again.';

  @override
  String get subPlanFree => 'Free';

  @override
  String get subStatusNone => 'No active subscription';

  @override
  String get subStatusActive => 'Active';

  @override
  String get subStatusTrial => 'Free trial';

  @override
  String get subStatusCanceled =>
      'Cancelled: access continues until the end of the paid period';

  @override
  String get subStatusExpired => 'Expired';

  @override
  String get subStatusGrace =>
      'Payment problem: please check your payment method in the store';

  @override
  String get subRenewsOn => 'Renews on';

  @override
  String get subAccessUntil => 'Access until';

  @override
  String get subExpiredOn => 'Expired on';

  @override
  String get subRestore => 'Restore purchases';

  @override
  String get subRestored => 'Purchases restored';

  @override
  String get subRestoreNone => 'No earlier purchases were found.';

  @override
  String get subUnavailable => 'Purchases are not available right now.';

  @override
  String get subRestoreFailed =>
      'Could not restore purchases. Please try again.';

  @override
  String get subManage => 'Manage or cancel in the store';

  @override
  String get subManageTitle => 'Manage your subscription?';

  @override
  String get subManageBody =>
      'Your subscription is managed in your store account (App Store or Google Play). Your Pro features stay active until the end of the paid period.';

  @override
  String get subOpenStore => 'Open the store';

  @override
  String get subManageFailed => 'Could not open the store. Please try again.';

  @override
  String get subFooter =>
      'Subscriptions renew automatically until you cancel them in your store account settings.';

  @override
  String legalDocUnavailable(String email) {
    return 'The full text of this document is not available in the app yet. To get a copy, write to $email.';
  }

  @override
  String get legalDocPublished => 'The full text is published online.';

  @override
  String get legalDocOpen => 'Open the full text';

  @override
  String get legalDocOpenFailed => 'Could not open the link. Please try again.';

  @override
  String get a11yTextSize => 'Text size';

  @override
  String get a11ySmall => 'Small';

  @override
  String get a11yMedium => 'Medium';

  @override
  String get a11yLarge => 'Large';

  @override
  String get a11yExtraLarge => 'Extra large';

  @override
  String get a11yPreview => 'Preview';

  @override
  String get a11yPreviewText => 'Take with dinner to minimize upset.';

  @override
  String get a11yNote =>
      'The text size applies to the whole app straight away.';

  @override
  String get notifDoseTitle => 'Dose reminders';

  @override
  String get notifDoseSubtitle => 'Remind me at each dose time';

  @override
  String get privTitle => 'Privacy & Security';

  @override
  String get privAppLockTitle => 'App lock';

  @override
  String get privAppLockSubtitle =>
      'Ask for your fingerprint, face or phone PIN to open the app';

  @override
  String get privPolicy => 'Privacy Policy';

  @override
  String get privTerms => 'Terms of Service';

  @override
  String get accTitle => 'Account';

  @override
  String get accProfileInfo => 'Profile info';

  @override
  String get accFullName => 'Full name';

  @override
  String get accEmail => 'Email address';

  @override
  String get accVerified => 'Verified';

  @override
  String get accNotVerified => 'Not verified';

  @override
  String get accNoEmail => 'No email on file';

  @override
  String get accChangePhoto => 'Change photo';

  @override
  String get accSecurity => 'Security';

  @override
  String get accChangePassword => 'Change password';

  @override
  String get accChangePasswordHint => 'We email you a link to choose a new one';

  @override
  String get accResetTitle => 'Reset password';

  @override
  String accResetBody(String email) {
    return 'A password reset link will be sent to $email.';
  }

  @override
  String get accSendLink => 'Send link';

  @override
  String accResetSent(String email) {
    return 'Password reset link sent to $email';
  }

  @override
  String get accResetFailed => 'Could not send the email. Please try again.';

  @override
  String get accSignInMethods => 'Sign-in methods';

  @override
  String get accMethodPassword => 'Email and password';

  @override
  String get accMethodInUse => 'In use';

  @override
  String get accSave => 'Save changes';

  @override
  String get accSaving => 'Saving...';

  @override
  String get accSaved => 'Changes saved';

  @override
  String get accSaveFailed => 'Could not save. Please try again.';

  @override
  String get accNameEmpty => 'Please enter your name';

  @override
  String get accDeletion => 'Account deletion';

  @override
  String get accExportData => 'Export data';

  @override
  String get upgradeContinue => 'Subscribe';

  @override
  String get upgradePriceNote =>
      'The store shows the exact price, and any free trial, before you confirm.';

  @override
  String get upgradeSignInFirst => 'Please sign in first.';

  @override
  String get upgradePurchaseFailed =>
      'The purchase could not be completed. Please try again.';

  @override
  String get upgradePlanUnavailable => 'This plan is not available right now.';

  @override
  String get settingsLogOut => 'Log Out';

  @override
  String get settingsLogoutComingSoon => 'Log Out — coming soon';

  @override
  String settingsFooterVersion(String version, String build) {
    return 'MedRemind Care Health Suite • v$version (Build $build)';
  }

  @override
  String get languageTitle => 'Language';

  @override
  String get languageNote =>
      'The app updates instantly after selecting a language.';

  @override
  String get homeGreetingMorning => 'Good Morning';

  @override
  String get homeGreetingAfternoon => 'Good Afternoon';

  @override
  String get homeGreetingEvening => 'Good Evening';

  @override
  String homeGreetingWithName(String greeting, String name) {
    return '$greeting, $name 👋';
  }

  @override
  String homeDayStreak(int days) {
    return '$days Day Streak';
  }

  @override
  String get homeAdd => 'Add';

  @override
  String get homeTodaySchedule => 'Today\'s Schedule';

  @override
  String get homeFilterAll => 'All';

  @override
  String get homeFilterPending => 'Pending';

  @override
  String get homeFilterTaken => 'Taken';

  @override
  String get homeDaily => 'Daily';

  @override
  String homeStatTaken(int count) {
    return '$count Taken';
  }

  @override
  String homeStatPending(int count) {
    return '$count Pending';
  }

  @override
  String homeStatMissed(int count) {
    return '$count Missed';
  }

  @override
  String get homeQuickAccess => 'QUICK ACCESS';

  @override
  String get homeQuickVitals => 'Vitals';

  @override
  String get homeQuickDoctors => 'Doctors';

  @override
  String get homeQuickAI => 'AI Assist';

  @override
  String get homeQuickFamily => 'Family';

  @override
  String homeScreenComingSoon(String name) {
    return '$name screen coming next.';
  }

  @override
  String homeMarkedTaken(String name) {
    return '$name marked as taken ✓';
  }

  @override
  String homeMarkedUntaken(String name) {
    return '$name marked as untaken 🔄';
  }

  @override
  String homeSkipped(String name) {
    return '$name skipped';
  }

  @override
  String homeSkippedReason(String name, String reason) {
    return '$name skipped — $reason';
  }

  @override
  String homeSnoozed(String name, int minutes) {
    return '$name snoozed — reminder again in $minutes min';
  }

  @override
  String homeSwitchedMember(String name) {
    return 'Switched to $name\'s medicines';
  }

  @override
  String get homeActionTaken => 'Taken';

  @override
  String get homeActionSkip => 'Skip';

  @override
  String get homeActionSnooze => 'Snooze';

  @override
  String get homeStatusPending => 'PENDING';

  @override
  String get homeStatusTaken => 'TAKEN';

  @override
  String get homeStatusUpcoming => 'UPCOMING';

  @override
  String get homeStatusSkipped => 'SKIPPED';

  @override
  String homeRunningLow(String name, int days) {
    return '$name running low · $days days left';
  }

  @override
  String get homeRefill => 'Refill →';

  @override
  String get homeSkippedNote => 'Skipped — reminder will come again tomorrow';

  @override
  String get doseFormTablet => 'Tablet';

  @override
  String get doseFormLiquid => 'Liquid';

  @override
  String get doseScheduleDaily => '1x daily';

  @override
  String get doseScheduleBeforeBreakfast => 'Before breakfast';

  @override
  String get doseScheduleAfterBreakfast => 'After breakfast';

  @override
  String get doseScheduleWithDinner => 'With dinner';

  @override
  String doseDueSoon(String time) {
    return '$time · Due soon';
  }

  @override
  String get doseMarkTaken => 'Mark as Taken';

  @override
  String get doseMarkUntaken => 'Mark as Untaken';

  @override
  String get doseHideReason => 'Hide Reason';

  @override
  String get doseSkipDose => 'Skip Dose';

  @override
  String get doseSnoozeFor => 'SNOOZE FOR';

  @override
  String get doseReasonLabel => 'Reason (optional)';

  @override
  String get doseReasonHint => 'e.g., Feeling nauseous';

  @override
  String get doseConfirmSkip => 'Confirm Skip';

  @override
  String get dataExportTitle => 'Data Export';

  @override
  String get dataExportHeroTitle => 'Export All My Data';

  @override
  String get dataExportHeroSubtitle =>
      'Get a complete copy of everything stored in your account.';

  @override
  String get dataExportBadge => 'Created on this device only';

  @override
  String get dataExportIncludedTitle => 'What\'s Included';

  @override
  String get dataExportModules => '4 Modules';

  @override
  String get dataExportIncludedProfiles => 'All profiles & medications';

  @override
  String get dataExportIncludedDoses => 'Complete dose history & adherence';

  @override
  String get dataExportIncludedVitals => 'Vitals, symptoms & notes';

  @override
  String get dataExportIncludedPrescribers =>
      'Prescribers, appointments & pharmacies';

  @override
  String dataExportFormatNote(String formats) {
    return 'A ZIP file ($formats) is created on this device. You choose where to save or share it.';
  }

  @override
  String get dataExportFormats => 'JSON + CSV';

  @override
  String dataExportSentTo(String email) {
    return 'Data of account $email';
  }

  @override
  String get dataExportRequest => 'Create Export';

  @override
  String get dataExportGenerating => 'Preparing your data...';

  @override
  String get dataExportSuccessTitle => 'Export Ready!';

  @override
  String get dataExportSuccessMessage =>
      'Your ZIP file was created. It contains your health data, so keep it somewhere safe.';

  @override
  String get dataExportQueued => 'Not stored by the app after sharing';

  @override
  String get dataExportShareAgain => 'Create Again';

  @override
  String get dataExportFailed =>
      'Could not create the export. Check your connection and try again.';

  @override
  String get accountDeleteSheetTitle => 'Delete Account?';

  @override
  String get accountDeleteButton => 'Delete Account';

  @override
  String accountDeleteSheetBody(int days) {
    return 'Your account will be scheduled for deletion in $days days. You can cancel from this screen until then. After that your profiles, medications and dose history are permanently removed.';
  }

  @override
  String get accountDeleteExportTitle => 'Backup your data first';

  @override
  String get accountDeleteExportHint =>
      'Create a ZIP export of everything before deleting.';

  @override
  String get accountDeleteExportButton => 'Export';

  @override
  String get accountDeleteConfirm => 'Schedule Deletion';

  @override
  String get accountDeleteKeep => 'Keep Account';

  @override
  String get accountDeleteScheduledTitle => 'Deletion scheduled';

  @override
  String accountDeleteScheduledBody(int days) {
    return 'Your account will be deleted in $days days. You can still cancel.';
  }

  @override
  String get accountDeleteDueBody =>
      'The waiting period is over. Your account is ready to be deleted.';

  @override
  String get accountDeleteCancel => 'Cancel Deletion';

  @override
  String get accountDeleteRequested => 'Deletion scheduled.';

  @override
  String get accountDeleteCancelled =>
      'Deletion cancelled. Your account stays active.';

  @override
  String get accountDeleteFailed =>
      'Could not update your request. Check your connection and try again.';

  @override
  String get accountDeleteFooter => 'We recommend exporting your data first.';

  @override
  String get accountPurgeRunning => 'Deleting your account...';

  @override
  String get accountPurgeRunningHint =>
      'Please keep the app open until this finishes.';

  @override
  String get accountPurgeNeedsLogin =>
      'For your security, please log in again to finish deleting your account. Nothing has been deleted yet.';

  @override
  String get accountPurgeLoginButton => 'Log In Again';

  @override
  String get accountPurgeFailed =>
      'Deletion could not be finished. Data deleted so far stays deleted. Check your connection and try again.';

  @override
  String get accountPurgeRetry => 'Try Again';

  @override
  String get accountDeleteSummaryTitle => 'What will be deleted';

  @override
  String accountDeleteOthersLose(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count other people will lose access',
      one: '1 other person will lose access',
    );
    return '$_temp0';
  }

  @override
  String accountDeleteMemberOf(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'You will also be removed from $count profiles shared with you. Their data stays with their owners.',
      one: 'You will also be removed from 1 profile shared with you. Its data stays with its owner.',
    );
    return '$_temp0';
  }

  @override
  String get accountDeleteSubscriptionNote =>
      'Deleting your account does not cancel a paid subscription. Cancel it in the store to avoid further charges.';

  @override
  String get accountDeleteSubscriptionButton => 'Manage subscription';

  @override
  String get vitalsErrEmpty => 'Please enter a value.';

  @override
  String get vitalsErrNotNumber => 'Please enter a valid number.';

  @override
  String vitalsErrRange(String min, String max, String unit) {
    return 'Value must be between $min and $max $unit.';
  }

  @override
  String get vitalsErrDiastolicMissing =>
      'Please enter the diastolic (bottom) value.';

  @override
  String vitalsErrDiastolicRange(String min, String max) {
    return 'Diastolic must be between $min and $max mmHg.';
  }

  @override
  String get vitalsErrDiastolicNotLower =>
      'Diastolic must be lower than systolic.';

  @override
  String vitalsErrPulseRange(String min, String max) {
    return 'Pulse must be between $min and $max bpm.';
  }

  @override
  String get vitalsErrFuture => 'The time cannot be in the future.';

  @override
  String get vitalsErrNoProfile =>
      'No profile is selected. Please go back and try again.';

  @override
  String get vitalsSaveFailed =>
      'Could not save the reading. Check your connection and try again.';

  @override
  String get vitalsSavePermission =>
      'You do not have permission to add readings for this profile.';

  @override
  String get vitalsOptional => 'Optional';

  @override
  String vitalsLast(String value, String unit, String when) {
    return 'Last: $value $unit ($when)';
  }

  @override
  String get vitalsNoReadings =>
      'No readings yet. Tap + to log your first one.';

  @override
  String get vitalsLoadFailed =>
      'Could not load readings. Check your connection and try again.';

  @override
  String get vitalsRetry => 'Try Again';

  @override
  String vitalsLoggedToday(int count, int total) {
    return '$count of $total metrics logged today';
  }

  @override
  String get symptomNoMedication => 'No medication linked';

  @override
  String get symptomPrivacyNote =>
      'Visible only to people with health access to this profile';

  @override
  String get healthSyncTitle => 'Sync health data';

  @override
  String healthSyncSubtitle(String app) {
    return 'Import blood pressure, glucose, weight and heart rate from $app.';
  }

  @override
  String get healthSyncButton => 'Sync now';

  @override
  String healthSyncLast(String when) {
    return 'Last sync: $when';
  }

  @override
  String get healthSyncNever => 'Not synced yet';

  @override
  String healthSyncDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new readings imported',
      one: '1 new reading imported',
    );
    return '$_temp0';
  }

  @override
  String get healthSyncNothingNew => 'Already up to date';

  @override
  String get healthSyncProOnly => 'Health sync is part of the Pro plan.';

  @override
  String get healthSyncSeePlans => 'See plans';

  @override
  String healthSyncDenied(String app) {
    return 'Permission was not granted. You can allow access in $app.';
  }

  @override
  String healthSyncUnavailable(String app) {
    return '$app is not available on this device.';
  }

  @override
  String get healthSyncFailed =>
      'Sync failed. Check your connection and try again.';

  @override
  String get symptomSelectMedication => 'Select medication (optional)';

  @override
  String get symptomNoMedicationsFound =>
      'No medications found for this profile.';

  @override
  String get symptomErrNameEmpty => 'Please enter a symptom name.';

  @override
  String symptomErrNameTooLong(int max) {
    return 'The symptom name is too long (max $max characters).';
  }

  @override
  String symptomErrNotesTooLong(int max) {
    return 'The notes are too long (max $max characters).';
  }

  @override
  String get symptomSaveFailed =>
      'Could not save the symptom. Check your connection and try again.';

  @override
  String get symptomSavePermission =>
      'You do not have permission to add symptoms for this profile.';

  @override
  String get symptomRecorded => 'Symptom recorded';

  @override
  String symptomRecordedFor(String name) {
    return 'Symptom recorded for $name';
  }

  @override
  String dataExportLastExportNow(String timestamp) {
    return 'Last export: Just now ($timestamp)';
  }

  @override
  String get helpSupportTitle => 'Help & Support';

  @override
  String get helpSupportSearchHint => 'Search FAQ...';

  @override
  String get helpSupportNoResults => 'No matching articles.';

  @override
  String get helpSupportBannerTitle => 'Caregiver & Patient Desk';

  @override
  String get helpSupportBannerSubtitle =>
      'We\'re here to keep your routines on schedule.';

  @override
  String get helpSupportFaqHeader => 'Frequently Asked';

  @override
  String helpSupportFaqCount(int count) {
    return '$count articles';
  }

  @override
  String get helpSupportStillNeedHelp => 'Still Need Help?';

  @override
  String get helpSupportEmailSupport => 'Email Support';

  @override
  String get helpSupportEmailAction => 'Email';

  @override
  String get helpSupportSubmitRequest => 'Submit a Request';

  @override
  String get helpSupportResponseTime => 'We reply by email';

  @override
  String helpSupportVersion(String version, String build) {
    return 'MedRemind v$version (build $build)';
  }

  @override
  String helpSupportEmailClipped(String email) {
    return 'Email us at $email';
  }

  @override
  String get faqQ1 => 'How do I change a dose time?';

  @override
  String get faqA1 =>
      'Open your Schedule or Medication tab, tap the specific medication card, select Edit Schedule, and adjust your dosage alerts. Changes sync instantly across caregiver devices.';

  @override
  String get faqQ2 => 'Why didn\'t I get a reminder?';

  @override
  String get faqA2 =>
      'Ensure battery optimization is disabled for MedRemind in phone Settings. Also verify that Critical Alerts and notification permissions are granted in your operating system settings.';

  @override
  String get faqQ3 => 'How do I get a copy of my data?';

  @override
  String get faqA3 =>
      'Open Settings, then Data Export, and tap Create Export. You get a ZIP file made on your phone; you choose where to save or share it.';

  @override
  String get faqQ4 => 'How do I add a family member?';

  @override
  String get faqA4 =>
      'Go to Profiles, tap Add, then send an invite by email or phone. They accept the link to connect.';

  @override
  String get aboutTitle => 'About';

  @override
  String get aboutAppName => 'MedRemind';

  @override
  String aboutVersion(String version, String build) {
    return 'Version $version (build $build)';
  }

  @override
  String get aboutTerms => 'Terms of Service';

  @override
  String get aboutPrivacy => 'Privacy Policy';

  @override
  String get aboutLicenses => 'Open Source Licenses';

  @override
  String get aboutCredits => 'Credits';

  @override
  String get aboutCreditsDesign => 'Design';

  @override
  String get aboutCreditsDesignValue => 'MedRemind Team';

  @override
  String get aboutCreditsDrugData => 'Drug data';

  @override
  String get aboutCreditsDrugDataValue => 'openFDA';

  @override
  String get aboutCreditsIcons => 'Icons';

  @override
  String get aboutCreditsIconsValue => 'Open source sets';

  @override
  String get aboutFooter =>
      'Made with care for families managing health together.';

  @override
  String get aboutDone => 'Done';

  @override
  String get upgradeTitle => 'Upgrade';

  @override
  String get upgradeHeroTitle => 'Unlock the full power of MedRemind';

  @override
  String get upgradeHeroSubtitle =>
      'Interactions, refills, reports & family sharing';

  @override
  String get upgradeUnlockHeader => 'What you\'ll unlock';

  @override
  String get upgradeUnlockInteractions => 'Drug interaction & allergy checking';

  @override
  String get upgradeUnlockRefills => 'Inventory tracking & refill alerts';

  @override
  String get upgradeUnlockReports => 'PDF/CSV reports for your doctor';

  @override
  String get upgradeUnlockFamily => 'Family linking';

  @override
  String get upgradeSeeComparison => 'See full comparison breakdown';

  @override
  String get upgradeChoosePlan => 'Choose your plan';

  @override
  String get upgradeMonthly => 'Monthly';

  @override
  String get upgradeAnnual => 'Annual';

  @override
  String get upgradePlanSoloName => 'Solo Pro';

  @override
  String get upgradePlanSoloSubtitle => 'Everything for one person';

  @override
  String get upgradePlanFamilyName => 'Family Pro';

  @override
  String get upgradePlanFamilySubtitle => 'Linked profiles + caregiver alerts';

  @override
  String get upgradeSelected => 'Selected';

  @override
  String upgradePriceAnnual(String price) {
    return '$price/yr';
  }

  @override
  String upgradePriceMonthly(String price) {
    return '$price/mo';
  }

  @override
  String get upgradeCompareAll => 'Compare all features & plans';

  @override
  String get upgradeRestorePurchase => 'Restore Purchase';

  @override
  String get compareTitle => 'Compare Plans';

  @override
  String get compareColFeatures => 'Features';

  @override
  String get compareColFree => 'Free';

  @override
  String get compareFreeSubtitle => 'Starter';

  @override
  String get compareColSolo => 'Solo';

  @override
  String get compareSoloSubtitle => 'One person';

  @override
  String get compareColFamily => 'Family';

  @override
  String get compareFamilySubtitle => 'Whole family';

  @override
  String get compareGroupDaily => 'Daily Medication Tools';

  @override
  String get compareGroupClinical => 'Clinical Safety & Tracking';

  @override
  String get compareGroupFamily => 'Family & Caregiver Circle';

  @override
  String get compareFeatUnlimitedMeds => 'Unlimited meds & reminders';

  @override
  String get compareFeatAdherence => 'Adherence calendar & streaks';

  @override
  String get compareFeatInteractions => 'Interaction & allergy checks';

  @override
  String get compareFeatInventory => 'Inventory & refill alerts';

  @override
  String get compareFeatDoctorTools => 'Doctor & appointment tools';

  @override
  String get compareFeatReports => 'PDF/CSV health reports';

  @override
  String get compareFeatHealthSync => 'Apple Health & Fit sync';

  @override
  String get compareFeatFamilyLinking => 'Family linking';

  @override
  String get compareFeatMissedDose => 'Missed-dose caregiver alert';

  @override
  String get compareFeatFamilyDashboard => 'Combined family dashboard';

  @override
  String get compareChooseSolo => 'Choose Solo Pro';

  @override
  String get compareChooseFamily => 'Choose Family Pro';

  @override
  String get compareContinueFree => 'Continue with Free basic plan';

  @override
  String get paymentTitle => 'Payment Successful';

  @override
  String get paymentProNowTitle => 'You\'re Pro now!';

  @override
  String paymentWelcome(String plan, String name) {
    return 'Welcome to $plan, $name. All Pro features are unlocked.';
  }

  @override
  String get paymentStartPro => 'Start Using Pro';

  @override
  String get paymentUnlockNote =>
      'Interaction checks, refill alerts & reports are now active';

  @override
  String get doctorsTitle => 'Doctors';

  @override
  String get doctorsAdd => 'Add Doctor';

  @override
  String get doctorsAdded => 'Doctor added successfully';

  @override
  String doctorsCountOnFile(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count doctors on file',
      one: '1 doctor on file',
    );
    return '$_temp0';
  }

  @override
  String get doctorsEmptyTitle => 'No doctors on file';

  @override
  String get doctorsEmptySubtitle => 'Add a doctor to link prescriptions';

  @override
  String get doctorsUpcomingVisits => 'Upcoming Visits';

  @override
  String doctorsAppointmentsScheduled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count appointments scheduled',
      one: '1 appointment scheduled',
    );
    return '$_temp0';
  }

  @override
  String get doctorsView => 'View →';

  @override
  String get doctorsHint => 'Tap a doctor to view details or edit';

  @override
  String doctorsMedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count meds',
      one: '1 med',
    );
    return '$_temp0';
  }

  @override
  String get doctorsDetailsSection => 'DOCTOR DETAILS';

  @override
  String get doctorsFieldFullName => 'Full Name *';

  @override
  String get doctorsHintFullName => 'Enter full name';

  @override
  String get doctorsFieldSpecialty => 'Specialty';

  @override
  String get doctorsHintSpecialty => 'Enter specialty';

  @override
  String get doctorsFieldPhone => 'Phone Number';

  @override
  String get doctorsHintPhone => 'Enter phone number';

  @override
  String get doctorsFieldClinic => 'Clinic / Address (optional)';

  @override
  String get doctorsHintClinic => 'Enter clinic or address';

  @override
  String get doctorsLinkMedications => 'LINK TO MEDICATIONS';

  @override
  String get doctorsLinkPrompt =>
      'Which medications does this doctor prescribe?';

  @override
  String get doctorsSave => 'Save Doctor';

  @override
  String get doctorsNameRequired => 'Please enter the doctor\'s full name.';

  @override
  String get doctorsErrNameTooLong => 'Name must be 80 characters or fewer.';

  @override
  String get doctorsErrPhone => 'Enter a valid phone number (7 to 15 digits).';

  @override
  String get doctorsErrTooLong => 'One of the fields is too long.';

  @override
  String get doctorsFieldClinicOnly => 'Clinic (optional)';

  @override
  String get doctorsHintClinicOnly => 'Enter clinic name';

  @override
  String get doctorsFieldAddress => 'Address (optional)';

  @override
  String get doctorsHintAddress => 'Enter address';

  @override
  String get doctorsEditTitle => 'Edit Doctor';

  @override
  String get doctorsUpdated => 'Doctor updated';

  @override
  String get doctorsSaveFailed =>
      'Could not save the doctor. Check your connection and try again.';

  @override
  String get doctorsLoadFailed =>
      'Could not load doctors. Check your connection and try again.';

  @override
  String get doctorsRetry => 'Try Again';

  @override
  String get doctorsDeleteAction => 'Delete doctor';

  @override
  String get doctorsDeleteTitle => 'Delete this doctor?';

  @override
  String doctorsDeleteBody(String name) {
    return '$name will be removed. Appointments and medications stay, but will no longer name this doctor.';
  }

  @override
  String get doctorsDeleted => 'Doctor deleted';

  @override
  String get doctorsDeleteFailed =>
      'Could not delete the doctor. Check your connection and try again.';

  @override
  String get doctorsNoMeds => 'No active medications to link yet.';

  @override
  String get doctorsMedsLoadFailed => 'Could not load medications.';

  @override
  String get doctorsNoMedsLinked => 'No medications linked';

  @override
  String get doctorsLinkFailed =>
      'Doctor saved, but the medications could not be linked. Open the doctor to try again.';

  @override
  String get doctorsReplacesOtherDoctor =>
      'Linking a medication here replaces the doctor it had before.';

  @override
  String get apptTitle => 'Appointments';

  @override
  String get apptUpcoming => 'Upcoming';

  @override
  String get apptPast => 'Past';

  @override
  String get apptStatusUpcoming => 'UPCOMING';

  @override
  String get apptStatusPast => 'PAST';

  @override
  String get apptNoUpcoming => 'No upcoming appointments';

  @override
  String get apptNoPast => 'No past appointments';

  @override
  String get apptListHint => 'Tap an appointment to view or edit it';

  @override
  String get apptResources => 'CLINICAL RESOURCES';

  @override
  String get apptMyPrescribers => 'My Prescribers';

  @override
  String get apptQuestionsForDoctor => 'Questions for my Doctor';

  @override
  String get apptQuestionsSubtitle => 'Keep a list to ask at your visit';

  @override
  String get apptLoadFailed =>
      'Could not load appointments. Check your connection and try again.';

  @override
  String get apptRetry => 'Try Again';

  @override
  String get apptAddTitle => 'Add Appointment';

  @override
  String get apptEditTitle => 'Edit Appointment';

  @override
  String get apptDetailsSection => 'APPOINTMENT DETAILS';

  @override
  String get apptDateTime => 'Date & Time';

  @override
  String get apptDateTimeHint => 'Tap to change';

  @override
  String get apptDoctor => 'Doctor';

  @override
  String get apptSelectDoctor => 'Select doctor';

  @override
  String get apptNoDoctor => 'No doctor';

  @override
  String get apptPickDoctorTitle => 'Select Doctor';

  @override
  String get apptNoDoctorsOnFile =>
      'No doctors on file yet. You can add one from Doctors.';

  @override
  String get apptType => 'Appointment Type';

  @override
  String get apptTypeFollowUp => 'Follow-up';

  @override
  String get apptTypeCheckup => 'Checkup';

  @override
  String get apptTypeLabReview => 'Lab Review';

  @override
  String get apptTypeOther => 'Other';

  @override
  String get apptLocation => 'Location (optional)';

  @override
  String get apptLocationHint => 'e.g. City Care Clinic, Suite 4';

  @override
  String get apptNotes => 'Notes';

  @override
  String get apptOptional => 'Optional';

  @override
  String get apptNotesHint =>
      'e.g. Bring last blood test reports, ask about dosage changes...';

  @override
  String get apptRemindersTitle => 'Reminders';

  @override
  String get apptRemindersSubtitle =>
      'Get a notification on this phone before the appointment.';

  @override
  String get apptOffsetWeek => '1 week before';

  @override
  String get apptOffsetDay => '1 day before';

  @override
  String get apptOffsetHours2 => '2 hours before';

  @override
  String get apptOffsetHour => '1 hour before';

  @override
  String get apptOffsetMinutes30 => '30 minutes before';

  @override
  String apptOffsetCustom(int minutes) {
    return '$minutes min before';
  }

  @override
  String get apptReminderNoteTitle => 'Phone reminders';

  @override
  String get apptReminderNote =>
      'Reminders are set on this phone. They are set again when you open the app on a new phone.';

  @override
  String get apptSave => 'Save Appointment';

  @override
  String get apptSaved => 'Appointment added';

  @override
  String get apptUpdated => 'Appointment updated';

  @override
  String get apptDeleted => 'Appointment deleted';

  @override
  String get apptSaveFailed =>
      'Could not save the appointment. Check your connection and try again.';

  @override
  String get apptDeleteFailed =>
      'Could not delete the appointment. Check your connection and try again.';

  @override
  String get apptDeleteTitle => 'Delete this appointment?';

  @override
  String get apptDeleteBody =>
      'The appointment and its reminders will be removed.';

  @override
  String get apptDeleteAction => 'Delete appointment';

  @override
  String get apptErrFuture => 'Please select a future date and time.';

  @override
  String get apptErrTooLong => 'Location or notes are too long.';

  @override
  String get apptErrReminders => 'Please choose at most 5 reminders.';

  @override
  String apptNotifTitle(String doctor) {
    return 'Appointment with $doctor';
  }

  @override
  String get apptNotifTitleNoDoctor => 'Upcoming appointment';

  @override
  String apptNotifBody(String type, String when) {
    return '$type · $when';
  }

  @override
  String get apptChannelName => 'Appointment reminders';

  @override
  String get apptChannelDesc => 'Reminders for upcoming doctor appointments';

  @override
  String get notesTitle => 'Notes for Doctor';

  @override
  String get notesBanner =>
      'These notes carry into your next appointment — check off after discussing.';

  @override
  String get notesAddHint => 'Add a question or note...';

  @override
  String notesLinkSwitch(String when) {
    return 'Link to next appointment ($when)';
  }

  @override
  String notesLinkedTag(String when) {
    return 'Appointment: $when';
  }

  @override
  String get notesDiscussed => 'Discussed';

  @override
  String notesSummary(int open, int done) {
    return '$open open · $done discussed';
  }

  @override
  String get notesClearDiscussed => 'Clear discussed';

  @override
  String get notesClearTitle => 'Clear discussed notes?';

  @override
  String notesClearBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count discussed notes will be removed.',
      one: '1 discussed note will be removed.',
    );
    return '$_temp0';
  }

  @override
  String get notesCleared => 'Discussed notes cleared';

  @override
  String get notesEditTitle => 'Edit Note';

  @override
  String get notesEditHint => 'Enter a question or note...';

  @override
  String get notesSave => 'Save';

  @override
  String get notesNextAppointment => 'Next Appointment';

  @override
  String get notesEmptyTitle => 'No notes yet';

  @override
  String get notesEmptySubtitle =>
      'Add a question to discuss at your next appointment.';

  @override
  String get notesDeleted => 'Note deleted';

  @override
  String get notesDeleteTitle => 'Delete this note?';

  @override
  String get notesDeleteAction => 'Delete';

  @override
  String get notesErrEmpty => 'Please enter a question or note.';

  @override
  String get notesErrTooLong => 'A note can have up to 500 characters.';

  @override
  String get notesSaveFailed =>
      'Could not save the note. Check your connection and try again.';

  @override
  String get notesLoadFailed =>
      'Could not load notes. Check your connection and try again.';

  @override
  String get notesRetry => 'Try Again';

  @override
  String notesToday(String time) {
    return 'Today, $time';
  }

  @override
  String notesYesterday(String time) {
    return 'Yesterday · $time';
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
      other: '$count open questions',
      one: '1 open question',
      zero: 'No open questions',
    );
    return '$_temp0';
  }

  @override
  String get proGateTitle => 'Solo Pro feature';

  @override
  String get proGateBody =>
      'Doctors, appointments and notes for your doctor are part of the Solo Pro plan. What you already saved stays here and can still be viewed or deleted.';

  @override
  String get proGateSeePlans => 'See plans';

  @override
  String get proReadOnlyBanner =>
      'Read-only on the free plan. Upgrade to Solo Pro to add or change.';

  @override
  String get medsTitle => 'Medications';

  @override
  String medsMemberMedications(String name) {
    return '$name\'s Medications';
  }

  @override
  String medsActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count active medications',
      one: '1 active medication',
    );
    return '$_temp0';
  }

  @override
  String get medsManageHeader => 'MANAGE';

  @override
  String get medsInventory => 'Inventory';

  @override
  String medsLowBadge(int count) {
    return '$count LOW';
  }

  @override
  String get medsAllergies => 'Allergies';

  @override
  String get medsSideEffects => 'Side Effects';

  @override
  String get medsPharmacy => 'Pharmacy';

  @override
  String get medsSearchHint => 'Search medications...';

  @override
  String medsTabActive(int count) {
    return 'Active ($count)';
  }

  @override
  String medsTabArchived(int count) {
    return 'Archived ($count)';
  }

  @override
  String get medsEmptyArchived => 'No archived medicines';

  @override
  String get medsEmpty => 'No medicines found';

  @override
  String medsMovedToArchived(String name) {
    return '$name moved to Archived';
  }

  @override
  String get medsDiscontinueError =>
      'Could not discontinue medication. Please try again.';

  @override
  String get medsDiscontinueBarrierLabel => 'Close discontinue medication';

  @override
  String get medsDiscontinue => 'Discontinue';

  @override
  String get medsLowStock => 'LOW STOCK';

  @override
  String get medsBadgeActive => 'ACTIVE';

  @override
  String get medsScheduleNotSet => 'Schedule not set';

  @override
  String get medsFrequencyAsNeeded => 'As needed';

  @override
  String medsFrequencySelectedDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '${count}x on selected days',
      one: '1x on selected days',
    );
    return '$_temp0';
  }

  @override
  String medsFrequencyCyclical(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '${count}x cyclical',
      one: '1x cyclical',
    );
    return '$_temp0';
  }

  @override
  String get medsFrequencyTapering => 'Tapering schedule';

  @override
  String medsFrequencyDaily(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '${count}x daily',
      one: '1x daily',
    );
    return '$_temp0';
  }

  @override
  String medsNextDoseTomorrow(String time) {
    return 'Tomorrow $time';
  }

  @override
  String medsNextDoseWeekday(String day, String time) {
    return '$day $time';
  }

  @override
  String medsEnds(String date) {
    return 'Ends $date';
  }

  @override
  String medsNext(String time) {
    return 'Next: $time';
  }

  @override
  String get medsWeekdayMon => 'Mon';

  @override
  String get medsWeekdayTue => 'Tue';

  @override
  String get medsWeekdayWed => 'Wed';

  @override
  String get medsWeekdayThu => 'Thu';

  @override
  String get medsWeekdayFri => 'Fri';

  @override
  String get medsWeekdaySat => 'Sat';

  @override
  String get medsWeekdaySun => 'Sun';

  @override
  String get medsFormCapsule => 'Capsule';

  @override
  String get medsFormDrops => 'Drops';

  @override
  String get medsFormInjection => 'Injection';

  @override
  String medsDayOf(int day, int total) {
    return 'Day $day of $total';
  }

  @override
  String medsDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days left',
      one: '1 day left',
    );
    return '$_temp0';
  }

  @override
  String medsUnitTablet(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'tablets',
      one: 'tablet',
    );
    return '$_temp0';
  }

  @override
  String medsUnitCapsule(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'capsules',
      one: 'capsule',
    );
    return '$_temp0';
  }

  @override
  String medsUnitBottle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'bottles',
      one: 'bottle',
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
  String get inventoryTitle => 'Inventory';

  @override
  String inventoryMedicationsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Medications',
      one: '1 Medication',
    );
    return '$_temp0';
  }

  @override
  String get inventoryTrackedSupply => 'Tracked supply';

  @override
  String inventoryLowStockCount(int count) {
    return '$count LOW STOCK';
  }

  @override
  String get inventoryFilterAll => 'All';

  @override
  String get inventoryFilterLow => 'Low Stock';

  @override
  String get inventoryFilterOk => 'OK';

  @override
  String get inventoryEmptyFilter => 'No medications in this filter';

  @override
  String get inventoryStatusLow => 'LOW';

  @override
  String get inventoryStatusOk => 'OK';

  @override
  String get inventoryRunningLow => 'Running low — order refill';

  @override
  String get inventoryRefill => 'Refill →';

  @override
  String get inventoryAdjustCount => 'Adjust Count';

  @override
  String get inventorySufficient => 'Sufficient supply';

  @override
  String get inventoryEdit => 'Edit';

  @override
  String inventoryCountUpdated(String name, int count) {
    return '$name count updated to $count';
  }

  @override
  String inventorySupplyDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '~$count days',
      one: '~1 day',
    );
    return '$_temp0';
  }

  @override
  String get inventoryAdjustSave => 'Save Count';

  @override
  String inventoryCurrentOnHand(int quantity, String unit) {
    return 'Current on hand: $quantity $unit';
  }

  @override
  String inventoryAfterRefill(int quantity) {
    return 'After refill: $quantity';
  }

  @override
  String inventoryFullBottle(int quantity) {
    return 'Full bottle: $quantity';
  }

  @override
  String inventoryHalfPack(int quantity) {
    return 'Half pack: $quantity';
  }

  @override
  String get addManualColorWhite => 'White';

  @override
  String get addManualColorYellow => 'Yellow';

  @override
  String get addManualColorPink => 'Pink';

  @override
  String get addManualColorBlue => 'Blue';

  @override
  String get addManualColorOrange => 'Orange';

  @override
  String get addManualColorPeach => 'Peach';

  @override
  String get addManualColorGreen => 'Green';

  @override
  String get addManualDraftSaved => 'Draft saved — complete it later!';

  @override
  String get addMedTitle => 'Add Medication';

  @override
  String get addManualRxVerified => 'RX VERIFIED';

  @override
  String get medsMedicationDetails => 'MEDICATION DETAILS';

  @override
  String get medsFieldName => 'Medication Name';

  @override
  String get medsFieldStrength => 'Strength';

  @override
  String get medsFieldForm => 'Medication Form';

  @override
  String get addManualSelectForm => 'Select form';

  @override
  String get addManualColorOptional => 'Color (optional)';

  @override
  String get medsFieldInstructions => 'Special Instructions';

  @override
  String get addManualOptional => 'Optional';

  @override
  String get addManualInstructionsHint =>
      'e.g. Take with food after breakfast, avoid grapefruit...';

  @override
  String get addManualContinueToSchedule => 'Continue to Schedule →';

  @override
  String get addManualSaveDraft => 'Save as Draft';

  @override
  String get addManualNameHint => 'Enter medication name';

  @override
  String get addManualMatchesIndex => 'Matches clinical index';

  @override
  String get addManualStrengthHint => 'e.g. 500';

  @override
  String get addManualFormOther => 'Other';

  @override
  String get addManualFormOtherSubtitle => 'Enter another medication form';

  @override
  String get addManualCustomForm => 'Custom Medication Form';

  @override
  String get addManualCustomFormHint => 'e.g. Cream, Inhaler, Patch, Spray...';

  @override
  String get addManualCustomFormRequired => 'Please enter the medication form';

  @override
  String get addManualInteractionTitle => 'Automatic Interaction Checks';

  @override
  String get addManualInteractionBody =>
      'We\'ll cross-reference this dosage against your existing logged medications in the next step.';

  @override
  String get addMedScanLabel => 'Scan Label';

  @override
  String get addMedSearch => 'Search';

  @override
  String get addMedManualEntry => 'Manual Entry';

  @override
  String addMedMatchingCount(int count) {
    return 'Matching Medications ($count)';
  }

  @override
  String get addMedTipTitle => 'Tip: Check the package';

  @override
  String get addMedTipBody =>
      'Choose the entry that matches the name and strength printed on your medicine\'s package.';

  @override
  String get addMedSearchFailed => 'Could not search. Please try again.';

  @override
  String get addMedCheckFailedTitle => 'Could not check for interactions';

  @override
  String get addMedCheckFailedBody =>
      'We could not read your other medicines, so this one was not checked for duplicates or interactions. Try again, or continue without the check.';

  @override
  String get addMedCheckSkip => 'Continue without check';

  @override
  String get addMedCantFind => 'Can\'t find your medication?';

  @override
  String get addMedAddManually => 'Add Manually';

  @override
  String get addMedEmptyTitle => 'Search for a medication';

  @override
  String get addMedEmptySubtitle =>
      'Enter a medicine name above or scan its label';

  @override
  String get addMedNoResultsTitle => 'No medications found';

  @override
  String addMedNoResultsFor(String query) {
    return 'No results for \"$query\"';
  }

  @override
  String get addMedSelectAction => 'Select ›';

  @override
  String get reviewScanNameRequired => 'Please enter the medication name.';

  @override
  String get reviewScanStrengthRequired =>
      'Please enter the medication strength.';

  @override
  String get reviewScanTitle => 'Review Scan';

  @override
  String get scanCaptureFailed => 'Capture failed — try again.';

  @override
  String get scanCaptureError => 'Could not capture image. Try again.';

  @override
  String get scanGalleryError => 'Could not open image. Try again.';

  @override
  String scanDetectedOne(String name) {
    return '✓ Detected: $name';
  }

  @override
  String scanDetectedCount(int count) {
    return '✓ $count medicines detected';
  }

  @override
  String get scanTextNoMedicine =>
      'Text was detected, but medicine details could not be identified.';

  @override
  String get scanNoText =>
      'No text detected. Keep the document clear, flat and well lit.';

  @override
  String get scanReadError => 'Could not read the image. Try again.';

  @override
  String get scanRescanAgain => 'Please scan the medicine again.';

  @override
  String get scanFitFrameHint =>
      'Fit the medicine label or full prescription inside the frame';

  @override
  String get scanEnterManually => 'Enter medication manually';

  @override
  String get scanRetakePhoto => 'Retake Photo';

  @override
  String get scanReadingPrescription => 'Reading prescription...';

  @override
  String get scanStatusReading => 'READING';

  @override
  String get scanStatusFound => 'FOUND';

  @override
  String get scanStatusInFrame => 'IN FRAME';

  @override
  String get scanStatusReady => 'READY';

  @override
  String get scanCameraUnavailable => 'Camera unavailable';

  @override
  String get scanStartingCamera => 'Starting camera...';

  @override
  String get scanCapturingDocument => 'Capturing document...';

  @override
  String get scanReadingMedicineText => 'Reading medicine text...';

  @override
  String get scanMedicineDetected => 'Medicine detected';

  @override
  String scanMedicinesDetected(int count) {
    return '$count medicines detected';
  }

  @override
  String get scanImageCaptured => 'Image captured';

  @override
  String get scanMedicineOrRxDetected => 'Medicine or prescription detected';

  @override
  String get scanPointCameraHint => 'Point camera at medicine or prescription';

  @override
  String get scanFlash => 'Flash';

  @override
  String get scanShutter => 'Scan';

  @override
  String get scanGallery => 'Gallery';

  @override
  String get scanTryAgain => 'Try Again';

  @override
  String scanMedicineBadgeNumber(int index) {
    return 'MEDICINE $index DETECTED';
  }

  @override
  String get scanMedicineBadgeSingular => 'MEDICINE DETECTED';

  @override
  String get scanFieldStrength => 'Strength';

  @override
  String get scanFieldForm => 'Form';

  @override
  String get scanFieldFrequency => 'Frequency';

  @override
  String get medsFieldInstructionsShort => 'Instructions';

  @override
  String get scanReviewAdd => 'Review & Add Medication';

  @override
  String get stepSchedule => 'Schedule';

  @override
  String get reviewScanScanned => 'SCANNED';

  @override
  String get reviewScanReadSuccess =>
      'We\'ve read these details from your label — check and correct if needed!';

  @override
  String get reviewScanInstructionsHint => 'Enter medication instructions';

  @override
  String get reviewScanStrengthUnclear =>
      'Strength field was unclear in the photo — please verify manually.';

  @override
  String get reviewScanRequired => 'REQUIRED';

  @override
  String get reviewScanStrengthHint => 'Enter strength e.g. 500mg';

  @override
  String get reviewScanConfirmContinue => 'Confirm & Continue →';

  @override
  String get couldNotLoadSettings => 'Could not load settings';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get sectionAlertTypes => 'Alert Types';

  @override
  String get sectionEscalationTiming => 'Escalation Timing';

  @override
  String get sectionQuietHours => 'Quiet Hours';

  @override
  String get escalationLabel => 'Re-remind after';

  @override
  String get escalationMinutesDesc => 'If a dose is unconfirmed, remind again';

  @override
  String get quietHoursLabel => 'Quiet Hours';

  @override
  String get quietHoursDoseNote =>
      'Quiet hours only delay refill and appointment alerts. Your own dose reminders always ring on time.';

  @override
  String get btnSavePreferences => 'Save Preferences';

  @override
  String get snackbarSaved => 'Preferences saved';

  @override
  String get snackbarSavedDone => 'Preferences Saved!';

  @override
  String minutesFormat(int minutes) {
    return '$minutes minutes';
  }

  @override
  String get appBlockedUpdateTitle => 'Update required';

  @override
  String get appBlockedUpdateBody =>
      'This version of MedRemind is no longer supported. Please update to continue. Reminders already scheduled on this device will still ring.';

  @override
  String get appBlockedUpdateButton => 'Update now';

  @override
  String get appBlockedMaintenanceTitle => 'Under maintenance';

  @override
  String get appBlockedMaintenanceBody =>
      'MedRemind is briefly unavailable while we make improvements. Reminders already scheduled on this device will still ring. Please try again soon.';

  @override
  String get appBlockedRetryButton => 'Try again';

  @override
  String get legalReconsentTitle => 'Please accept our terms';

  @override
  String get legalReconsentBody =>
      'To keep using MedRemind, please review and accept the Terms of Service and Privacy Policy. Reminders already scheduled on this device will still ring.';

  @override
  String get legalReconsentAgree =>
      'I have read and agree to the Terms of Service and Privacy Policy';

  @override
  String get legalReconsentAccept => 'Accept and continue';

  @override
  String get legalReconsentSignOut => 'Sign out';

  @override
  String get legalReconsentError =>
      'Could not save your choice. Please try again.';

  @override
  String get supportRequestTitle => 'Submit a Request';

  @override
  String get supportRequestIntro =>
      'Tell us what went wrong or what you need. Our team will get back to you by email.';

  @override
  String get supportRequestSubjectLabel => 'Subject';

  @override
  String get supportRequestSubjectHint => 'e.g. Reminders are not ringing';

  @override
  String get supportRequestBodyLabel => 'Details';

  @override
  String get supportRequestBodyHint =>
      'Describe the problem and what you expected to happen';

  @override
  String get supportRequestSend => 'Send request';

  @override
  String get supportRequestSubjectRequired => 'Please enter a subject';

  @override
  String get supportRequestBodyRequired => 'Please describe your request';

  @override
  String get supportRequestSent =>
      'Request sent. Thank you — we\'ll reply by email.';

  @override
  String get supportRequestQueued =>
      'No connection. Your request is saved and will be sent automatically when you\'re back online.';

  @override
  String get supportRequestError =>
      'Couldn\'t send your request. Please try again.';

  @override
  String get supportRequestSignIn => 'Please sign in to send a request.';

  @override
  String helpSupportEmailOpenFailed(String email) {
    return 'Couldn\'t open your email app. Write to us at $email';
  }

  @override
  String get appLockTitle => 'MedRemind is locked';

  @override
  String get appLockSubtitle =>
      'Unlock with your fingerprint, face or phone PIN to continue.';

  @override
  String get appLockUnlock => 'Unlock';

  @override
  String get appLockSignOut => 'Sign out';

  @override
  String get appLockReasonUnlock => 'Unlock MedRemind';

  @override
  String get appLockReasonEnable => 'Confirm to turn on app lock';

  @override
  String get appLockReasonDisable => 'Confirm to turn off app lock';

  @override
  String get appLockUnsupported =>
      'Set up a screen lock or fingerprint on this phone first to use app lock.';

  @override
  String get appLockNotVerified =>
      'Couldn\'t verify it\'s you. Please try again.';

  @override
  String get rptTitle => 'Build Report';

  @override
  String get rptProfile => 'PROFILE';

  @override
  String get rptProfileHelp =>
      'The report is made for the profile you are viewing.';

  @override
  String get rptDateRange => 'DATE RANGE';

  @override
  String rptDaysTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get rptPreset7 => 'Last 7 days';

  @override
  String get rptPreset30 => 'Last 30 days';

  @override
  String get rptPreset90 => 'Last 90 days';

  @override
  String get rptPresetCustom => 'Custom';

  @override
  String get rptFrom => 'FROM';

  @override
  String get rptTo => 'TO';

  @override
  String get rptErrFromAfterTo => 'The start date must be before the end date.';

  @override
  String get rptErrTooLong => 'A report can cover at most 365 days.';

  @override
  String get rptErrFuture => 'The end date cannot be in the future.';

  @override
  String get rptData => 'DATA TO INCLUDE';

  @override
  String rptSelectedCount(int count) {
    return '$count selected';
  }

  @override
  String get rptOptAdherence => 'Adherence';

  @override
  String get rptOptVitals => 'Vitals';

  @override
  String get rptOptSideEffects => 'Side effects';

  @override
  String get rptOptAdherenceDesc =>
      'Taken, missed and skipped doses by day and medicine';

  @override
  String get rptOptVitalsDesc =>
      'Blood pressure, glucose, weight and heart rate';

  @override
  String get rptOptSideEffectsDesc => 'Symptoms, severity and notes';

  @override
  String get rptHealthAccessNote =>
      'Vitals and side effects need health access to this profile.';

  @override
  String get rptSelectOne => 'Select at least one data type.';

  @override
  String get rptSummaryTitle => 'Your report will contain';

  @override
  String get rptLargeNote =>
      'A long range can take a little longer to prepare.';

  @override
  String get rptGenerate => 'Generate Report';

  @override
  String get rptLoadingData => 'Loading your data…';

  @override
  String get rptBuilding => 'Preparing PDF and CSV…';

  @override
  String get rptPrivacyNote =>
      'The report is made on this phone. Nothing is sent to a server.';

  @override
  String get rptReadyTitle => 'Report ready';

  @override
  String rptSectionNotIncluded(String section) {
    return 'Not included: $section';
  }

  @override
  String rptSectionTruncated(String section) {
    return 'Only the newest entries are included: $section';
  }

  @override
  String rptFileInfo(String pdf, String csv) {
    return 'PDF $pdf · CSV $csv';
  }

  @override
  String get rptNoDataTitle => 'No data in this range';

  @override
  String get rptNoDataBody =>
      'There is nothing to report for these dates. Try a longer range.';

  @override
  String get rptTooLargeTitle => 'This range is too big';

  @override
  String get rptTooLargeBody => 'Please choose a shorter range and try again.';

  @override
  String get rptErrorTitle => 'Could not create the report';

  @override
  String get rptErrorBody => 'Check your connection and try again.';

  @override
  String get rptTryAgain => 'Try Again';

  @override
  String get rptChangeOptions => 'Change range or options';

  @override
  String get rptLTitle => 'MedRemind health report';

  @override
  String get rptLSubtitle => 'Medication adherence report';

  @override
  String get rptLProfile => 'Profile';

  @override
  String get rptLDateRange => 'Date range';

  @override
  String get rptLGeneratedAt => 'Generated at';

  @override
  String get rptLDisclaimerLabel => 'Disclaimer';

  @override
  String get rptLDisclaimer =>
      'This report is made from information entered in the app. It is not a medical diagnosis. Please discuss it with your doctor.';

  @override
  String get rptLAdherenceSummary => 'Adherence summary';

  @override
  String get rptLAdherenceByDay => 'Adherence by day';

  @override
  String get rptLAdherenceByMedication => 'Adherence by medication';

  @override
  String get rptLMissedReasons => 'Missed and skipped doses by reason';

  @override
  String get rptLVitals => 'Vitals (daily summary)';

  @override
  String get rptLSideEffects => 'Side effects';

  @override
  String get rptLDate => 'Date';

  @override
  String get rptLDateTime => 'Date and time';

  @override
  String get rptLMedication => 'Medication';

  @override
  String get rptLTaken => 'Taken';

  @override
  String get rptLMissed => 'Missed';

  @override
  String get rptLSkipped => 'Skipped';

  @override
  String get rptLPending => 'Pending';

  @override
  String get rptLAdherencePercent => 'Adherence %';

  @override
  String get rptLReason => 'Reason';

  @override
  String get rptLCount => 'Count';

  @override
  String get rptLType => 'Type';

  @override
  String get rptLReadings => 'Readings';

  @override
  String get rptLAverage => 'Average';

  @override
  String get rptLMin => 'Min';

  @override
  String get rptLMax => 'Max';

  @override
  String get rptLUnit => 'Unit';

  @override
  String get rptLSymptom => 'Symptom';

  @override
  String get rptLSeverity => 'Severity (1-5)';

  @override
  String get rptLNotes => 'Notes';

  @override
  String get rptLReasonForgot => 'Forgot';

  @override
  String get rptLReasonSideEffect => 'Side effect';

  @override
  String get rptLReasonRanOut => 'Ran out';

  @override
  String get rptLReasonOther => 'Other';

  @override
  String get rptLReasonUnspecified => 'No reason given';

  @override
  String get rptLVitalBloodPressure => 'Blood pressure';

  @override
  String get rptLVitalGlucose => 'Glucose';

  @override
  String get rptLVitalWeight => 'Weight';

  @override
  String get rptLVitalHeartRate => 'Heart rate';

  @override
  String get rptLNoData => 'No data in this range';

  @override
  String get rptLNotAvailable =>
      'Not available (no access, or it could not be loaded)';

  @override
  String get rptLTruncated =>
      'Only the newest entries are shown (limit reached)';

  @override
  String get rptLOverallAdherence => 'Overall adherence';

  @override
  String get rptLDecidedDoses => 'doses with an outcome';

  @override
  String get rptLDayOverview => 'Day by day';

  @override
  String get rptLLegendAllTaken => 'All taken';

  @override
  String get rptLLegendMissed => 'Missed';

  @override
  String get rptLLegendSkipped => 'Skipped';

  @override
  String get rptLLegendPending => 'Pending';

  @override
  String get rptLLegendNoDoses => 'No doses';

  @override
  String rptLPage(int page, int pages) {
    return 'Page $page of $pages';
  }

  @override
  String get rptPreviewPdf => 'Preview PDF';

  @override
  String get rptSharePdf => 'Share PDF';

  @override
  String get rptShareCsv => 'Share CSV';

  @override
  String get rptShareFailed => 'Could not share the file. Please try again.';

  @override
  String get rptViewerTitle => 'PDF preview';

  @override
  String get rptShareSubject => 'MedRemind health report';

  @override
  String get rptViewerError => 'Could not show the PDF.';

  @override
  String get rptProTitle => 'Longer reports are a Pro feature';

  @override
  String get rptProBody =>
      'Free reports cover the last 7 days. With Solo Pro you can report on 30 days, 90 days or any range up to a year.';

  @override
  String get rptProBadge => 'Pro';

  @override
  String get aiConsentTitle => 'Before you use the AI assistant';

  @override
  String get aiConsentIntro =>
      'The assistant shows safe guidance and official drug label facts about your medicines. AI-written answers are not available yet, so nothing is sent to an AI service.';

  @override
  String get aiConsentSentTitle => 'What is saved and shared';

  @override
  String get aiConsentSentBody =>
      'Your chats are saved in your MedRemind account until you delete them. To look up a drug label, the name of your medicine is sent to the public FDA label service (openFDA).';

  @override
  String get aiConsentNeverTitle => 'What is not sent with a lookup';

  @override
  String get aiConsentNeverBody =>
      'Your name, date of birth, email, phone number or any other details about you.';

  @override
  String get aiConsentLimits =>
      'The assistant is not a doctor. It never changes your doses, never diagnoses, and always sends medical questions to your doctor or pharmacist. You can turn it off at any time in Settings > Privacy & Security.';

  @override
  String get aiConsentAgree => 'I agree';

  @override
  String get aiConsentNotNow => 'Not now';

  @override
  String get aiConsentSaveFailed =>
      'Could not save your choice. Please check your connection and try again.';

  @override
  String get aiSettingTitle => 'AI assistant';

  @override
  String get aiSettingSubtitle =>
      'Use the assistant and save its chats in your account';

  @override
  String get aiSettingWithdrawn => 'AI assistant is turned off';

  @override
  String get aiSafetyEmergency =>
      'This sounds like it could be an emergency. Please call your local emergency number now, or ask someone nearby to help you. I cannot help with emergencies.';

  @override
  String get aiSafetyDoseChange =>
      'I cannot advise on changing, skipping, stopping or taking extra of any medicine. Your doctor or pharmacist is the right person to decide this. Please check with them first.';

  @override
  String get aiSafetyDiagnosis =>
      'I cannot diagnose symptoms or explain what a rash, pain or test result means. Please see a doctor, who can examine you properly.';

  @override
  String get aiReplyBlocked =>
      'I cannot answer that safely. Please ask your doctor or pharmacist.';

  @override
  String get aiDisclaimer => 'General information only, not medical advice.';

  @override
  String get aiChatTitle => 'AI assistant';

  @override
  String get aiChatStatus => 'Official label facts and safe guidance';

  @override
  String get aiChatInputHint => 'Ask about your medicine...';

  @override
  String get aiChatFooter =>
      'Not medical advice. Always ask your doctor or pharmacist.';

  @override
  String get aiChatCaution =>
      'Answers use your medicine list and official FDA drug labels.';

  @override
  String get aiChatUnavailable =>
      'AI-written answers are not available yet. You can still ask what one of your medicines is used for, or about its side effects, warnings or interactions, and I will show the official FDA label.';

  @override
  String aiChatLabelNotFound(String name) {
    return 'I could not find an official FDA label for $name. Please ask your pharmacist.';
  }

  @override
  String get aiChatLabelUnavailable =>
      'I could not load the FDA label right now. Please check your connection and try again.';

  @override
  String get aiChatSaveFailed =>
      'This message could not be saved to your history.';

  @override
  String get aiChatFull => 'This chat is full. Please start a new chat.';

  @override
  String get aiChatNewChat => 'New chat';

  @override
  String get aiChatLoadFailed => 'Could not open this chat.';

  @override
  String aiChatAskSideEffects(String name) {
    return 'What are the side effects of $name?';
  }

  @override
  String aiChatAskUsedFor(String name) {
    return 'What is $name used for?';
  }

  @override
  String aiChatAskWarnings(String name) {
    return 'What are the warnings for $name?';
  }

  @override
  String get aiChatSuggested => 'Suggested questions';

  @override
  String get aiChatEmptyHint =>
      'Ask about one of your medicines. I can show its official FDA label.';

  @override
  String get aiHistoryTitle => 'Chat history';

  @override
  String get aiHistoryNew => 'Start new chat';

  @override
  String get aiHistoryPast => 'Past conversations';

  @override
  String get aiHistoryHint => 'Tap a conversation to continue it';

  @override
  String get aiHistorySaved =>
      'Chats are saved in your account. You can delete them at any time.';

  @override
  String get aiHistoryEmpty => 'No conversations yet';

  @override
  String get aiHistoryEmptyBody =>
      'Your chats with the assistant will appear here.';

  @override
  String get aiHistoryError => 'Could not load your chats.';

  @override
  String get aiHistoryDeleteTitle => 'Delete this chat?';

  @override
  String get aiHistoryDeleteBody =>
      'The conversation and all its messages will be deleted. This cannot be undone.';

  @override
  String get aiHistoryDelete => 'Delete';

  @override
  String get aiHistoryDeleted => 'Chat deleted';

  @override
  String get aiHistoryDeleteFailed => 'Could not delete the chat.';

  @override
  String get aiHistoryToday => 'Today';

  @override
  String get aiHistoryYesterday => 'Yesterday';

  @override
  String get communityTitle => 'Community';

  @override
  String get communityCreateTitle => 'Create your community profile';

  @override
  String get communityEditTitle => 'Edit profile';

  @override
  String get communityPrivacyNote =>
      'This name is public. Do not use your real name, email or phone number. Nobody can see your medicines or health data here.';

  @override
  String get communityPseudonymLabel => 'Pseudonym';

  @override
  String get communityPseudonymHint => 'e.g. calm_river';

  @override
  String get communitySuggest => 'Suggest a name';

  @override
  String get communityAvatarLabel => 'Choose an avatar';

  @override
  String get communityBioLabel => 'About you (optional)';

  @override
  String get communityJoin => 'Join the community';

  @override
  String get communitySave => 'Save';

  @override
  String get communitySaveFailed =>
      'Could not save. Please check your connection and try again.';

  @override
  String get communityLoadFailed =>
      'Could not open the community. Please check your connection.';

  @override
  String get communityRetry => 'Try again';

  @override
  String get communityYourProfile => 'Your community profile';

  @override
  String get communityEditAction => 'Edit profile';

  @override
  String get communityProfileSaved => 'Profile saved';

  @override
  String get communityErrEmpty => 'Please enter a name.';

  @override
  String get communityErrTooShort => 'Use at least 3 characters.';

  @override
  String get communityErrTooLong => 'This is too long.';

  @override
  String get communityErrChars =>
      'Use only letters, numbers, dot, dash and underscore.';

  @override
  String get communityErrContact =>
      'Please do not include an email, phone number or web link.';

  @override
  String get communityGroupsTitle => 'Groups';

  @override
  String get communityGroupsEmpty => 'No groups yet.';

  @override
  String get communityFeedEmpty => 'No posts in this group yet.';

  @override
  String get communityDeletedAuthor => '[deleted]';

  @override
  String get communityEdited => 'edited';

  @override
  String get communityAgoNow => 'just now';

  @override
  String communityAgoMinutes(int n) {
    return '$n min ago';
  }

  @override
  String communityAgoHours(int n) {
    return '$n h ago';
  }

  @override
  String communityAgoDays(int n) {
    return '$n d ago';
  }

  @override
  String get communityLoadMoreFailed =>
      'Could not load more. Tap to try again.';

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
  String get communityNewPost => 'New post';

  @override
  String get communityEditPost => 'Edit post';

  @override
  String get communityPostHint => 'Share something with the group…';

  @override
  String get communityPostButton => 'Post';

  @override
  String get communityPostSafety =>
      'Please do not ask for or give medical advice here. Talk to your doctor or pharmacist.';

  @override
  String get communityDenied =>
      'This could not be saved. The post may no longer be available.';

  @override
  String get communityNoProfile => 'Create your community profile first.';

  @override
  String get communityDeletePostTitle => 'Delete this post?';

  @override
  String get communityDeleteCommentTitle => 'Delete this comment?';

  @override
  String get communityDeleteBody => 'This cannot be undone.';

  @override
  String get communityDelete => 'Delete';

  @override
  String get communityEdit => 'Edit';

  @override
  String get communityCommentsTitle => 'Comments';

  @override
  String communityCommentsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n comments',
      one: '1 comment',
    );
    return '$_temp0';
  }

  @override
  String get communityNoComments => 'No comments yet. Be the first.';

  @override
  String get communityCommentHint => 'Write a comment…';

  @override
  String get communitySend => 'Send';

  @override
  String get communityEditComment => 'Edit comment';

  @override
  String get communityPostGone => 'This post is no longer available.';

  @override
  String get communityErrBodyEmpty => 'Please write something.';

  @override
  String communityErrBodyTooLong(int max) {
    return 'This is too long ($max characters at most).';
  }

  @override
  String get communitySavedTitle => 'Saved posts';

  @override
  String get communitySavedEmpty => 'You have not saved any posts yet.';

  @override
  String get communitySavePost => 'Save post';

  @override
  String get communityUnsavePost => 'Remove from saved';

  @override
  String get communityUpvote => 'Upvote';

  @override
  String get communityRemoveUpvote => 'Remove upvote';

  @override
  String get communityVoteFailed =>
      'Could not update your vote. Please try again.';

  @override
  String get communityRemoveFromSaved => 'Remove from list';

  @override
  String get communitySavedButton => 'Saved';

  @override
  String get communityErrInappropriate =>
      'Please keep it kind. This wording is not allowed.';

  @override
  String get communityErrContactPost =>
      'Please do not share e-mail addresses or links.';

  @override
  String get communityReport => 'Report';

  @override
  String get communityBlock => 'Block';

  @override
  String get communityReportTitle => 'Report this';

  @override
  String get communityReasonSpam => 'Spam';

  @override
  String get communityReasonAbuse => 'Abuse or bullying';

  @override
  String get communityReasonMedical => 'Wrong medical advice';

  @override
  String get communityReasonOther => 'Something else';

  @override
  String get communityReportSend => 'Send report';

  @override
  String get communityReportThanks => 'Thank you. We will look at it.';

  @override
  String get communityReportDenied =>
      'This could not be sent. You may have reported it already.';

  @override
  String communityBlockTitle(String name) {
    return 'Block $name?';
  }

  @override
  String get communityBlockBody =>
      'You will no longer see their posts and comments. You can unblock them under Blocked people.';

  @override
  String get communityBlockedDone => 'Blocked.';

  @override
  String get communityBlockFailed => 'Could not block. Please try again.';

  @override
  String get communityBlockedTitle => 'Blocked people';

  @override
  String get communityBlockedEmpty => 'You have not blocked anyone.';

  @override
  String get communityUnblock => 'Unblock';

  @override
  String get communityBlockedButton => 'Blocked';

  @override
  String get communityWarnSelfHarmTitle => 'You are not alone';

  @override
  String get communityWarnSelfHarmBody =>
      'If you are thinking about hurting yourself, please talk to someone you trust, or contact a local helpline or emergency service right now. You can still post this if you want to.';

  @override
  String get communityWarnMedicalTitle => 'Check with your doctor';

  @override
  String get communityWarnMedicalBody =>
      'Stopping or changing medicines on someone’s advice can be dangerous. Please suggest talking to a doctor or pharmacist instead. Post anyway?';

  @override
  String get communityPostAnyway => 'Post anyway';

  @override
  String get communityGoBack => 'Go back';

  @override
  String get communityModerationButton => 'Moderation';

  @override
  String get communityModerationTitle => 'Reports';

  @override
  String get communityModerationEmpty => 'No reports. All clear.';

  @override
  String communityReportsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n reports',
      one: '1 report',
    );
    return '$_temp0';
  }

  @override
  String get communityHidePost => 'Hide post';

  @override
  String get communityUnhidePost => 'Show post again';

  @override
  String get communityDismissReports => 'Dismiss reports';

  @override
  String get communityHiddenChip => 'Hidden';

  @override
  String get communityAlreadyRemoved => 'Already removed.';

  @override
  String get communityModerationFailed =>
      'Could not do that. Please try again.';

  @override
  String get communityReportedPost => 'Reported post';

  @override
  String get communityReportedComment => 'Reported comment';

  @override
  String get appErrorNetwork =>
      'No internet connection. Please check it and try again.';

  @override
  String get appErrorPermission =>
      'You do not have access to this. If something changed, go back and sign in again.';

  @override
  String get appErrorNotFound =>
      'We could not find this. It may have been removed.';

  @override
  String get appErrorValidation =>
      'Something about this is not right. Please check it and try again.';

  @override
  String get appErrorServer =>
      'Something went wrong on our side. Please try again in a moment.';

  @override
  String get appErrorUnknown => 'Something went wrong. Please try again.';

  @override
  String get appErrorSessionExpired =>
      'Your session has expired. Please sign in again.';

  @override
  String get appErrorRetry => 'Try again';

  @override
  String get offlineBannerText =>
      'Offline: changes will sync when you are back online.';

  @override
  String get offlineBackOnline => 'Back online';

  @override
  String get savedQueuedNotice =>
      'Saved on this phone. It will sync when you are back online.';

  @override
  String get appErrorSignInAgain => 'Sign in again';

  @override
  String get queuedWriteRejected =>
      'A change you made while offline could not be saved.';

  @override
  String get accessLostNotice =>
      'You no longer have access to that profile. Showing your own profile instead.';

  @override
  String get alarmScreenTitle => 'Time for your medicine';

  @override
  String alarmHiddenItem(int number) {
    return 'Medicine $number';
  }

  @override
  String get alarmActionFailed => 'Could not save. Please try again.';

  @override
  String get alarmOpenApp => 'Open the app';

  @override
  String get alarmStyleSection => 'How reminders ring';

  @override
  String get alarmStyleAlarm => 'Alarm';

  @override
  String get alarmStyleAlarmDesc =>
      'Rings like an alarm for up to 2 minutes and can open over the lock screen.';

  @override
  String get alarmStyleNotify => 'Notification only';

  @override
  String get alarmStyleNotifyDesc =>
      'One sound and a notification, like other apps.';

  @override
  String get alarmStylePhoneOnly =>
      'This choice applies to this phone and is saved at once.';

  @override
  String get alarmTestButton => 'Send a test';

  @override
  String get alarmTestSent =>
      'The test comes in 10 seconds. Lock your phone to see it as it would be then.';

  @override
  String get alarmTestNotAllowed =>
      'Notifications are off for this app, so nothing can ring. Allow them in your phone settings.';

  @override
  String get alarmTestFailed => 'The test could not be set. Please try again.';

  @override
  String get alarmTestName => 'Test reminder';

  @override
  String get notifChannelDosePlain => 'Dose notifications';

  @override
  String get sharedAlarmsTitle => 'Reminders for people you look after';

  @override
  String get sharedAlarmsBody =>
      'Your own profiles always remind you. Switch on a shared profile to be reminded of its doses on this phone too.';

  @override
  String get reminderGenericTitle => 'Medication reminder';

  @override
  String get reminderGenericBody => 'Time to take your medication';

  @override
  String get apptNotifBodyHidden => 'You have an upcoming appointment';

  @override
  String get notifPrivacyTitle => 'Hide details on the lock screen';

  @override
  String get notifPrivacyBody =>
      'Reminders say \"Medication reminder\" instead of the medicine or doctor name.';

  @override
  String get dailyLimitReached =>
      'You have reached today\'s limit for this. Please try again tomorrow.';

  @override
  String get streaksTitle => 'Streaks & Stats';

  @override
  String get streaksShareTooltip => 'Share';

  @override
  String streaksBannerKeepUp(String name) {
    return '🔥 Keep it up, $name!';
  }

  @override
  String get streaksBannerKeepUpNoName => '🔥 Keep it up!';

  @override
  String get streaksBannerKeepUpBody =>
      'You’re building a strong medication routine.';

  @override
  String streaksBannerStart(String name) {
    return 'Every dose counts, $name';
  }

  @override
  String get streaksBannerStartNoName => 'Every dose counts';

  @override
  String get streaksBannerStartBody =>
      'Take your next dose on time to start a new streak.';

  @override
  String get streaksCurrent => 'Current Streak';

  @override
  String streaksDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Days',
      one: '$count Day',
    );
    return '$_temp0';
  }

  @override
  String streaksGoal(int days) {
    return 'Goal: $days days';
  }

  @override
  String streaksMoreToGoal(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days more days to reach your goal! 🎉',
      one: '1 more day to reach your goal! 🎉',
    );
    return '$_temp0';
  }

  @override
  String get streaksGoalReached => 'Goal reached — keep the streak going! 🎉';

  @override
  String get streaksBest => 'Best Streak';

  @override
  String get streaksBestFooter => 'Personal best 🏆';

  @override
  String get streaksNoStreakYet => 'No streak yet';

  @override
  String get streaksThisMonth => 'This Month';

  @override
  String get streaksAdherenceRate => 'Adherence rate';

  @override
  String get streaksTrendTitle => 'Adherence Trend';

  @override
  String get streaksRange30 => '30D';

  @override
  String get streaksRange90 => '90D';

  @override
  String get streaksTrendNoData => 'No trend data';

  @override
  String streaksTarget(int percent) {
    return 'Target $percent%';
  }

  @override
  String streaksTrendSemantics(int percent) {
    return 'Adherence trend chart, latest value $percent%';
  }

  @override
  String get streaksAchievements => 'Achievements';

  @override
  String get streaksAchievementsEmpty => 'Keep going to unlock achievements';

  @override
  String streaksAchStreakTitle(int days) {
    return '$days-Day Streak';
  }

  @override
  String get streaksAchStreak3Sub => 'Building momentum — keep going!';

  @override
  String get streaksAchStreak7Sub => 'A full week of taking meds on time!';

  @override
  String get streaksAchStreak14Sub => 'Two weeks strong — keep it up!';

  @override
  String get streaksAchStreak30Sub =>
      'A full month of consistency — outstanding! 🔥';

  @override
  String get streaksAchPerfectWeekTitle => 'Perfect Week';

  @override
  String get streaksAchPerfectWeekSub => '7 days with zero missed doses 🌟';

  @override
  String get streaksAchConsistencyTitle => 'Consistency Champion';

  @override
  String get streaksAchConsistencySub =>
      '30 doses taken — you’re building a habit!';

  @override
  String get streaksAchFirstStepsTitle => 'First Steps';

  @override
  String get streaksAchFirstStepsSub => 'Started your medication journey 💊';

  @override
  String get streaksNoProfile => 'No profile is selected.';

  @override
  String streaksShareText(String current, String best, int percent) {
    return '🔥 My MedRemind streak: $current in a row. Best: $best. This month: $percent% of doses taken.';
  }

  @override
  String get streaksShareFailed => 'Could not open sharing. Please try again.';

  @override
  String get vitalsChartTitleBp => 'Blood Pressure Trend';

  @override
  String get vitalsChartTitleGlucose => 'Blood Glucose Trend';

  @override
  String get vitalsChartTitleWeight => 'Weight Trend';

  @override
  String get vitalsChartTitleHr => 'Heart Rate Trend';

  @override
  String get vitalsChartSeriesBp => 'Systolic / Diastolic';

  @override
  String get vitalsChartSeriesGlucose => 'Blood Glucose';

  @override
  String get vitalsChartSeriesWeight => 'Weight';

  @override
  String get vitalsChartSeriesHr => 'Heart Rate';

  @override
  String get vitalsChartSystolic => 'Systolic';

  @override
  String get vitalsChartDiastolic => 'Diastolic';

  @override
  String get vitalsChartRefBp => 'Target <120/80';

  @override
  String get vitalsChartRefGlucose => 'Reference 70–140';

  @override
  String get vitalsChartRefHr => 'Resting 60–100';

  @override
  String vitalsChartRange(int days) {
    return '${days}D';
  }

  @override
  String vitalsChartAvg(String value) {
    return 'AVG $value';
  }

  @override
  String get vitalsChartNoReadings => 'No readings available for this period.';

  @override
  String get vitalsChartTapHint =>
      'Tap any point to inspect individual readings';

  @override
  String get vitalsChartLatest => 'Latest Reading';

  @override
  String get vitalsChartNoLatest => 'No latest reading available.';

  @override
  String vitalsChartPulse(String value) {
    return 'Pulse $value bpm';
  }

  @override
  String vitalsChartToday(String time) {
    return 'Today, $time';
  }

  @override
  String get vitalsChartStatusNormal => 'Normal';

  @override
  String get vitalsChartStatusElevated => 'Elevated';

  @override
  String get vitalsChartStatusReview => 'Review';

  @override
  String get vitalsChartStatusRecorded => 'Recorded';

  @override
  String get vitalsChartTrendNotEnough => 'Add more readings to build a trend.';

  @override
  String get vitalsChartTrendNotEnoughDetail =>
      'Keep logging readings to see how they change.';

  @override
  String vitalsChartTrendStable(int days) {
    return 'Stable over the last $days days';
  }

  @override
  String vitalsChartTrendUp(String metric, int days) {
    return '$metric rose over the last $days days';
  }

  @override
  String vitalsChartTrendDown(String metric, int days) {
    return '$metric fell over the last $days days';
  }

  @override
  String get vitalsChartMetricBp => 'Blood pressure';

  @override
  String get vitalsChartMetricGlucose => 'Blood glucose';

  @override
  String get vitalsChartMetricWeight => 'Weight';

  @override
  String get vitalsChartMetricHr => 'Heart rate';

  @override
  String get vitalsChartDetailInRange =>
      'Your latest reading is inside the reference range shown on the chart.';

  @override
  String get vitalsChartDetailOutRange =>
      'Your latest reading is outside the reference range shown on the chart. If you are worried, talk to your doctor.';

  @override
  String get vitalsChartDetailNoRange =>
      'Keep tracking regularly to see long-term changes.';

  @override
  String get vitalsChartLogNew => 'Log New Reading';

  @override
  String get vitalsChartBack => 'Back to Vitals';

  @override
  String get vitalsChartSaved => 'Reading saved ✓';

  @override
  String vitalsChartSemantics(String title, String value, String unit) {
    return '$title, latest $value $unit';
  }

  @override
  String get vitalsListTitle => 'Vitals List';

  @override
  String get vitalsListProfile => 'Profile';

  @override
  String vitalsListTracked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Metrics Tracked',
      one: '1 Metric Tracked',
    );
    return '$_temp0';
  }

  @override
  String get vitalsListNoneLogged => 'No vitals logged yet';

  @override
  String vitalsListLastUpdated(String when) {
    return 'Last updated $when';
  }

  @override
  String vitalsWhenToday(String time) {
    return 'today, $time';
  }

  @override
  String vitalsWhenYesterday(String time) {
    return 'yesterday, $time';
  }

  @override
  String vitalsCardYesterday(String time) {
    return 'Yesterday, $time';
  }

  @override
  String get vitalsListHint => 'Tap any card to explore historical trends';

  @override
  String get vitalsDetailBp => 'Target: <120/80';

  @override
  String get vitalsDetailGlucose => 'Reference: 70–140 mg/dL';

  @override
  String get vitalsDetailHr => 'Resting: 60–100 bpm';

  @override
  String get vitalsDetailFirst => 'First reading';

  @override
  String get vitalsDetailNoChange => 'No change since last reading';

  @override
  String vitalsDetailChange(String change) {
    return '$change kg since last reading';
  }

  @override
  String get vitalsNameBp => 'Blood Pressure';

  @override
  String get vitalsNameGlucose => 'Blood Glucose';

  @override
  String get vitalsNameWeight => 'Weight';

  @override
  String get vitalsNameHr => 'Heart Rate';

  @override
  String get vitalsAddTitle => 'Log Vitals';

  @override
  String get vitalsAddType => 'Vital type';

  @override
  String get vitalsAddValuesBp => 'Blood pressure values';

  @override
  String vitalsAddValue(String name) {
    return '$name value';
  }

  @override
  String vitalsAddTarget(String target) {
    return 'Target: $target';
  }

  @override
  String get vitalsAddSystolic => 'Systolic (top)';

  @override
  String get vitalsAddDiastolic => 'Diastolic (bottom)';

  @override
  String get vitalsAddPulse => 'Pulse at the same time';

  @override
  String get vitalsAddWhen => 'When';

  @override
  String get vitalsAddTime => 'Measurement time';

  @override
  String get vitalsAddChange => 'Change';

  @override
  String get vitalsAddTimeNote => 'Starts at the current time on your phone';

  @override
  String get vitalsAddTip =>
      'Measure at about the same time each day so your readings are easy to compare.';

  @override
  String get vitalsAddTipBp =>
      'For blood pressure, sit and rest for about 5 minutes before measuring.';

  @override
  String get vitalsAddSave => 'Save Entry';

  @override
  String get schedTitle => 'Schedule';

  @override
  String get schedSave => 'Save';

  @override
  String get schedTypeTitle => 'Schedule Type';

  @override
  String get schedTypeDaily => 'Daily';

  @override
  String get schedTypeWeekdays => 'Specific Days';

  @override
  String get schedTypeCyclical => 'Cyclical (On/Off)';

  @override
  String get schedTypePrn => 'As Needed (PRN)';

  @override
  String get schedTypeTaper => 'Tapering';

  @override
  String get schedDescDaily => 'Every day at fixed times';

  @override
  String get schedDescWeekdays => 'Specific days of the week';

  @override
  String get schedDescCyclical => 'Some days on, some days off';

  @override
  String get schedDescPrn => 'Take only when needed';

  @override
  String get schedDescTaper => 'Gradually decrease the dose';

  @override
  String get schedTimes => 'Times';

  @override
  String get schedAddTime => 'Add Time';

  @override
  String get schedNoTimes =>
      'No times added. Tap \"Add Time\" to add a dosing time.';

  @override
  String get schedPickTimeHelp => 'Select dosing time';

  @override
  String get schedDaysOfWeek => 'Days of Week';

  @override
  String get schedCycleTitle => 'Cycle Settings';

  @override
  String get schedDaysOn => 'Days On';

  @override
  String get schedDaysOff => 'Days Off';

  @override
  String get schedCycleStart => 'Cycle Start Date';

  @override
  String schedExample(String value) {
    return 'e.g., $value';
  }

  @override
  String get schedPrnBody =>
      'This medicine is taken only when needed, so no times are needed. Add directions in the medication details.';

  @override
  String get schedTaperTitle => 'Taper Steps';

  @override
  String get schedAddStep => 'Add Step';

  @override
  String get schedNoSteps =>
      'No taper steps. Add steps to gradually decrease the dose.';

  @override
  String schedStepN(int n) {
    return 'Step $n';
  }

  @override
  String get schedStepDays => 'Days';

  @override
  String get schedStepDose => 'Dose Amount';

  @override
  String get schedAddStepTime => '+ Time';

  @override
  String schedDeleteStep(int n) {
    return 'Delete step $n';
  }

  @override
  String get schedMealTitle => 'Meal Relation';

  @override
  String get schedMealBefore => 'Before meal';

  @override
  String get schedMealAfter => 'After meal';

  @override
  String get schedMealWith => 'With meal';

  @override
  String get schedMealNone => 'No specific relation';

  @override
  String get schedDuration => 'Duration';

  @override
  String get schedStartDate => 'Start Date';

  @override
  String get schedEndDate => 'End Date (optional)';

  @override
  String get schedSelectDate => 'Select date';

  @override
  String get schedClearDate => 'Clear date';

  @override
  String get schedErrNeedTime => 'Add at least one dosing time.';

  @override
  String get schedErrNeedDay => 'Choose at least one day of the week.';

  @override
  String get schedErrNeedCycle =>
      'Enter the days on, the days off and the cycle start date.';

  @override
  String get schedErrCycleNotPositive =>
      'Days on and days off must be more than zero.';

  @override
  String get schedErrNeedStep => 'Add at least one taper step.';

  @override
  String get schedErrStepDays => 'Each taper step needs more than zero days.';

  @override
  String get schedErrStepDose => 'Each taper step needs a dose above zero.';

  @override
  String get schedErrStepTime => 'Each taper step needs at least one time.';

  @override
  String get schedErrEndBeforeStart =>
      'The end date cannot be before the start date.';

  @override
  String get schedErrInvalid => 'This schedule is not valid.';

  @override
  String get medFormEditTitle => 'Edit Medication';

  @override
  String get medFormSave => 'Save';

  @override
  String get medFormDrug => 'Medicine';

  @override
  String get medFormDrugName => 'Medicine name *';

  @override
  String get medFormStrength => 'Strength';

  @override
  String get medFormForm => 'Form';

  @override
  String get medFormDose => 'Dose';

  @override
  String get medFormAmount => 'Amount';

  @override
  String get medFormUnit => 'Unit';

  @override
  String get medFormInstructions => 'Instructions';

  @override
  String get medFormDirections => 'Directions';

  @override
  String get medFormDirectionsHint => 'e.g., Take with food, twice daily';

  @override
  String get medFormExampleForm => 'Tablet';

  @override
  String get medFormExampleUnit => 'tablet';

  @override
  String get medFormSetSchedule => 'Tap to set schedule';

  @override
  String get medFormSearchTooltip => 'Search the medicine catalog';

  @override
  String get medFormSourceSearch => 'From the medicine catalog';

  @override
  String get medFormSourceScan => 'From a label scan';

  @override
  String get medFormNameRequired => 'Enter the medicine name.';

  @override
  String get medFormScheduleRequired => 'Set a schedule before saving.';

  @override
  String get medFormAmountInvalid =>
      'Enter the dose amount as a number, like 1 or 0.5.';

  @override
  String get medFormSaved => 'Medication saved.';

  @override
  String get medFormUpdated => 'Medication updated.';

  @override
  String get medFormNotFound => 'This medication was not found.';

  @override
  String get medFormEditNote =>
      'To change which medicine this is, discontinue it and add a new one.';

  @override
  String schedSumCycle(int on, int off) {
    return '$on days on, $off days off';
  }

  @override
  String schedSumTaper(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count steps',
      one: '1 step',
    );
    return '$_temp0';
  }

  @override
  String get medSearchTitle => 'Search Medication';

  @override
  String get medSearchStart => 'Start typing a medicine name to see results';

  @override
  String get medSearchTryOther => 'Try a different name or spelling';

  @override
  String get warnTitleInteraction => 'Interaction Warning';

  @override
  String get warnTitleDuplicate => 'Already Added';

  @override
  String get warnCardInteraction => 'Possible Drug Interaction';

  @override
  String get warnCardDuplicate => 'This medicine is already in your list';

  @override
  String get warnSeverityModerate => 'Moderate interaction';

  @override
  String get warnSeveritySevere => 'Severe interaction';

  @override
  String warnExplainInteraction(String drug, String others) {
    return '$drug may interact with $others. Taking them together could cause unexpected side effects.';
  }

  @override
  String warnExplainDuplicate(String drug) {
    return '$drug is already in this profile. Adding it again may lead to taking it twice.';
  }

  @override
  String get warnDisclaimer =>
      'This is not medical advice, and this check covers only some known interactions: no warning does not mean there is no risk. Ask your doctor or pharmacist before changing how you take your medicines.';

  @override
  String get warnProceed => 'I Understand, Proceed Anyway';

  @override
  String get warnProceedDuplicate => 'Add It Anyway';

  @override
  String get warnGoBack => 'Go Back';

  @override
  String get medDetActive => 'Active';

  @override
  String get medDetArchived => 'Archived';

  @override
  String get medDetEdit => 'Edit';

  @override
  String get medDetSecMedicine => 'Medicine';

  @override
  String get medDetSecSchedule => 'Schedule';

  @override
  String get medDetSecSafety => 'Safety';

  @override
  String get medDetName => 'Name';

  @override
  String get medDetStrength => 'Strength';

  @override
  String get medDetForm => 'Form';

  @override
  String get medDetDose => 'Dose';

  @override
  String get medDetInstructions => 'Instructions';

  @override
  String get medDetSource => 'Added by';

  @override
  String get medDetType => 'Type';

  @override
  String get medDetSummary => 'Summary';

  @override
  String get medDetMeal => 'Meals';

  @override
  String get medDetStarts => 'Starts';

  @override
  String get medDetEnds => 'Ends';

  @override
  String get medDetNextDose => 'Next dose';

  @override
  String medDetNextToday(String time) {
    return 'Today $time';
  }

  @override
  String get medDetNextPrn => 'Taken only when needed';

  @override
  String get medDetNextNone => 'No dose in the next 5 weeks';

  @override
  String get medDetSafetyAllergyTitle => 'Allergy on file';

  @override
  String medDetSafetyAllergyBody(String name, String allergens) {
    return '$name matches an allergy on file: $allergens.';
  }

  @override
  String get medDetSafetyInteractionTitle => 'Possible interaction';

  @override
  String medDetSafetyInteractionBody(String name, String others) {
    return '$name may interact with: $others.';
  }

  @override
  String get medDetSafetyLowTitle => 'Low stock';

  @override
  String get medDetSafetyLowBody => 'The supply is running low. Plan a refill.';

  @override
  String get medDetSafetyNone => 'No allergy, interaction or low stock found.';

  @override
  String get medDetSafetyFailedTitle => 'Safety check unavailable';

  @override
  String get medDetSafetyFailedBody =>
      'Allergies and other medicines could not be read. Check your connection and try again.';

  @override
  String get medDetNotFoundTitle => 'Medicine not found';

  @override
  String get medDetNotFoundBody =>
      'This medicine may have been removed, or you may not have access to it.';

  @override
  String get inventoryDecrease => 'Decrease count';

  @override
  String get inventoryIncrease => 'Increase count';

  @override
  String get inventoryCountField => 'Count on hand';

  @override
  String get inventoryReasonLabel => 'Why are you changing it?';

  @override
  String get inventoryReasonRefill => 'Refilled';

  @override
  String get inventoryReasonCorrection => 'Corrected the count';

  @override
  String get inventoryReasonLost => 'Lost or damaged';

  @override
  String inventoryEnoughFor(String days) {
    return 'Enough for $days';
  }

  @override
  String get inventoryNoEstimate =>
      'Days left can\'t be worked out: no daily use is known.';

  @override
  String get refillTitle => 'Refill Alert Detail';

  @override
  String refillUnitsRemaining(String unit) {
    return '$unit remaining';
  }

  @override
  String get refillRunsOut => 'Estimated to run out on';

  @override
  String get refillRunOutUnknown =>
      'Can\'t be worked out: no daily use is known';

  @override
  String get refillStatusLow => 'Running low on supply';

  @override
  String get refillStatusOk => 'Supply available';

  @override
  String get refillYourPharmacy => 'Your pharmacy';

  @override
  String get refillMarkRefilled => 'Mark as Refilled';

  @override
  String get refillCallPharmacy => 'Call Pharmacy';

  @override
  String get pharmacyTitle => 'Pharmacy Details';

  @override
  String get pharmacyOpenNowBadge => 'OPEN NOW';

  @override
  String get pharmacyClosedBadge => 'CLOSED';

  @override
  String pharmacyOpenUntil(String time) {
    return 'Open until $time';
  }

  @override
  String get pharmacyOpenNowText => 'Open now';

  @override
  String get pharmacyClosedText => 'Closed';

  @override
  String get pharmacyContact => 'Contact';

  @override
  String get pharmacyPrimary => 'Primary pharmacy';

  @override
  String get pharmacyCall => 'Call';

  @override
  String get pharmacyDirections => 'Directions';

  @override
  String get pharmacyLinkedTitle => 'Linked medicines';

  @override
  String pharmacyLinkedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count medicines',
      one: '1 medicine',
    );
    return '$_temp0';
  }

  @override
  String get pharmacyNoneLinked => 'No medicines linked';

  @override
  String pharmacyLowIn(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$name needs a refill in $_temp0.';
  }

  @override
  String pharmacyLowNow(String name) {
    return '$name is running low.';
  }

  @override
  String get pharmacyHoursTitle => 'Opening hours';

  @override
  String get pharmacyEditDetails => 'Edit pharmacy details';

  @override
  String get pharmacyAddAnother => 'Add another pharmacy';

  @override
  String get pharmacyFormEditTitle => 'Edit Pharmacy';

  @override
  String get pharmacyFormSectionDetails => 'Pharmacy details';

  @override
  String get pharmacyFormName => 'Pharmacy name';

  @override
  String get pharmacyFormNameHint => 'e.g. Green Cross Pharmacy';

  @override
  String get pharmacyFormPhone => 'Phone number';

  @override
  String get pharmacyFormPhoneHint => 'e.g. +1 555 234 8890';

  @override
  String get pharmacyFormAddress => 'Address (optional)';

  @override
  String get pharmacyFormAddressHint => 'Street, city';

  @override
  String get pharmacyFormErrNameEmpty => 'Enter the pharmacy name';

  @override
  String get pharmacyFormErrNameShort => 'The name is too short';

  @override
  String get pharmacyFormErrPhoneEmpty => 'Enter a phone number';

  @override
  String get pharmacyFormErrPhoneShort =>
      'Enter a valid phone number (at least 7 digits)';

  @override
  String get pharmacyFormPrimary => 'Primary pharmacy';

  @override
  String get pharmacyFormPrimaryHelp =>
      'Shown first, and used for medicines that are not linked to another pharmacy.';

  @override
  String get pharmacyFormPrimaryLocked =>
      'This is the primary pharmacy. To change it, make another pharmacy primary.';

  @override
  String get pharmacyFormLinkTitle => 'Medicines this pharmacy supplies';

  @override
  String get pharmacyFormLinkHelp =>
      'Choose the medicines you get from this pharmacy.';

  @override
  String pharmacyFormSelectedCount(int count) {
    return '$count selected';
  }

  @override
  String get pharmacyFormNoMedicines => 'No active medicines to link yet';

  @override
  String get pharmacyFormSharedNote =>
      'People who can see this profile can see these details too.';

  @override
  String get pharmacyFormSave => 'Save Pharmacy';

  @override
  String get pharmacyFormSaving => 'Saving…';

  @override
  String get warnTitleAllergy => 'Allergy Warning';

  @override
  String get warnCardAllergy => 'This medicine matches an allergy on file';

  @override
  String warnExplainAllergy(String drug, String allergens) {
    return '$drug matches an allergy on file: $allergens. Taking it could cause an allergic reaction.';
  }

  @override
  String get warnDisclaimerAllergy =>
      'This check compares names only. It does not know related medicines, so no warning does not mean there is no risk. Ask your doctor or pharmacist.';

  @override
  String addAllergyDuplicate(String name) {
    return '$name is already on your allergy list.';
  }

  @override
  String get sideEffectsMedicineUnknown => 'Linked medicine not found';

  @override
  String get sideEffectsDelete => 'Delete entry';

  @override
  String sideEffectsDeleteTitle(String symptom) {
    return 'Delete $symptom?';
  }

  @override
  String get sideEffectsDeleteBody =>
      'It is removed from this profile\'s side effects, and will not be in reports made later.';

  @override
  String get sideEffectsDeleteConfirm => 'Delete';

  @override
  String get sideEffectsDeleted => 'Entry deleted';

  @override
  String get sideEffectsEditNote => 'Edit note';

  @override
  String get sideEffectsNoteHint => 'Add a note (optional)';

  @override
  String get sideEffectsSaveNote => 'Save note';

  @override
  String get sideEffectsNoteSaved => 'Note saved';

  @override
  String get addSymptomMedsLoadFailed =>
      'Your medicines could not be loaded. Check your connection and try again.';

  @override
  String doctorsCall(String name) {
    return 'Call $name';
  }

  @override
  String get doctorsAppointmentsUnknown =>
      'Open the list to see your appointments';

  @override
  String get apptRemindersOff =>
      'Appointment saved, but notifications are turned off on this phone, so its reminders will not sound. Turn them on in your phone settings.';

  @override
  String get apptRemindersFailed =>
      'Appointment saved, but its reminders could not be set on this phone.';

  @override
  String get apptRemindersPassed =>
      'Appointment saved. The reminder times you chose have already passed, so no reminder was set.';

  @override
  String get notesDeleteFailed =>
      'Could not delete. Check your connection and try again.';

  @override
  String get profilesTitle => 'Profiles';

  @override
  String profilesManagedTitle(int count) {
    return 'Managed profiles ($count)';
  }

  @override
  String get profilesHint =>
      'Tap a profile to switch to it and manage its medicines.';

  @override
  String get profilesEmptyTitle => 'No profiles yet';

  @override
  String get profilesEmptyMessage => 'Your profiles will appear here.';

  @override
  String get profilesActive => 'Active';

  @override
  String profilesMedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count active medicines',
      one: '1 active medicine',
    );
    return '$_temp0';
  }

  @override
  String profilesPermissionsFor(String name) {
    return 'Permissions for $name';
  }

  @override
  String get profilesAddInvite => 'Add / Invite Family Member';

  @override
  String get profilesAccessNote =>
      'What each person can see or change depends on the permissions you set for them. Open Permissions on a profile to review it.';

  @override
  String get relSelf => 'Self';

  @override
  String get relMember => 'Family member';

  @override
  String get relMother => 'Mother';

  @override
  String get relFather => 'Father';

  @override
  String get relSon => 'Son';

  @override
  String get relDaughter => 'Daughter';

  @override
  String get relOther => 'Other';

  @override
  String obStepOf(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get obSkip => 'Skip';

  @override
  String get hpTitle => 'Your Health Profile';

  @override
  String get hpSubtitle =>
      'Optional. Allergies you add here are checked when you add a medicine.';

  @override
  String get hpCommonConditions => 'Common conditions';

  @override
  String get hpKnownAllergies => 'Known allergies';

  @override
  String get hpAddOther => 'Add other condition';

  @override
  String get hpAddConditionTitle => 'Add Condition';

  @override
  String get hpConditionName => 'Condition name';

  @override
  String get hpConditionHint => 'e.g., Arthritis';

  @override
  String get hpConditionEmpty => 'Please type a condition name.';

  @override
  String get hpAllergyHint => 'Type an allergy (e.g., Penicillin)';

  @override
  String get hpAddAllergy => 'Add allergy';

  @override
  String hpRemoveAllergy(String name) {
    return 'Remove $name';
  }

  @override
  String hpAllergyDuplicate(String name) {
    return '$name is already in your list.';
  }

  @override
  String get hpAllergyEmpty => 'Type the name of an allergy first.';

  @override
  String get hpAllergyNote =>
      'You can set the kind, severity and reaction later on the Allergies screen.';

  @override
  String get hpContinue => 'Continue';

  @override
  String get hpSaving => 'Saving...';

  @override
  String get hpRetry => 'Try Again';

  @override
  String get hpLoadFailed =>
      'Could not load your health details. Check your connection and try again.';

  @override
  String get hpSaveFailed =>
      'Could not save your health profile. Check your connection and try again.';

  @override
  String get hpNoProfile => 'No profile was found for your account.';

  @override
  String get hpCondDiabetes => 'Diabetes';

  @override
  String get hpCondHypertension => 'Hypertension';

  @override
  String get hpCondHeartDisease => 'Heart Disease';

  @override
  String get hpCondThyroid => 'Thyroid';

  @override
  String get hpCondAsthma => 'Asthma';

  @override
  String get hpCondDepression => 'Depression';

  @override
  String get nsTitle => 'Stay On Schedule';

  @override
  String get nsSubtitle =>
      'Allow notifications so MedRemind can remind you about your doses and appointments.';

  @override
  String get nsBenefitDose => 'Dose reminders at your scheduled times';

  @override
  String get nsBenefitAppointment =>
      'Reminders before your doctor appointments';

  @override
  String get nsBenefitRepeat => 'Repeat reminders if you do not respond';

  @override
  String get nsHint =>
      'Not now? You can allow notifications later in your phone\'s settings.';

  @override
  String get nsAllow => 'Allow Notifications';

  @override
  String get nsNotNow => 'Not Now';

  @override
  String get nsDenied =>
      'Notifications are off, so your reminders will not sound. You can turn them on later in your phone\'s settings.';

  @override
  String get nsFailed =>
      'Could not ask for notification permission. You can allow notifications later in your phone\'s settings.';

  @override
  String get invTitle => 'Invite Member';

  @override
  String get invTypeSection => 'Who are you adding?';

  @override
  String get invTypeAdult => 'Invite an adult';

  @override
  String get invTypeAdultSub =>
      'They use their own account and see this profile on their phone';

  @override
  String get invTypeDependent => 'Create a dependent profile';

  @override
  String get invTypeDependentSub =>
      'For someone you look after, such as a child. You manage everything for them';

  @override
  String invSharing(String name) {
    return 'Sharing: $name';
  }

  @override
  String invOnlyOwner(String name) {
    return 'Only the owner of $name can invite people to it.';
  }

  @override
  String get invNoProfile => 'Choose a profile first.';

  @override
  String get invAccessSection => 'What can they do?';

  @override
  String get invViewer => 'Viewer';

  @override
  String get invViewerSub =>
      'Can see this profile\'s medicines and doses. Cannot change anything';

  @override
  String get invCaregiver => 'Caregiver';

  @override
  String get invCaregiverSub =>
      'Can help look after this profile, as allowed below';

  @override
  String get invPermEdit => 'Add and change medicines';

  @override
  String get invPermLog => 'Record doses taken or skipped';

  @override
  String get invPermHealth => 'See health data (vitals, symptoms, doctors)';

  @override
  String get invRelationship => 'Relationship (optional)';

  @override
  String get invCreate => 'Create invite code';

  @override
  String get invCreating => 'Creating...';

  @override
  String get invCodeTitle => 'Invite code';

  @override
  String invCodeNote(int days) {
    return 'Valid for $days days and for one person. Anyone who has this code can join until it is used, so share it only with the person you mean.';
  }

  @override
  String get invCopy => 'Copy code';

  @override
  String get invShare => 'Share';

  @override
  String get invCopied => 'Code copied';

  @override
  String invShareText(String profile, String code) {
    return 'Join $profile on MedRemind. Open MedRemind, go to Profiles, choose \"Join with a code\" and enter: $code';
  }

  @override
  String get invAnother => 'Create another';

  @override
  String get invOpenSection => 'Open invites';

  @override
  String invOpenItem(String role, String date) {
    return '$role · until $date';
  }

  @override
  String get invRevoke => 'Revoke';

  @override
  String invRevokeCode(String code) {
    return 'Revoke invite $code';
  }

  @override
  String get invRevokeTitle => 'Revoke this invite?';

  @override
  String get invRevokeBody =>
      'The code stops working. People who already joined keep their access.';

  @override
  String get invRevoked => 'Invite revoked';

  @override
  String get invFailed =>
      'Could not create the invite. Check your connection and try again.';

  @override
  String get invRevokeFailed =>
      'Could not revoke the invite. Check your connection and try again.';

  @override
  String get invLoadFailed => 'Could not load your open invites.';

  @override
  String get invDepName => 'Name';

  @override
  String get invDepNameHint => 'e.g., Sara';

  @override
  String get invDepNameEmpty => 'Please enter a name.';

  @override
  String get invDepNote =>
      'A dependent has no login. You see and manage their medicines from your own account.';

  @override
  String get invDepCreate => 'Create profile';

  @override
  String invDepCreated(String name) {
    return '$name\'s profile was created';
  }

  @override
  String get invDepFailed =>
      'Could not create the profile. Check your connection and try again.';

  @override
  String get profilesJoin => 'Join with a code';

  @override
  String get profilesJoinSub => 'Someone invited you? Enter their code';

  @override
  String get joinTitle => 'Join with a code';

  @override
  String get joinHint => 'Enter the invite code you received.';

  @override
  String get joinCodeLabel => 'Invite code';

  @override
  String get joinLookUp => 'Check code';

  @override
  String get joinChecking => 'Checking...';

  @override
  String get joinBadCode =>
      'That is not a valid code. It has 12 letters and numbers.';

  @override
  String get joinNotFound =>
      'No invite was found for this code. Check it and try again.';

  @override
  String get joinOwnInvite =>
      'This is your own invite. Send the code to the person you want to invite.';

  @override
  String get joinUsed => 'This invite has already been used.';

  @override
  String get joinRevoked => 'The owner has cancelled this invite.';

  @override
  String get joinExpired =>
      'This invite has expired. Ask the owner for a new one.';

  @override
  String get joinAlready => 'You already have access to this profile.';

  @override
  String get joinLookupFailed =>
      'Could not check the code. Check your connection and try again.';

  @override
  String joinFrom(String name, String profile) {
    return '$name invited you to $profile\'s profile';
  }

  @override
  String joinFromUnknown(String profile) {
    return 'You were invited to $profile\'s profile';
  }

  @override
  String get joinYouCan => 'You will be able to:';

  @override
  String get joinCanView => 'See this profile\'s medicines and doses';

  @override
  String get joinCannotChange => 'You will not be able to change anything';

  @override
  String joinUntil(String date) {
    return 'Valid until $date';
  }

  @override
  String get joinAccept => 'Accept and join';

  @override
  String get joinJoining => 'Joining...';

  @override
  String get joinFailed =>
      'Could not join. The invite may have just been used, or the profile is full. Try again or ask for a new code.';

  @override
  String joinDone(String profile) {
    return 'You joined $profile\'s profile';
  }

  @override
  String get joinOpen => 'Open this profile';

  @override
  String get joinDoneButton => 'Done';

  @override
  String get mpTitle => 'Permissions';

  @override
  String mpSubtitle(String name) {
    return 'People who have access to $name';
  }

  @override
  String mpEmpty(String name) {
    return 'Nobody else has access to $name yet.';
  }

  @override
  String get mpEmptyHint => 'Invite someone to share this profile.';

  @override
  String get mpInvite => 'Invite someone';

  @override
  String get mpMemberFallback => 'Member';

  @override
  String mpJoined(String date) {
    return 'Joined $date';
  }

  @override
  String get mpReadOnly => 'Read-only';

  @override
  String mpOnlyOwner(String name) {
    return 'Only the owner of $name can change who has access.';
  }

  @override
  String get mpLoadFailed =>
      'Could not load the people who have access. Check your connection and try again.';

  @override
  String mpEditTitle(String name) {
    return 'Access for $name';
  }

  @override
  String get mpSave => 'Save changes';

  @override
  String get mpSaving => 'Saving...';

  @override
  String get mpSaved => 'Access updated';

  @override
  String get mpSaveFailed =>
      'Could not save the changes. Check your connection and try again.';

  @override
  String get mpRemove => 'Remove access';

  @override
  String mpRemoveTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String mpRemoveBody(String name, String profile) {
    return '$name will lose access to $profile immediately. What they recorded stays in the profile.';
  }

  @override
  String mpRemoved(String name) {
    return '$name no longer has access';
  }

  @override
  String get mpRemoveFailed =>
      'Could not remove access. Check your connection and try again.';

  @override
  String get leaveAction => 'Leave profile';

  @override
  String leaveTooltip(String name) {
    return 'Leave $name';
  }

  @override
  String leaveTitle(String name) {
    return 'Leave $name?';
  }

  @override
  String leaveBody(String name) {
    return 'You will lose access to $name right away. To come back, the owner has to invite you again.';
  }

  @override
  String leaveDone(String name) {
    return 'You left $name';
  }

  @override
  String get leaveFailed =>
      'Could not leave the profile. Check your connection and try again.';

  @override
  String get fsTitle => 'Connect Your Family';

  @override
  String get fsSubtitle =>
      'Share your medicines with a family member or caregiver, or join someone else\'s profile. You can also do this later from Profiles.';

  @override
  String get fsInviteTitle => 'Invite a caregiver or family member';

  @override
  String get fsInviteSub =>
      'You get a code to give them. They enter it on their own phone';

  @override
  String get fsFinish => 'Finish setup';

  @override
  String communityAvatarOption(int n) {
    return 'Avatar $n';
  }

  @override
  String get communityRulesNote =>
      'Be kind. Do not give or ask for medical advice. Posts can be reported, and moderators may remove what breaks these rules.';

  @override
  String get communityLoadMore => 'Load more';

  @override
  String get communityRefreshFailed =>
      'Could not refresh. Showing the posts loaded earlier.';

  @override
  String get communityAllBlocked =>
      'The posts here are from people you blocked.';

  @override
  String get communityPostUnconfirmed =>
      'We could not confirm your post. It may still be sent when you are back online, so check the group before posting again.';

  @override
  String get communityDiscardTitle => 'Discard what you wrote?';

  @override
  String get communityDiscard => 'Discard';

  @override
  String get communityKeepWriting => 'Keep writing';

  @override
  String get communityMoreOptions => 'More options';

  @override
  String get communityCommentUnconfirmed =>
      'We could not confirm your comment. It may still be sent when you are back online, so check the comments before sending again.';

  @override
  String get communityCommentsAllBlocked =>
      'The comments here are from people you blocked.';

  @override
  String get communitySavedAllBlocked =>
      'Your saved posts are from people you blocked.';

  @override
  String get communityDismissTitle => 'Dismiss these reports?';

  @override
  String get communityDismissBody =>
      'The post or comment stays. The reports are removed and cannot be brought back.';

  @override
  String get communityDismissHiddenBody =>
      'This post stays hidden. Without a report you can no longer show it again from here. To show it, cancel and choose Show post again first.';

  @override
  String get splashTagline => 'Your Health. Your Family. On Time.';

  @override
  String get splashFooter => '© 2026 MedRemind · Secure & Private';

  @override
  String get onboardTitle1 => 'Never Miss a Dose';

  @override
  String get onboardBody1 =>
      'Get reminders for every medicine, for you and your family.';

  @override
  String get onboardTitle2 => 'Stay on Track';

  @override
  String get onboardBody2 =>
      'Keep your medicine schedule simple and clear, every day.';

  @override
  String get onboardTitle3 => 'Care for Your Family';

  @override
  String get onboardBody3 =>
      'Manage reminders for your loved ones from one place.';

  @override
  String get onboardTitle4 => 'Your Health, Simplified';

  @override
  String get onboardBody4 =>
      'Build healthy habits with reminders that fit your routine.';

  @override
  String get onboardNext => 'Next';

  @override
  String get onboardStart => 'Get Started';

  @override
  String get onboardSkip => 'Skip';

  @override
  String onboardPage(int page, int total) {
    return 'Page $page of $total';
  }

  @override
  String get appBlockedStoreError =>
      'Could not open the store. Open your app store and update MedRemind.';

  @override
  String get appBlockedStillBlocked =>
      'Nothing has changed yet. Please try again later.';

  @override
  String get aiConsentLater =>
      'If AI-written answers are added later, we will ask you again first.';

  @override
  String get aiChatSend => 'Send';

  @override
  String get aiLabelBoxed => 'Boxed warning';

  @override
  String get aiLabelUses => 'What it is used for';

  @override
  String get aiLabelDoNotUse => 'Do not use if';

  @override
  String get aiLabelWarnings => 'Warnings';

  @override
  String get aiLabelSideEffects => 'Side effects';

  @override
  String get aiLabelInteractions => 'Interactions';

  @override
  String get aiLabelStorage => 'Storage';

  @override
  String get aiLabelEnglish => 'The official label text is in English.';

  @override
  String get aiHistoryDeleteUnconfirmed =>
      'We could not confirm the deletion. Check your connection and open this list again.';

  @override
  String aiChatAssumedMedicine(String name) {
    return 'This is about $name, the medicine on your list. For another medicine, ask your pharmacist.';
  }

  @override
  String get notifActionTaken => 'Taken';

  @override
  String get notifActionSkip => 'Skip';

  @override
  String get notifActionSnooze => 'Snooze';

  @override
  String get notifChannelDoseQuiet => 'Missed alarm reminders';

  @override
  String get notifChannelDose => 'Dose reminders';

  @override
  String get notifChannelDoseDesc => 'Scheduled medication reminders';

  @override
  String get accountPurgeLoginRemains =>
      'Your data was deleted and you are signed out, but your sign-in (e-mail and password) could not be removed. Please contact support to remove it.';

  @override
  String get scanCameraDenied => 'Camera access is not allowed';

  @override
  String get scanOpenSettings => 'Open settings';

  @override
  String get photoTitle => 'Profile photo';

  @override
  String get photoSubtitle => 'The photo is kept on this phone.';

  @override
  String get photoGallery => 'Choose from gallery';

  @override
  String get photoGalleryHint => 'Pick a photo on this phone';

  @override
  String get photoCamera => 'Take a photo';

  @override
  String get photoCameraHint => 'Use the camera';

  @override
  String get photoRemove => 'Remove photo';

  @override
  String get photoRemoveHint => 'Show the default icon';

  @override
  String get photoUpdated => 'Profile photo updated';

  @override
  String get photoRemoved => 'Profile photo removed';

  @override
  String get photoUpdateFailed =>
      'Could not update the photo. Please try again.';

  @override
  String get photoRemoveFailed =>
      'Could not remove the photo. Please try again.';

  @override
  String get photoAccessDenied =>
      'Access was not allowed. You can allow it in your phone’s settings.';

  @override
  String get passwordShow => 'Show password';

  @override
  String get passwordHide => 'Hide password';

  @override
  String get loadingLabel => 'Loading';
}
