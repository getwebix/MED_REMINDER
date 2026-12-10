// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get adherenceTitle => 'Detalle de adherencia';

  @override
  String get adherenceExport => 'Exportar';

  @override
  String get adherenceRange7 => '7 días';

  @override
  String get adherenceRange30 => '30 días';

  @override
  String get adherenceRange90 => '90 días';

  @override
  String get adherenceRangeCustom => 'Personalizado';

  @override
  String get adherenceOverall => 'Adherencia general';

  @override
  String get adherenceLast7 => 'Últimos 7 días';

  @override
  String get adherenceLast30 => 'Últimos 30 días';

  @override
  String get adherenceLast90 => 'Últimos 90 días';

  @override
  String adherenceCustomRange(String from, String to) {
    return '$from - $to';
  }

  @override
  String get adherenceAllMedications => 'Todos los medicamentos';

  @override
  String adherenceVsPrevious(String change) {
    return '$change frente al periodo anterior';
  }

  @override
  String adherenceGoal(int percent) {
    return 'META $percent%';
  }

  @override
  String get adherenceTaken => 'Tomadas';

  @override
  String get adherenceMissed => 'Omitidas';

  @override
  String get adherenceSkipped => 'Saltadas';

  @override
  String get adherencePerMedication => 'Por medicamento';

  @override
  String get adherenceNoData => 'Sin datos de adherencia';

  @override
  String get adherenceFilterTooltip => 'Filtrar medicamento';

  @override
  String get adherenceAllMeds => 'Todos';

  @override
  String get adherenceExportView => 'Exportar esta vista a Informes';

  @override
  String adherenceTakenCount(int count) {
    return '$count tomadas';
  }

  @override
  String adherenceMissedCount(int count) {
    return '$count omitidas';
  }

  @override
  String adherenceSkippedCount(int count) {
    return '$count saltadas';
  }

  @override
  String get missedReasonTitle => 'Dosis omitida';

  @override
  String get missedReasonQuestion => '¿Por qué se omitió esta dosis?';

  @override
  String get missedReasonHelp =>
      'Esto ayuda a ver patrones y a mejorar tu rutina.';

  @override
  String get missedReasonForgot => 'Olvido';

  @override
  String get missedReasonSideEffect => 'Efecto secundario';

  @override
  String get missedReasonRanOut => 'Se acabó';

  @override
  String get missedReasonOther => 'Otro';

  @override
  String get missedReasonOtherHint => 'Escribe por qué se omitió esta dosis...';

  @override
  String get missedReasonNotesLabel => 'Notas adicionales (opcional)';

  @override
  String get missedReasonNotesHint =>
      'Añade más detalles sobre por qué se omitió esta dosis...';

  @override
  String get missedReasonSave => 'Guardar motivo';

  @override
  String get missedReasonSkip => 'Omitir por ahora';

  @override
  String get missedReasonPick => 'Elige un motivo o selecciona Otro.';

  @override
  String get missedReasonTypeIt => 'Escribe el motivo.';

  @override
  String get missedReasonBarrier => 'Cerrar motivo de dosis omitida';

  @override
  String get missedReasonClose => 'Cerrar';

  @override
  String get calendarTitle => 'Calendario';

  @override
  String get calendarMonth => 'Mes';

  @override
  String get calendarWeek => 'Semana';

  @override
  String get calendarToday => 'Hoy';

  @override
  String get calendarLegendTaken => 'Tomada';

  @override
  String get calendarLegendPartial => 'Parcial';

  @override
  String get calendarLegendMissed => 'Omitida';

  @override
  String calendarTodayDate(String date) {
    return 'Hoy · $date';
  }

  @override
  String calendarDoseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dosis',
      one: '1 dosis',
    );
    return '$_temp0';
  }

  @override
  String get calendarViewReport => 'Ver informe completo de adherencia';

  @override
  String get calendarNoDoses => 'No hay dosis programadas para este día';

  @override
  String get calendarNoProfileTitle => 'No se encontró ningún perfil';

  @override
  String get calendarNoProfileBody =>
      'Inicia sesión o elige un perfil para ver tu calendario.';

  @override
  String calendarReasonSaved(String reason) {
    return 'Motivo guardado: $reason';
  }

  @override
  String get calendarTapAddReason =>
      'Toca para añadir el motivo de la dosis omitida';

  @override
  String get calendarTapUpdateReason =>
      'Toca para cambiar el motivo de la dosis omitida';

  @override
  String get calendarStatusTaken => 'Tomada';

  @override
  String get calendarStatusMissed => 'Omitida';

  @override
  String get calendarStatusPending => 'Pendiente';

  @override
  String get calendarStatusUpcoming => 'Próxima';

  @override
  String get calendarPreviousTooltip => 'Anterior';

  @override
  String get calendarNextTooltip => 'Siguiente';

  @override
  String get addSymptomTitle => 'Añadir síntoma';

  @override
  String get addSymptomNameLabel => 'Nombre del síntoma';

  @override
  String get addSymptomNameHint => 'p. ej., dolor de cabeza, náuseas, mareo';

  @override
  String get symptomChipNausea => 'Náuseas';

  @override
  String get symptomChipHeadache => 'Dolor de cabeza';

  @override
  String get symptomChipDizziness => 'Mareo';

  @override
  String get symptomChipFatigue => 'Fatiga';

  @override
  String get symptomChipStomach => 'Malestar estomacal';

  @override
  String get addSymptomSeverityLabel => 'Nivel de gravedad';

  @override
  String addSymptomLevel(int level) {
    return 'Nivel $level de 5';
  }

  @override
  String get addSymptomSev1 => 'Muy leve';

  @override
  String get addSymptomSev2 => 'Leve';

  @override
  String get addSymptomSev3 => 'Moderado';

  @override
  String get addSymptomSev4 => 'Importante';

  @override
  String get addSymptomSev5 => 'Grave';

  @override
  String get addSymptomMedicationLabel => 'Medicamento vinculado';

  @override
  String get addSymptomMedicationHelp =>
      'Elige con qué medicamento se relaciona este síntoma';

  @override
  String get addSymptomNotesLabel => 'Notas (opcional)';

  @override
  String get addSymptomNotesHint =>
      'Cualquier detalle adicional sobre este síntoma (p. ej., inicio, con comida)...';

  @override
  String get addSymptomSave => 'Guardar síntoma';

  @override
  String get addAllergyThisAllergen => 'este alérgeno';

  @override
  String get addAllergyTitle => 'Añadir alergia';

  @override
  String get addAllergyCritical => 'Registro de seguridad crítico';

  @override
  String get addAllergyRequired => 'Obligatorio';

  @override
  String get addAllergySearchHint =>
      'Escribe un alérgeno o busca medicamentos…';

  @override
  String addAllergySubBrandGeneric(String generic) {
    return 'Marca • Genérico: $generic';
  }

  @override
  String get addAllergySubIngredient => 'Principio activo';

  @override
  String get addAllergySubMedication => 'Medicamento';

  @override
  String get addAllergyReactionLabel => 'Detalles de la reacción';

  @override
  String get addAllergyOptional => 'Opcional';

  @override
  String get addAllergyReactionHint =>
      'Describe síntomas, episodios anteriores o cuándo empezó...';

  @override
  String get addAllergySeverityLabel => 'Nivel de gravedad';

  @override
  String get addAllergyTypeLabel => 'Tipo de alérgeno';

  @override
  String get allergyCategoryMedication => 'Medicamento';

  @override
  String get allergyCategoryFood => 'Alimento';

  @override
  String get allergyCategoryEnvironmental => 'Entorno';

  @override
  String get allergyCategoryOther => 'Otro';

  @override
  String get addAllergyGuardTitle => 'Control de alergias';

  @override
  String addAllergyGuardBody(String allergen) {
    return 'Un medicamento se compara con $allergen por su nombre, al añadirlo y al abrirlo.';
  }

  @override
  String get addAllergySave => 'Guardar alergia';

  @override
  String get addAllergyCancel => 'Cancelar';

  @override
  String addAllergySaved(String name) {
    return '$name guardada en tu lista de alergias';
  }

  @override
  String get sideEffectsTitle => 'Efectos secundarios';

  @override
  String sideEffectsThisMonth(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count registros este mes',
      one: '1 registro este mes',
    );
    return '$_temp0';
  }

  @override
  String get sideEffectsSeverityTitle => 'Gravedad';

  @override
  String get sideEffectSeverityMild => 'Leve';

  @override
  String get sideEffectSeverityModerate => 'Moderado';

  @override
  String get sideEffectSeveritySevere => 'Grave';

  @override
  String sideEffectSeverityLabel(String name, int level) {
    return '$name ($level/5)';
  }

  @override
  String sideEffectsToday(String time) {
    return 'Hoy, $time';
  }

  @override
  String sideEffectsYesterday(String time) {
    return 'Ayer, $time';
  }

  @override
  String get sideEffectsEmpty => 'No hay efectos secundarios registrados';

  @override
  String get sideEffectsAddTooltip => 'Añadir un efecto secundario';

  @override
  String get sideEffectsTapHint => 'Toca un registro para ver sus detalles';

  @override
  String get sideEffectsExportTitle => 'Exportar resumen para el médico';

  @override
  String get sideEffectsExportBody =>
      'Crea un informe en PDF de tus efectos secundarios para compartirlo con tu médico.';

  @override
  String get sideEffectsExportButton => 'Exportar';

  @override
  String get sideEffectsDetailMedicine => 'Medicamento';

  @override
  String get sideEffectsDetailWhen => 'Cuándo';

  @override
  String get sideEffectsDetailNote => 'Nota';

  @override
  String get sideEffectsDetailNoNote => 'Sin nota';

  @override
  String allergiesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count alergias registradas',
      one: '1 alergia registrada',
    );
    return '$_temp0';
  }

  @override
  String get allergiesEmpty => 'No hay alergias registradas';

  @override
  String get allergiesSafetyNote =>
      'Un medicamento se compara con esta lista por su nombre, al añadirlo y al abrirlo. No se reconocen los medicamentos relacionados (por ejemplo, otro antibiótico de la misma familia): consulta a tu médico o farmacéutico.';

  @override
  String allergiesAdded(String date) {
    return 'Añadida el $date';
  }

  @override
  String get allergySeverityMild => 'Leve';

  @override
  String get allergySeverityModerate => 'Moderada';

  @override
  String get allergySeverityHigh => 'Alta';

  @override
  String allergiesSeverityLine(String severity) {
    return 'Gravedad: $severity';
  }

  @override
  String allergiesSeverityWithSymptoms(String severity, String symptoms) {
    return 'Gravedad: $severity — $symptoms';
  }

  @override
  String get allergiesOtherTitle => '¿Tienes alergias no medicamentosas?';

  @override
  String get allergiesOtherBody =>
      'También puedes registrar aquí sensibilidades alimentarias, ambientales y de otro tipo.';

  @override
  String get allergiesAddNew => 'Añadir alergia';

  @override
  String get allergiesTapHint => 'Toca una alergia para editarla o quitarla';

  @override
  String get allergySheetEditTitle => 'Editar alergia';

  @override
  String get allergySheetAddTitle => 'Añadir alergia';

  @override
  String get allergySheetNote =>
      'Un medicamento con este nombre se señala al añadirlo o abrirlo.';

  @override
  String get allergySheetNameLabel => 'Nombre del alérgeno';

  @override
  String get allergySheetSeverityLabel => 'Gravedad de la reacción';

  @override
  String get allergySheetSymptomsLabel => 'Síntomas observados';

  @override
  String get allergySheetNameHint => 'p. ej., penicilina, cacahuetes, látex';

  @override
  String get allergySheetSymptomsHint =>
      'p. ej., sarpullido, hinchazón, dificultad para respirar';

  @override
  String get allergySheetNameRequired => 'Introduce el nombre del alérgeno.';

  @override
  String get allergySheetSave => 'Guardar cambios';

  @override
  String get allergySheetSaveNew => 'Guardar alergia';

  @override
  String get allergySheetRemove => 'Quitar esta alergia';

  @override
  String allergyRemoveTitle(String name) {
    return '¿Quitar $name?';
  }

  @override
  String get allergyRemoveBody =>
      'Se quitará de la lista de alergias de este perfil.';

  @override
  String get allergyRemoveConfirm => 'Quitar';

  @override
  String medsDiscontinueTitle(String name) {
    return '¿Suspender $name?';
  }

  @override
  String get medsDiscontinueBody =>
      'Pasará a Archivados. Podrás verlo allí, pero ya no te recordará ni aparecerá en tus medicamentos activos.';

  @override
  String get medsDiscontinueReasonLabel => 'Motivo (opcional)';

  @override
  String get medsDiscontinueReasonHint =>
      'p. ej., tratamiento terminado, cambio de medicamento';

  @override
  String get medsDiscontinuedByUser => 'Suspendido por ti';

  @override
  String get medsClearSearch => 'Borrar búsqueda';

  @override
  String medsNextTomorrow(String time) {
    return 'Próxima: mañana, $time';
  }

  @override
  String medsNextOn(String day, String time) {
    return 'Próxima: $day, $time';
  }

  @override
  String get inventoryCountNotSet => 'Cantidad sin definir';

  @override
  String get inventoryCountNotSetHelp =>
      'Indica cuántas tienes para ver tus existencias.';

  @override
  String get inventorySetCount => 'Definir';

  @override
  String get medsNoMatches => 'Ningún medicamento coincide con tu búsqueda.';

  @override
  String get medsNoProfile =>
      'No se encontró ningún perfil. Inicia sesión de nuevo.';

  @override
  String get addMedStockTitle => 'Existencias';

  @override
  String get addMedStockLabel => '¿Cuántas tienes ahora?';

  @override
  String get addMedStockHint => 'p. ej., 30';

  @override
  String get addMedStockHelp =>
      'Inventario lo usa para mostrar tus existencias reales y avisarte antes de que se acaben. Puedes cambiarlo después en Inventario.';

  @override
  String get addMedStockTooBig => 'Introduce un número de hasta 100000.';

  @override
  String get addMedStockSaveFailed =>
      'Medicamento guardado, pero no se pudo guardar su cantidad. Defínela en Inventario.';

  @override
  String get pharmacyEmpty =>
      'Aún no hay farmacia guardada. Añade tu farmacia para llamarla y ver qué medicamentos suministra.';

  @override
  String get pharmacyAdd => 'Añadir farmacia';

  @override
  String get pharmacySaved => 'Datos de la farmacia guardados';

  @override
  String get pharmacySaveFailed => 'No se pudo guardar la farmacia.';

  @override
  String get pharmacyCannotOpenPhone =>
      'No se pudo abrir la aplicación de teléfono para este número.';

  @override
  String get pharmacyCannotOpenMaps => 'No se pudo abrir el mapa.';

  @override
  String get pharmacyNoAddress =>
      'Esta farmacia no tiene dirección guardada. Edítala para añadir una.';

  @override
  String get refillNoPharmacy => 'Ninguna farmacia guardada';

  @override
  String get refillSaveFailed => 'No se pudo guardar el reabastecimiento.';

  @override
  String refillMarked(String name) {
    return '$name marcado como reabastecido';
  }

  @override
  String get inventoryEmpty =>
      'Aún no hay medicamentos. Añade uno para seguir su existencia.';

  @override
  String get inventoryCountSaveFailed =>
      'No se pudo guardar el nuevo recuento. Inténtalo de nuevo.';

  @override
  String get signupTitle => 'Crear cuenta';

  @override
  String get signupSubtitle => 'Empieza hoy tu camino hacia una mejor salud';

  @override
  String get signupNameLabel => 'Nombre completo';

  @override
  String get signupNameHint => 'María García';

  @override
  String get signupEmailLabel => 'Correo electrónico';

  @override
  String get signupEmailHint => 'maria@correo.com';

  @override
  String get signupPasswordLabel => 'Contraseña';

  @override
  String get signupPasswordHint => '8-64 caracteres';

  @override
  String get signupNameRequired => 'Introduce tu nombre.';

  @override
  String get signupPasswordRule => 'Usa de 8 a 64 caracteres.';

  @override
  String get signupStrengthWeak => 'Débil';

  @override
  String get signupStrengthGood => 'Buena';

  @override
  String get signupStrengthStrong => 'Fuerte';

  @override
  String get signupButton => 'Crear cuenta';

  @override
  String get signupCreating => 'Creando cuenta...';

  @override
  String get signupHaveAccount => '¿Ya tienes una cuenta?';

  @override
  String get signupLogIn => 'Iniciar sesión';

  @override
  String get signupEmailInUse =>
      'Ya existe una cuenta con este correo. Prueba a iniciar sesión.';

  @override
  String get signupWeakPassword =>
      'Esta contraseña es demasiado débil. Elige una más segura.';

  @override
  String signupAgree(String terms, String privacy) {
    return 'Acepto los $terms y la $privacy';
  }

  @override
  String get loginTitle => 'Te damos la bienvenida';

  @override
  String get loginSubtitle => 'Inicia sesión para continuar con tu salud';

  @override
  String get loginEmailHint => 'Correo electrónico';

  @override
  String get loginPasswordHint => 'Contraseña';

  @override
  String get loginEmailRequired => 'Introduce tu correo electrónico.';

  @override
  String get loginPasswordRequired => 'Introduce tu contraseña.';

  @override
  String get loginForgot => '¿Olvidaste tu contraseña?';

  @override
  String get loginButton => 'Iniciar sesión';

  @override
  String get loginLoggingIn => 'Iniciando sesión...';

  @override
  String get loginNoAccount => '¿No tienes una cuenta?';

  @override
  String get loginSignUp => 'Regístrate';

  @override
  String get loginWelcomeBack => '¡Bienvenido de nuevo!';

  @override
  String get loginBadCredentials => 'Correo o contraseña incorrectos.';

  @override
  String get loginNotVerified =>
      'Tu correo aún no está verificado. Revisa tu bandeja de entrada.';

  @override
  String get loginTooManyAttempts =>
      'Demasiados intentos. Espera unos minutos e inténtalo de nuevo.';

  @override
  String get loginAccountDisabled =>
      'Esta cuenta ha sido deshabilitada. Contacta con soporte.';

  @override
  String get loginResendAction => 'Reenviar correo';

  @override
  String get resendTitle => 'Reenviar correo de verificación';

  @override
  String get resendBody => 'Reenviaremos el enlace de verificación a:';

  @override
  String get resendPasswordPrompt => 'Introduce tu contraseña para confirmar:';

  @override
  String get resendCancel => 'Cancelar';

  @override
  String get resendConfirm => 'Reenviar';

  @override
  String get resendSent =>
      '¡Correo de verificación enviado! Revisa tu bandeja de entrada.';

  @override
  String get alarmSoundStop => 'Detener sonido';

  @override
  String get notifChannelDoseAppSound =>
      'Alarmas de medicamentos (sonido de la app)';

  @override
  String get alarmSoundRinging => 'Alarma de medicamento sonando';

  @override
  String get notifChannelAlarmSound => 'Sonido de alarma';

  @override
  String get schedEditTime => 'Cambiar hora';

  @override
  String get schedEditTimeHint => 'Toca una hora para cambiarla.';

  @override
  String get pillColorWhite => 'Blanco';

  @override
  String get pillColorYellow => 'Amarillo';

  @override
  String get pillColorPink => 'Rosa';

  @override
  String get pillColorBlue => 'Azul';

  @override
  String get pillColorOrange => 'Naranja';

  @override
  String get pillColorRed => 'Rojo';

  @override
  String get pillColorGreen => 'Verde';

  @override
  String get addMedStepDetails => 'Paso 2 de 3 · Detalles';

  @override
  String get addMedStepReview => 'Paso 3 de 3 · Revisión';

  @override
  String get addMedDetailsSection => 'Detalles del medicamento';

  @override
  String get addMedCatalogBadge => 'En el catálogo';

  @override
  String get addMedCatalogMatch => 'Coincide con el catálogo de medicamentos';

  @override
  String addMedAlsoKnownAs(String names) {
    return 'También conocido como $names';
  }

  @override
  String get addMedNameLabel => 'Nombre del medicamento';

  @override
  String get addMedUnitMenu => 'Unidad de concentración';

  @override
  String get addMedFormTitle => 'Forma del medicamento';

  @override
  String get addMedColorTitle => 'Color (opcional)';

  @override
  String get addMedOptional => 'Opcional';

  @override
  String get addMedInstructionsHint =>
      'p. ej. Tomar con comida después del desayuno';

  @override
  String get addMedSafetyTitle => 'Comprobación de seguridad automática';

  @override
  String get addMedSafetyBody =>
      'Al guardar, este medicamento se compara con los demás medicamentos y las alergias de este perfil.';

  @override
  String get addMedContinueSchedule => 'Continuar al horario';

  @override
  String get addMedSaveMedicine => 'Guardar medicamento';

  @override
  String get familySomeone => 'Alguien';

  @override
  String get familyChannelName => 'Novedades de la familia';

  @override
  String get familyChannelDesc =>
      'Cuando alguien se une a un perfil que compartes';

  @override
  String get familyJoinedTitle => 'Nuevo miembro de la familia';

  @override
  String familyJoinedBody(String name, String profile) {
    return '$name se unió al perfil de $profile con tu código de invitación.';
  }

  @override
  String profilesSharedWith(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Compartido con $count personas',
      one: 'Compartido con 1 persona',
    );
    return '$_temp0';
  }

  @override
  String get accessReadOnly => 'Puedes ver este perfil, pero no cambiarlo.';

  @override
  String get authOr => 'o';

  @override
  String get authContinueGoogle => 'Continuar con Google';

  @override
  String get verifyTitle => 'Verifica tu correo';

  @override
  String verifyBody(String email) {
    return 'Enviamos un enlace de verificación a $email. Abre el correo, toca el enlace y vuelve aquí.';
  }

  @override
  String verifyBodyNotSent(String email) {
    return 'Tu cuenta se creó, pero no pudimos enviar el enlace de verificación a $email. Toca \"Enviar el enlace de nuevo\".';
  }

  @override
  String get verifySpamHint =>
      '¿No lo encuentras? Revisa la carpeta de spam o correo no deseado.';

  @override
  String get verifyCheckButton => 'Ya verifiqué';

  @override
  String get verifyNotYet =>
      'Aún no está verificado. Abre primero el enlace del correo.';

  @override
  String get verifyResend => 'Enviar el enlace de nuevo';

  @override
  String verifyResendWait(int seconds) {
    return 'Enviar de nuevo en $seconds s';
  }

  @override
  String get verifyBackToLogin => 'Volver a Iniciar sesión';

  @override
  String get verifyDone => 'Correo verificado. Inicia sesión para continuar.';

  @override
  String get resendAlreadyVerified =>
      'Este correo ya está verificado. Puedes iniciar sesión.';

  @override
  String get resetTitle => 'Restablecer contraseña';

  @override
  String get resetSubtitle =>
      'Introduce tu correo electrónico y te enviaremos un enlace seguro para restablecerla.';

  @override
  String get resetEmailLabel => 'Correo electrónico';

  @override
  String get resetEmailHint => 'tu@correo.com';

  @override
  String get resetEmailInvalid => 'Introduce un correo electrónico válido.';

  @override
  String get resetSendButton => 'Enviar enlace';

  @override
  String get resetSending => 'Enviando...';

  @override
  String get resetSentTitle => '¡Enlace enviado!';

  @override
  String get resetSentBody =>
      'Si existe una cuenta con este correo, revisa tu bandeja de entrada (y spam).';

  @override
  String get resetBackToLogin => 'Volver a iniciar sesión';

  @override
  String get resetBackTooltip => 'Atrás';

  @override
  String get homeStatusMissed => 'OMITIDA';

  @override
  String get inboxTitle => 'Notificaciones';

  @override
  String get inboxChipApp => 'App';

  @override
  String get inboxChipMedicine => 'Medicina';

  @override
  String get inboxEmptyApp => 'No hay notificaciones de la app. Todo al día.';

  @override
  String get inboxEmptyMedicine =>
      'No hay alertas de medicinas. El stock y los efectos secundarios están bien.';

  @override
  String inboxMissedDose(String name) {
    return 'Se omitió $name';
  }

  @override
  String inboxMissedDoseBody(String time) {
    return 'Tocaba a las $time.';
  }

  @override
  String inboxCaregiverTaken(String name) {
    return 'Otra persona marcó $name como tomada';
  }

  @override
  String inboxCaregiverSkipped(String name) {
    return 'Otra persona omitió $name';
  }

  @override
  String inboxLoggedAt(String time) {
    return 'Registrado a las $time';
  }

  @override
  String inboxAppointmentTitle(String type) {
    return 'Cita: $type';
  }

  @override
  String inboxOutOfStock(String name) {
    return '$name está agotado';
  }

  @override
  String get inboxOutOfStockBody => 'Repónlo lo antes posible.';

  @override
  String inboxLowStock(String name) {
    return 'A $name le queda poco';
  }

  @override
  String inboxLowStockBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quedan aproximadamente $count días',
      one: 'Queda aproximadamente 1 día',
      zero: 'Queda menos de un día',
    );
    return '$_temp0';
  }

  @override
  String inboxSideEffect(String symptom) {
    return 'Efecto secundario: $symptom';
  }

  @override
  String inboxSideEffectBody(int severity) {
    return 'Gravedad $severity/5';
  }

  @override
  String inboxSideEffectBodyWithMed(int severity, String medicine) {
    return 'Gravedad $severity/5 · $medicine';
  }

  @override
  String get inboxPartial =>
      'No se pudieron cargar algunos elementos. Desliza hacia abajo para reintentar.';

  @override
  String get inboxBellLabel => 'Notificaciones';

  @override
  String get homeSheetMarkTaken => 'Marcar como tomada';

  @override
  String homeSheetSnooze(int minutes) {
    return 'Posponer $minutes min';
  }

  @override
  String get homeSheetUndo => 'Deshacer';

  @override
  String get homeNoDosesToday => 'No hay dosis programadas para hoy.';

  @override
  String get skipSheetTitle => '¿Por qué omites esta dosis?';

  @override
  String get skipSheetNoReason => 'Omitir sin motivo';

  @override
  String get skipSheetSave => 'Guardar';

  @override
  String get skipSheetOther => 'Otro';

  @override
  String get skipSheetOtherHint => 'Cuéntanos por qué (opcional)';

  @override
  String get skipReasonForgot => 'Se me olvidó';

  @override
  String get skipReasonSideEffect => 'Efecto secundario';

  @override
  String get skipReasonFeltBetter => 'Me sentí mejor';

  @override
  String get skipReasonFeltWorse => 'Me sentí peor';

  @override
  String get skipReasonOutOfStock => 'Sin existencias';

  @override
  String get skipReasonAway => 'Fuera de casa';

  @override
  String get reminderSetupCardTitle =>
      'Los recordatorios pueden no sonar a tiempo';

  @override
  String get reminderSetupCardBody =>
      'Permite algunos ajustes del teléfono para que tus recordatorios suenen a su hora.';

  @override
  String get reminderSetupCardButton => 'Arreglar ahora';

  @override
  String get reminderSetupTitle => 'Haz fiables los recordatorios';

  @override
  String get reminderSetupIntro =>
      'Tu teléfono decide si un recordatorio puede sonar. Toca Permitir en cada línea y elige Permitir en la pantalla del teléfono.';

  @override
  String get reminderStepNotifications => 'Mostrar notificaciones';

  @override
  String get reminderStepNotificationsDesc =>
      'Sin esto no puede aparecer ningún recordatorio.';

  @override
  String get reminderStepExact => 'Alarmas y recordatorios';

  @override
  String get reminderStepExactDesc =>
      'Hace que suenen en el minuto exacto, sin minutos de retraso.';

  @override
  String get reminderStepFullScreen => 'Alarma a pantalla completa';

  @override
  String get reminderStepFullScreenDesc =>
      'Permite que la alarma se abra sobre la pantalla de bloqueo. Sin esto recibe una notificación con sonido.';

  @override
  String get reminderStepLockScreen =>
      'Xiaomi: pantalla de bloqueo y ventanas emergentes';

  @override
  String get reminderStepLockScreenDesc =>
      'En teléfonos Xiaomi, Redmi y Poco, abre Otros permisos y permite Mostrar en la pantalla de bloqueo y Mostrar ventanas emergentes mientras se ejecuta en segundo plano. Sin ellos la alarma no puede abrirse con el teléfono bloqueado.';

  @override
  String get reminderStepOverlay => 'Mostrar sobre otras apps';

  @override
  String get reminderStepOverlayDesc =>
      'Permite que la alarma se abra sobre la app que estás usando. Sin esto solo ves una notificación en la parte superior.';

  @override
  String get reminderStepSilence => 'No molestar: silencio total';

  @override
  String get reminderStepSilenceDesc =>
      'Tu teléfono está en silencio total, que también bloquea las alarmas. Cámbialo a «Solo alarmas» o desactívalo.';

  @override
  String get reminderStepOpen => 'Abrir ajustes';

  @override
  String get reminderStepBattery => 'Ejecutar en segundo plano';

  @override
  String get reminderStepBatteryDesc =>
      'Evita que el ahorro de batería retrase o bloquee los recordatorios.';

  @override
  String get reminderStepAutostart =>
      'Inicio automático / apps en segundo plano';

  @override
  String get reminderStepAutostartDesc =>
      'La marca de tu teléfono puede cerrar apps. Activa MedRemind en la página que se abre.';

  @override
  String get reminderStepAllow => 'Permitir';

  @override
  String get reminderStepDone => 'Listo';

  @override
  String get reminderSetupAllDone =>
      'Todo listo. Estos ajustes del teléfono están preparados.';

  @override
  String get reminderSetupClose => 'Cerrar';

  @override
  String get reminderSetupLater => 'Más tarde';

  @override
  String comingSoon(String title) {
    return '$title — próximamente';
  }

  @override
  String get cancel => 'Cancelar';

  @override
  String get navHome => 'Inicio';

  @override
  String get navMeds => 'Medicamentos';

  @override
  String get navCalendar => 'Calendario';

  @override
  String get navReports => 'Informes';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get settingsGroupPreferences => 'Preferencias';

  @override
  String get settingsGroupAccountPlan => 'Cuenta y plan';

  @override
  String get settingsGroupSupportLegal => 'Soporte y legal';

  @override
  String get settingsNotifications => 'Notificaciones';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsAccessibility => 'Accesibilidad';

  @override
  String get settingsPrivacySecurity => 'Privacidad y seguridad';

  @override
  String get settingsSubscription => 'Suscripción';

  @override
  String get settingsDataExport => 'Exportar datos';

  @override
  String get settingsDataExportTrailing => 'ZIP';

  @override
  String get settingsHelpSupport => 'Ayuda y soporte';

  @override
  String get settingsAbout => 'Acerca de';

  @override
  String get settingsAboutTrailing => 'v1.2.0';

  @override
  String get settingsPro => 'PRO';

  @override
  String get settingsLogoutTitle => '¿Cerrar sesión?';

  @override
  String get settingsLogoutMessage =>
      'Los recordatorios de este teléfono se detendrán hasta que vuelvas a iniciar sesión.';

  @override
  String get settingsSignOutFailed =>
      'No se pudo cerrar la sesión. Inténtalo de nuevo.';

  @override
  String get subPlanFree => 'Gratis';

  @override
  String get subStatusNone => 'Sin suscripción activa';

  @override
  String get subStatusActive => 'Activa';

  @override
  String get subStatusTrial => 'Prueba gratuita';

  @override
  String get subStatusCanceled =>
      'Cancelada: el acceso continúa hasta el final del periodo pagado';

  @override
  String get subStatusExpired => 'Caducada';

  @override
  String get subStatusGrace =>
      'Problema de pago: revisa tu método de pago en la tienda';

  @override
  String get subRenewsOn => 'Se renueva el';

  @override
  String get subAccessUntil => 'Acceso hasta';

  @override
  String get subExpiredOn => 'Caducó el';

  @override
  String get subRestore => 'Restaurar compras';

  @override
  String get subRestored => 'Compras restauradas';

  @override
  String get subRestoreNone => 'No se encontraron compras anteriores.';

  @override
  String get subUnavailable =>
      'Las compras no están disponibles en este momento.';

  @override
  String get subRestoreFailed =>
      'No se pudieron restaurar las compras. Inténtalo de nuevo.';

  @override
  String get subManage => 'Gestionar o cancelar en la tienda';

  @override
  String get subManageTitle => '¿Gestionar tu suscripción?';

  @override
  String get subManageBody =>
      'Tu suscripción se gestiona en tu cuenta de la tienda (App Store o Google Play). Tus funciones Pro siguen activas hasta el final del periodo pagado.';

  @override
  String get subOpenStore => 'Abrir la tienda';

  @override
  String get subManageFailed =>
      'No se pudo abrir la tienda. Inténtalo de nuevo.';

  @override
  String get subFooter =>
      'Las suscripciones se renuevan automáticamente hasta que las canceles en los ajustes de tu cuenta de la tienda.';

  @override
  String legalDocUnavailable(String email) {
    return 'El texto completo de este documento aún no está disponible en la app. Para recibir una copia, escribe a $email.';
  }

  @override
  String get legalDocPublished => 'El texto completo está publicado en línea.';

  @override
  String get legalDocOpen => 'Abrir el texto completo';

  @override
  String get legalDocOpenFailed =>
      'No se pudo abrir el enlace. Inténtalo de nuevo.';

  @override
  String get a11yTextSize => 'Tamaño del texto';

  @override
  String get a11ySmall => 'Pequeño';

  @override
  String get a11yMedium => 'Mediano';

  @override
  String get a11yLarge => 'Grande';

  @override
  String get a11yExtraLarge => 'Muy grande';

  @override
  String get a11yPreview => 'Vista previa';

  @override
  String get a11yPreviewText => 'Tomar con la cena para evitar molestias.';

  @override
  String get a11yNote =>
      'El tamaño del texto se aplica a toda la app de inmediato.';

  @override
  String get notifDoseTitle => 'Recordatorios de dosis';

  @override
  String get notifDoseSubtitle => 'Recordarme a la hora de cada dosis';

  @override
  String get privTitle => 'Privacidad y seguridad';

  @override
  String get privAppLockTitle => 'Bloqueo de la app';

  @override
  String get privAppLockSubtitle =>
      'Pedir tu huella, rostro o PIN del teléfono para abrir la app';

  @override
  String get privPolicy => 'Política de privacidad';

  @override
  String get privTerms => 'Términos del servicio';

  @override
  String get accTitle => 'Cuenta';

  @override
  String get accProfileInfo => 'Información del perfil';

  @override
  String get accFullName => 'Nombre completo';

  @override
  String get accEmail => 'Correo electrónico';

  @override
  String get accVerified => 'Verificado';

  @override
  String get accNotVerified => 'Sin verificar';

  @override
  String get accNoEmail => 'Sin correo registrado';

  @override
  String get accChangePhoto => 'Cambiar foto';

  @override
  String get accSecurity => 'Seguridad';

  @override
  String get accChangePassword => 'Cambiar contraseña';

  @override
  String get accChangePasswordHint =>
      'Te enviamos un enlace por correo para elegir una nueva';

  @override
  String get accResetTitle => 'Restablecer contraseña';

  @override
  String accResetBody(String email) {
    return 'Se enviará un enlace para restablecer la contraseña a $email.';
  }

  @override
  String get accSendLink => 'Enviar enlace';

  @override
  String accResetSent(String email) {
    return 'Enlace enviado a $email';
  }

  @override
  String get accResetFailed =>
      'No se pudo enviar el correo. Inténtalo de nuevo.';

  @override
  String get accSignInMethods => 'Métodos de inicio de sesión';

  @override
  String get accMethodPassword => 'Correo y contraseña';

  @override
  String get accMethodInUse => 'En uso';

  @override
  String get accSave => 'Guardar cambios';

  @override
  String get accSaving => 'Guardando...';

  @override
  String get accSaved => 'Cambios guardados';

  @override
  String get accSaveFailed => 'No se pudo guardar. Inténtalo de nuevo.';

  @override
  String get accNameEmpty => 'Escribe tu nombre';

  @override
  String get accDeletion => 'Eliminación de la cuenta';

  @override
  String get accExportData => 'Exportar datos';

  @override
  String get upgradeContinue => 'Suscribirme';

  @override
  String get upgradePriceNote =>
      'La tienda muestra el precio exacto, y cualquier prueba gratuita, antes de que confirmes.';

  @override
  String get upgradeSignInFirst => 'Inicia sesión primero.';

  @override
  String get upgradePurchaseFailed =>
      'No se pudo completar la compra. Inténtalo de nuevo.';

  @override
  String get upgradePlanUnavailable =>
      'Este plan no está disponible en este momento.';

  @override
  String get settingsLogOut => 'Cerrar sesión';

  @override
  String get settingsLogoutComingSoon => 'Cerrar sesión — próximamente';

  @override
  String settingsFooterVersion(String version, String build) {
    return 'MedRemind Care Health Suite • v$version (Compilación $build)';
  }

  @override
  String get languageTitle => 'Idioma';

  @override
  String get languageNote =>
      'La aplicación se actualiza al instante tras seleccionar un idioma.';

  @override
  String get homeGreetingMorning => 'Buenos días';

  @override
  String get homeGreetingAfternoon => 'Buenas tardes';

  @override
  String get homeGreetingEvening => 'Buenas noches';

  @override
  String homeGreetingWithName(String greeting, String name) {
    return '$greeting, $name 👋';
  }

  @override
  String homeDayStreak(int days) {
    return 'Racha de $days días';
  }

  @override
  String get homeAdd => 'Añadir';

  @override
  String get homeTodaySchedule => 'Horario de hoy';

  @override
  String get homeFilterAll => 'Todos';

  @override
  String get homeFilterPending => 'Pendientes';

  @override
  String get homeFilterTaken => 'Tomadas';

  @override
  String get homeDaily => 'Diario';

  @override
  String homeStatTaken(int count) {
    return '$count Tomadas';
  }

  @override
  String homeStatPending(int count) {
    return '$count Pendientes';
  }

  @override
  String homeStatMissed(int count) {
    return '$count Perdidas';
  }

  @override
  String get homeQuickAccess => 'ACCESO RÁPIDO';

  @override
  String get homeQuickVitals => 'Signos';

  @override
  String get homeQuickDoctors => 'Médicos';

  @override
  String get homeQuickAI => 'IA Asist';

  @override
  String get homeQuickFamily => 'Familia';

  @override
  String homeScreenComingSoon(String name) {
    return 'La pantalla de $name estará disponible pronto.';
  }

  @override
  String homeMarkedTaken(String name) {
    return '$name marcada como tomada ✓';
  }

  @override
  String homeMarkedUntaken(String name) {
    return '$name marcada como no tomada 🔄';
  }

  @override
  String homeSkipped(String name) {
    return '$name omitida';
  }

  @override
  String homeSkippedReason(String name, String reason) {
    return '$name omitida — $reason';
  }

  @override
  String homeSnoozed(String name, int minutes) {
    return '$name pospuesta — recordatorio de nuevo en $minutes min';
  }

  @override
  String homeSwitchedMember(String name) {
    return 'Cambiado a los medicamentos de $name';
  }

  @override
  String get homeActionTaken => 'Tomada';

  @override
  String get homeActionSkip => 'Omitir';

  @override
  String get homeActionSnooze => 'Posponer';

  @override
  String get homeStatusPending => 'PENDIENTE';

  @override
  String get homeStatusTaken => 'TOMADA';

  @override
  String get homeStatusUpcoming => 'PRÓXIMA';

  @override
  String get homeStatusSkipped => 'OMITIDA';

  @override
  String homeRunningLow(String name, int days) {
    return '$name por agotarse · quedan $days días';
  }

  @override
  String get homeRefill => 'Recargar →';

  @override
  String get homeSkippedNote => 'Omitida — el recordatorio volverá mañana';

  @override
  String get doseFormTablet => 'Comprimido';

  @override
  String get doseFormLiquid => 'Líquido';

  @override
  String get doseScheduleDaily => '1 vez al día';

  @override
  String get doseScheduleBeforeBreakfast => 'Antes del desayuno';

  @override
  String get doseScheduleAfterBreakfast => 'Después del desayuno';

  @override
  String get doseScheduleWithDinner => 'Con la cena';

  @override
  String doseDueSoon(String time) {
    return '$time · Pronto';
  }

  @override
  String get doseMarkTaken => 'Marcar como tomada';

  @override
  String get doseMarkUntaken => 'Marcar como no tomada';

  @override
  String get doseHideReason => 'Ocultar motivo';

  @override
  String get doseSkipDose => 'Omitir dosis';

  @override
  String get doseSnoozeFor => 'POSPONER POR';

  @override
  String get doseReasonLabel => 'Motivo (opcional)';

  @override
  String get doseReasonHint => 'p. ej., Náuseas';

  @override
  String get doseConfirmSkip => 'Confirmar omisión';

  @override
  String get dataExportTitle => 'Exportar datos';

  @override
  String get dataExportHeroTitle => 'Exportar todos mis datos';

  @override
  String get dataExportHeroSubtitle =>
      'Obtén una copia completa de todo lo guardado en tu cuenta.';

  @override
  String get dataExportBadge => 'Se crea solo en este dispositivo';

  @override
  String get dataExportIncludedTitle => 'Qué se incluye';

  @override
  String get dataExportModules => '4 módulos';

  @override
  String get dataExportIncludedProfiles => 'Todos los perfiles y medicamentos';

  @override
  String get dataExportIncludedDoses =>
      'Historial completo de dosis y adherencia';

  @override
  String get dataExportIncludedVitals => 'Signos vitales, síntomas y notas';

  @override
  String get dataExportIncludedPrescribers => 'Médicos, citas y farmacias';

  @override
  String dataExportFormatNote(String formats) {
    return 'Se crea un archivo ZIP ($formats) en este dispositivo. Tú eliges dónde guardarlo o compartirlo.';
  }

  @override
  String get dataExportFormats => 'JSON + CSV';

  @override
  String dataExportSentTo(String email) {
    return 'Datos de la cuenta $email';
  }

  @override
  String get dataExportRequest => 'Crear exportación';

  @override
  String get dataExportGenerating => 'Preparando tus datos...';

  @override
  String get dataExportSuccessTitle => '¡Exportación lista!';

  @override
  String get dataExportSuccessMessage =>
      'Se creó tu archivo ZIP. Contiene tus datos de salud, guárdalo en un lugar seguro.';

  @override
  String get dataExportQueued => 'La app no lo conserva tras compartirlo';

  @override
  String get dataExportShareAgain => 'Crear de nuevo';

  @override
  String get dataExportFailed =>
      'No se pudo crear la exportación. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get accountDeleteSheetTitle => '¿Eliminar cuenta?';

  @override
  String get accountDeleteButton => 'Eliminar cuenta';

  @override
  String accountDeleteSheetBody(int days) {
    return 'Tu cuenta se programará para eliminarse en $days días. Puedes cancelarlo desde esta pantalla hasta entonces. Después, tus perfiles, medicamentos e historial de dosis se eliminarán de forma permanente.';
  }

  @override
  String get accountDeleteExportTitle => 'Primero haz una copia de tus datos';

  @override
  String get accountDeleteExportHint =>
      'Crea una exportación ZIP de todo antes de eliminar.';

  @override
  String get accountDeleteExportButton => 'Exportar';

  @override
  String get accountDeleteConfirm => 'Programar eliminación';

  @override
  String get accountDeleteKeep => 'Conservar cuenta';

  @override
  String get accountDeleteScheduledTitle => 'Eliminación programada';

  @override
  String accountDeleteScheduledBody(int days) {
    return 'Tu cuenta se eliminará en $days días. Aún puedes cancelar.';
  }

  @override
  String get accountDeleteDueBody =>
      'El periodo de espera terminó. Tu cuenta está lista para eliminarse.';

  @override
  String get accountDeleteCancel => 'Cancelar eliminación';

  @override
  String get accountDeleteRequested => 'Eliminación programada.';

  @override
  String get accountDeleteCancelled =>
      'Eliminación cancelada. Tu cuenta sigue activa.';

  @override
  String get accountDeleteFailed =>
      'No se pudo actualizar tu solicitud. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get accountDeleteFooter =>
      'Te recomendamos exportar tus datos primero.';

  @override
  String get accountPurgeRunning => 'Eliminando tu cuenta...';

  @override
  String get accountPurgeRunningHint =>
      'Mantén la app abierta hasta que termine.';

  @override
  String get accountPurgeNeedsLogin =>
      'Por tu seguridad, inicia sesión de nuevo para terminar de eliminar tu cuenta. Todavía no se ha eliminado nada.';

  @override
  String get accountPurgeLoginButton => 'Iniciar sesión de nuevo';

  @override
  String get accountPurgeFailed =>
      'No se pudo terminar la eliminación. Lo eliminado hasta ahora sigue eliminado. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get accountPurgeRetry => 'Reintentar';

  @override
  String get accountDeleteSummaryTitle => 'Qué se eliminará';

  @override
  String accountDeleteOthersLose(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas más perderán el acceso',
      one: '1 persona más perderá el acceso',
    );
    return '$_temp0';
  }

  @override
  String accountDeleteMemberOf(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'También se te quitará de $count perfiles compartidos contigo. Sus datos siguen con sus propietarios.',
      one: 'También se te quitará de 1 perfil compartido contigo. Sus datos siguen con su propietario.',
    );
    return '$_temp0';
  }

  @override
  String get accountDeleteSubscriptionNote =>
      'Eliminar tu cuenta no cancela una suscripción de pago. Cancélala en la tienda para evitar más cobros.';

  @override
  String get accountDeleteSubscriptionButton => 'Gestionar suscripción';

  @override
  String get vitalsErrEmpty => 'Introduce un valor.';

  @override
  String get vitalsErrNotNumber => 'Introduce un número válido.';

  @override
  String vitalsErrRange(String min, String max, String unit) {
    return 'El valor debe estar entre $min y $max $unit.';
  }

  @override
  String get vitalsErrDiastolicMissing =>
      'Introduce el valor diastólico (el de abajo).';

  @override
  String vitalsErrDiastolicRange(String min, String max) {
    return 'La diastólica debe estar entre $min y $max mmHg.';
  }

  @override
  String get vitalsErrDiastolicNotLower =>
      'La diastólica debe ser menor que la sistólica.';

  @override
  String vitalsErrPulseRange(String min, String max) {
    return 'El pulso debe estar entre $min y $max lpm.';
  }

  @override
  String get vitalsErrFuture => 'La hora no puede estar en el futuro.';

  @override
  String get vitalsErrNoProfile =>
      'No hay ningún perfil seleccionado. Vuelve atrás e inténtalo de nuevo.';

  @override
  String get vitalsSaveFailed =>
      'No se pudo guardar la medición. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get vitalsSavePermission =>
      'No tienes permiso para añadir mediciones a este perfil.';

  @override
  String get vitalsOptional => 'Opcional';

  @override
  String vitalsLast(String value, String unit, String when) {
    return 'Última: $value $unit ($when)';
  }

  @override
  String get vitalsNoReadings =>
      'Aún no hay mediciones. Toca + para registrar la primera.';

  @override
  String get vitalsLoadFailed =>
      'No se pudieron cargar las mediciones. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get vitalsRetry => 'Reintentar';

  @override
  String vitalsLoggedToday(int count, int total) {
    return '$count de $total métricas registradas hoy';
  }

  @override
  String get symptomNoMedication => 'Sin medicamento vinculado';

  @override
  String get symptomPrivacyNote =>
      'Visible solo para quienes tienen acceso a los datos de salud de este perfil';

  @override
  String get healthSyncTitle => 'Sincronizar datos de salud';

  @override
  String healthSyncSubtitle(String app) {
    return 'Importa presión arterial, glucosa, peso y frecuencia cardíaca desde $app.';
  }

  @override
  String get healthSyncButton => 'Sincronizar';

  @override
  String healthSyncLast(String when) {
    return 'Última sincronización: $when';
  }

  @override
  String get healthSyncNever => 'Aún sin sincronizar';

  @override
  String healthSyncDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mediciones nuevas importadas',
      one: '1 medición nueva importada',
    );
    return '$_temp0';
  }

  @override
  String get healthSyncNothingNew => 'Ya está al día';

  @override
  String get healthSyncProOnly =>
      'La sincronización de salud forma parte del plan Pro.';

  @override
  String get healthSyncSeePlans => 'Ver planes';

  @override
  String healthSyncDenied(String app) {
    return 'No se concedió el permiso. Puedes permitir el acceso en $app.';
  }

  @override
  String healthSyncUnavailable(String app) {
    return '$app no está disponible en este dispositivo.';
  }

  @override
  String get healthSyncFailed =>
      'Falló la sincronización. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get symptomSelectMedication => 'Seleccionar medicamento (opcional)';

  @override
  String get symptomNoMedicationsFound =>
      'No se encontraron medicamentos para este perfil.';

  @override
  String get symptomErrNameEmpty => 'Introduce el nombre del síntoma.';

  @override
  String symptomErrNameTooLong(int max) {
    return 'El nombre del síntoma es demasiado largo (máx. $max caracteres).';
  }

  @override
  String symptomErrNotesTooLong(int max) {
    return 'Las notas son demasiado largas (máx. $max caracteres).';
  }

  @override
  String get symptomSaveFailed =>
      'No se pudo guardar el síntoma. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get symptomSavePermission =>
      'No tienes permiso para añadir síntomas a este perfil.';

  @override
  String get symptomRecorded => 'Síntoma registrado';

  @override
  String symptomRecordedFor(String name) {
    return 'Síntoma registrado para $name';
  }

  @override
  String dataExportLastExportNow(String timestamp) {
    return 'Última exportación: Ahora mismo ($timestamp)';
  }

  @override
  String get helpSupportTitle => 'Ayuda y soporte';

  @override
  String get helpSupportSearchHint => 'Buscar en preguntas...';

  @override
  String get helpSupportNoResults => 'No hay artículos coincidentes.';

  @override
  String get helpSupportBannerTitle => 'Atención a cuidadores y pacientes';

  @override
  String get helpSupportBannerSubtitle =>
      'Estamos aquí para mantener tus rutinas a tiempo.';

  @override
  String get helpSupportFaqHeader => 'Preguntas frecuentes';

  @override
  String helpSupportFaqCount(int count) {
    return '$count artículos';
  }

  @override
  String get helpSupportStillNeedHelp => '¿Aún necesitas ayuda?';

  @override
  String get helpSupportEmailSupport => 'Soporte por correo';

  @override
  String get helpSupportEmailAction => 'Correo';

  @override
  String get helpSupportSubmitRequest => 'Enviar una solicitud';

  @override
  String get helpSupportResponseTime => 'Respondemos por correo';

  @override
  String helpSupportVersion(String version, String build) {
    return 'MedRemind v$version (compilación $build)';
  }

  @override
  String helpSupportEmailClipped(String email) {
    return 'Escríbenos a $email';
  }

  @override
  String get faqQ1 => '¿Cómo cambio la hora de una dosis?';

  @override
  String get faqA1 =>
      'Abre tu pestaña de Horario o Medicamentos, toca la tarjeta del medicamento, selecciona Editar horario y ajusta tus alertas. Los cambios se sincronizan al instante entre los dispositivos de cuidadores.';

  @override
  String get faqQ2 => '¿Por qué no recibí un recordatorio?';

  @override
  String get faqA2 =>
      'Asegúrate de que la optimización de batería esté desactivada para MedRemind en los Ajustes del teléfono. Verifica también que las Alertas críticas y los permisos de notificación estén concedidos en los ajustes de tu sistema operativo.';

  @override
  String get faqQ3 => '¿Cómo obtengo una copia de mis datos?';

  @override
  String get faqA3 =>
      'Abre Ajustes, luego Exportar datos y toca Crear exportación. Recibes un archivo ZIP creado en tu teléfono; tú eliges dónde guardarlo o compartirlo.';

  @override
  String get faqQ4 => '¿Cómo añado un familiar?';

  @override
  String get faqA4 =>
      'Ve a Perfiles, toca Añadir y envía una invitación por correo o teléfono. Ellos aceptan el enlace para conectarse.';

  @override
  String get aboutTitle => 'Acerca de';

  @override
  String get aboutAppName => 'MedRemind';

  @override
  String aboutVersion(String version, String build) {
    return 'Versión $version (compilación $build)';
  }

  @override
  String get aboutTerms => 'Términos de servicio';

  @override
  String get aboutPrivacy => 'Política de privacidad';

  @override
  String get aboutLicenses => 'Licencias de código abierto';

  @override
  String get aboutCredits => 'Créditos';

  @override
  String get aboutCreditsDesign => 'Diseño';

  @override
  String get aboutCreditsDesignValue => 'Equipo de MedRemind';

  @override
  String get aboutCreditsDrugData => 'Datos de medicamentos';

  @override
  String get aboutCreditsDrugDataValue => 'openFDA';

  @override
  String get aboutCreditsIcons => 'Iconos';

  @override
  String get aboutCreditsIconsValue => 'Conjuntos de código abierto';

  @override
  String get aboutFooter =>
      'Hecho con cariño para familias que gestionan su salud juntas.';

  @override
  String get aboutDone => 'Listo';

  @override
  String get upgradeTitle => 'Mejorar';

  @override
  String get upgradeHeroTitle => 'Desbloquea todo el poder de MedRemind';

  @override
  String get upgradeHeroSubtitle =>
      'Interacciones, reabastecimientos, informes y uso familiar';

  @override
  String get upgradeUnlockHeader => 'Lo que desbloquearás';

  @override
  String get upgradeUnlockInteractions =>
      'Verificación de interacciones y alergias';

  @override
  String get upgradeUnlockRefills =>
      'Control de inventario y alertas de reabastecimiento';

  @override
  String get upgradeUnlockReports => 'Informes PDF/CSV para tu médico';

  @override
  String get upgradeUnlockFamily => 'Vinculación familiar';

  @override
  String get upgradeSeeComparison => 'Ver comparación completa';

  @override
  String get upgradeChoosePlan => 'Elige tu plan';

  @override
  String get upgradeMonthly => 'Mensual';

  @override
  String get upgradeAnnual => 'Anual';

  @override
  String get upgradePlanSoloName => 'Solo Pro';

  @override
  String get upgradePlanSoloSubtitle => 'Todo para una persona';

  @override
  String get upgradePlanFamilyName => 'Family Pro';

  @override
  String get upgradePlanFamilySubtitle =>
      'Perfiles vinculados + alertas de cuidadores';

  @override
  String get upgradeSelected => 'Seleccionado';

  @override
  String upgradePriceAnnual(String price) {
    return '$price/año';
  }

  @override
  String upgradePriceMonthly(String price) {
    return '$price/mes';
  }

  @override
  String get upgradeCompareAll => 'Comparar todas las funciones y planes';

  @override
  String get upgradeRestorePurchase => 'Restaurar compra';

  @override
  String get compareTitle => 'Comparar planes';

  @override
  String get compareColFeatures => 'Funciones';

  @override
  String get compareColFree => 'Gratis';

  @override
  String get compareFreeSubtitle => 'Básico';

  @override
  String get compareColSolo => 'Solo';

  @override
  String get compareSoloSubtitle => 'Una persona';

  @override
  String get compareColFamily => 'Familia';

  @override
  String get compareFamilySubtitle => 'Toda la familia';

  @override
  String get compareGroupDaily => 'Herramientas diarias de medicación';

  @override
  String get compareGroupClinical => 'Seguridad clínica y seguimiento';

  @override
  String get compareGroupFamily => 'Círculo familiar y de cuidadores';

  @override
  String get compareFeatUnlimitedMeds =>
      'Medicamentos y recordatorios ilimitados';

  @override
  String get compareFeatAdherence => 'Calendario de adherencia y rachas';

  @override
  String get compareFeatInteractions =>
      'Comprobación de interacciones y alergias';

  @override
  String get compareFeatInventory => 'Inventario y alertas de reabastecimiento';

  @override
  String get compareFeatDoctorTools => 'Herramientas de médico y citas';

  @override
  String get compareFeatReports => 'Informes de salud PDF/CSV';

  @override
  String get compareFeatHealthSync => 'Sincronización con Apple Health y Fit';

  @override
  String get compareFeatFamilyLinking => 'Vinculación familiar';

  @override
  String get compareFeatMissedDose => 'Alerta de cuidador por dosis omitida';

  @override
  String get compareFeatFamilyDashboard => 'Panel familiar combinado';

  @override
  String get compareChooseSolo => 'Elegir Solo Pro';

  @override
  String get compareChooseFamily => 'Elegir Family Pro';

  @override
  String get compareContinueFree => 'Continuar con el plan Gratis básico';

  @override
  String get paymentTitle => 'Pago exitoso';

  @override
  String get paymentProNowTitle => '¡Ahora eres Pro!';

  @override
  String paymentWelcome(String plan, String name) {
    return 'Bienvenido a $plan, $name. Todas las funciones Pro están desbloqueadas.';
  }

  @override
  String get paymentStartPro => 'Comenzar a usar Pro';

  @override
  String get paymentUnlockNote =>
      'Las verificaciones de interacciones, alertas de reabastecimiento e informes ya están activos';

  @override
  String get doctorsTitle => 'Médicos';

  @override
  String get doctorsAdd => 'Agregar médico';

  @override
  String get doctorsAdded => 'Médico agregado correctamente';

  @override
  String doctorsCountOnFile(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count médicos registrados',
      one: '1 médico registrado',
    );
    return '$_temp0';
  }

  @override
  String get doctorsEmptyTitle => 'No hay médicos registrados';

  @override
  String get doctorsEmptySubtitle => 'Agrega un médico para vincular recetas';

  @override
  String get doctorsUpcomingVisits => 'Próximas visitas';

  @override
  String doctorsAppointmentsScheduled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count citas programadas',
      one: '1 cita programada',
    );
    return '$_temp0';
  }

  @override
  String get doctorsView => 'Ver →';

  @override
  String get doctorsHint => 'Toca un médico para ver detalles o editar';

  @override
  String doctorsMedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count medicamentos',
      one: '1 medicamento',
    );
    return '$_temp0';
  }

  @override
  String get doctorsDetailsSection => 'DATOS DEL MÉDICO';

  @override
  String get doctorsFieldFullName => 'Nombre completo *';

  @override
  String get doctorsHintFullName => 'Ingresa el nombre completo';

  @override
  String get doctorsFieldSpecialty => 'Especialidad';

  @override
  String get doctorsHintSpecialty => 'Ingresa la especialidad';

  @override
  String get doctorsFieldPhone => 'Número de teléfono';

  @override
  String get doctorsHintPhone => 'Ingresa el número de teléfono';

  @override
  String get doctorsFieldClinic => 'Clínica / Dirección (opcional)';

  @override
  String get doctorsHintClinic => 'Ingresa la clínica o dirección';

  @override
  String get doctorsLinkMedications => 'VINCULAR MEDICAMENTOS';

  @override
  String get doctorsLinkPrompt => '¿Qué medicamentos receta este médico?';

  @override
  String get doctorsSave => 'Guardar médico';

  @override
  String get doctorsNameRequired => 'Ingresa el nombre completo del médico.';

  @override
  String get doctorsErrNameTooLong =>
      'El nombre debe tener 80 caracteres o menos.';

  @override
  String get doctorsErrPhone =>
      'Introduce un número de teléfono válido (de 7 a 15 dígitos).';

  @override
  String get doctorsErrTooLong => 'Uno de los campos es demasiado largo.';

  @override
  String get doctorsFieldClinicOnly => 'Clínica (opcional)';

  @override
  String get doctorsHintClinicOnly => 'Introduce el nombre de la clínica';

  @override
  String get doctorsFieldAddress => 'Dirección (opcional)';

  @override
  String get doctorsHintAddress => 'Introduce la dirección';

  @override
  String get doctorsEditTitle => 'Editar médico';

  @override
  String get doctorsUpdated => 'Médico actualizado';

  @override
  String get doctorsSaveFailed =>
      'No se pudo guardar el médico. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get doctorsLoadFailed =>
      'No se pudieron cargar los médicos. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get doctorsRetry => 'Reintentar';

  @override
  String get doctorsDeleteAction => 'Eliminar médico';

  @override
  String get doctorsDeleteTitle => '¿Eliminar este médico?';

  @override
  String doctorsDeleteBody(String name) {
    return 'Se eliminará a $name. Las citas y los medicamentos se conservan, pero ya no indicarán a este médico.';
  }

  @override
  String get doctorsDeleted => 'Médico eliminado';

  @override
  String get doctorsDeleteFailed =>
      'No se pudo eliminar el médico. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get doctorsNoMeds => 'Aún no hay medicamentos activos para vincular.';

  @override
  String get doctorsMedsLoadFailed => 'No se pudieron cargar los medicamentos.';

  @override
  String get doctorsNoMedsLinked => 'Sin medicamentos vinculados';

  @override
  String get doctorsLinkFailed =>
      'Médico guardado, pero no se pudieron vincular los medicamentos. Abre el médico para intentarlo de nuevo.';

  @override
  String get doctorsReplacesOtherDoctor =>
      'Al vincular un medicamento aquí se reemplaza el médico que tenía antes.';

  @override
  String get apptTitle => 'Citas';

  @override
  String get apptUpcoming => 'Próximas';

  @override
  String get apptPast => 'Pasadas';

  @override
  String get apptStatusUpcoming => 'PRÓXIMA';

  @override
  String get apptStatusPast => 'PASADA';

  @override
  String get apptNoUpcoming => 'No hay citas próximas';

  @override
  String get apptNoPast => 'No hay citas pasadas';

  @override
  String get apptListHint => 'Toca una cita para verla o editarla';

  @override
  String get apptResources => 'RECURSOS CLÍNICOS';

  @override
  String get apptMyPrescribers => 'Mis médicos';

  @override
  String get apptQuestionsForDoctor => 'Preguntas para mi médico';

  @override
  String get apptQuestionsSubtitle =>
      'Guarda una lista para preguntar en tu visita';

  @override
  String get apptLoadFailed =>
      'No se pudieron cargar las citas. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get apptRetry => 'Reintentar';

  @override
  String get apptAddTitle => 'Añadir cita';

  @override
  String get apptEditTitle => 'Editar cita';

  @override
  String get apptDetailsSection => 'DETALLES DE LA CITA';

  @override
  String get apptDateTime => 'Fecha y hora';

  @override
  String get apptDateTimeHint => 'Toca para cambiar';

  @override
  String get apptDoctor => 'Médico';

  @override
  String get apptSelectDoctor => 'Seleccionar médico';

  @override
  String get apptNoDoctor => 'Sin médico';

  @override
  String get apptPickDoctorTitle => 'Seleccionar médico';

  @override
  String get apptNoDoctorsOnFile =>
      'Aún no hay médicos. Puedes añadir uno en Médicos.';

  @override
  String get apptType => 'Tipo de cita';

  @override
  String get apptTypeFollowUp => 'Seguimiento';

  @override
  String get apptTypeCheckup => 'Chequeo';

  @override
  String get apptTypeLabReview => 'Revisión de análisis';

  @override
  String get apptTypeOther => 'Otro';

  @override
  String get apptLocation => 'Lugar (opcional)';

  @override
  String get apptLocationHint => 'p. ej. Clínica City Care, Consultorio 4';

  @override
  String get apptNotes => 'Notas';

  @override
  String get apptOptional => 'Opcional';

  @override
  String get apptNotesHint =>
      'p. ej. Llevar los últimos análisis, preguntar por cambios de dosis...';

  @override
  String get apptRemindersTitle => 'Recordatorios';

  @override
  String get apptRemindersSubtitle =>
      'Recibe una notificación en este teléfono antes de la cita.';

  @override
  String get apptOffsetWeek => '1 semana antes';

  @override
  String get apptOffsetDay => '1 día antes';

  @override
  String get apptOffsetHours2 => '2 horas antes';

  @override
  String get apptOffsetHour => '1 hora antes';

  @override
  String get apptOffsetMinutes30 => '30 minutos antes';

  @override
  String apptOffsetCustom(int minutes) {
    return '$minutes min antes';
  }

  @override
  String get apptReminderNoteTitle => 'Recordatorios en el teléfono';

  @override
  String get apptReminderNote =>
      'Los recordatorios se programan en este teléfono. Se vuelven a programar al abrir la app en un teléfono nuevo.';

  @override
  String get apptSave => 'Guardar cita';

  @override
  String get apptSaved => 'Cita añadida';

  @override
  String get apptUpdated => 'Cita actualizada';

  @override
  String get apptDeleted => 'Cita eliminada';

  @override
  String get apptSaveFailed =>
      'No se pudo guardar la cita. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get apptDeleteFailed =>
      'No se pudo eliminar la cita. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get apptDeleteTitle => '¿Eliminar esta cita?';

  @override
  String get apptDeleteBody => 'Se eliminarán la cita y sus recordatorios.';

  @override
  String get apptDeleteAction => 'Eliminar cita';

  @override
  String get apptErrFuture => 'Selecciona una fecha y hora futuras.';

  @override
  String get apptErrTooLong => 'El lugar o las notas son demasiado largos.';

  @override
  String get apptErrReminders => 'Elige como máximo 5 recordatorios.';

  @override
  String apptNotifTitle(String doctor) {
    return 'Cita con $doctor';
  }

  @override
  String get apptNotifTitleNoDoctor => 'Próxima cita';

  @override
  String apptNotifBody(String type, String when) {
    return '$type · $when';
  }

  @override
  String get apptChannelName => 'Recordatorios de citas';

  @override
  String get apptChannelDesc => 'Recordatorios de próximas citas médicas';

  @override
  String get notesTitle => 'Notas para el médico';

  @override
  String get notesBanner =>
      'Estas notas pasan a tu próxima cita: márcalas cuando las hayas tratado.';

  @override
  String get notesAddHint => 'Añade una pregunta o nota...';

  @override
  String notesLinkSwitch(String when) {
    return 'Vincular a la próxima cita ($when)';
  }

  @override
  String notesLinkedTag(String when) {
    return 'Cita: $when';
  }

  @override
  String get notesDiscussed => 'Tratada';

  @override
  String notesSummary(int open, int done) {
    return '$open abiertas · $done tratadas';
  }

  @override
  String get notesClearDiscussed => 'Borrar tratadas';

  @override
  String get notesClearTitle => '¿Borrar las notas tratadas?';

  @override
  String notesClearBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se eliminarán $count notas tratadas.',
      one: 'Se eliminará 1 nota tratada.',
    );
    return '$_temp0';
  }

  @override
  String get notesCleared => 'Notas tratadas borradas';

  @override
  String get notesEditTitle => 'Editar nota';

  @override
  String get notesEditHint => 'Escribe una pregunta o nota...';

  @override
  String get notesSave => 'Guardar';

  @override
  String get notesNextAppointment => 'Próxima cita';

  @override
  String get notesEmptyTitle => 'Aún no hay notas';

  @override
  String get notesEmptySubtitle =>
      'Añade una pregunta para tratar en tu próxima cita.';

  @override
  String get notesDeleted => 'Nota eliminada';

  @override
  String get notesDeleteTitle => '¿Eliminar esta nota?';

  @override
  String get notesDeleteAction => 'Eliminar';

  @override
  String get notesErrEmpty => 'Escribe una pregunta o nota.';

  @override
  String get notesErrTooLong => 'Una nota puede tener hasta 500 caracteres.';

  @override
  String get notesSaveFailed =>
      'No se pudo guardar la nota. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get notesLoadFailed =>
      'No se pudieron cargar las notas. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get notesRetry => 'Reintentar';

  @override
  String notesToday(String time) {
    return 'Hoy, $time';
  }

  @override
  String notesYesterday(String time) {
    return 'Ayer · $time';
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
      other: '$count preguntas abiertas',
      one: '1 pregunta abierta',
      zero: 'Sin preguntas abiertas',
    );
    return '$_temp0';
  }

  @override
  String get proGateTitle => 'Función de Solo Pro';

  @override
  String get proGateBody =>
      'Los médicos, las citas y las notas para el médico forman parte del plan Solo Pro. Lo que ya guardaste sigue aquí y puedes verlo o eliminarlo.';

  @override
  String get proGateSeePlans => 'Ver planes';

  @override
  String get proReadOnlyBanner =>
      'Solo lectura en el plan gratuito. Pasa a Solo Pro para añadir o cambiar.';

  @override
  String get medsTitle => 'Medicamentos';

  @override
  String medsMemberMedications(String name) {
    return 'Medicamentos de $name';
  }

  @override
  String medsActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count medicamentos activos',
      one: '1 medicamento activo',
    );
    return '$_temp0';
  }

  @override
  String get medsManageHeader => 'GESTIONAR';

  @override
  String get medsInventory => 'Inventario';

  @override
  String medsLowBadge(int count) {
    return '$count BAJO';
  }

  @override
  String get medsAllergies => 'Alergias';

  @override
  String get medsSideEffects => 'Efectos secundarios';

  @override
  String get medsPharmacy => 'Farmacia';

  @override
  String get medsSearchHint => 'Buscar medicamentos...';

  @override
  String medsTabActive(int count) {
    return 'Activos ($count)';
  }

  @override
  String medsTabArchived(int count) {
    return 'Archivados ($count)';
  }

  @override
  String get medsEmptyArchived => 'No hay medicamentos archivados';

  @override
  String get medsEmpty => 'No se encontraron medicamentos';

  @override
  String medsMovedToArchived(String name) {
    return '$name movido a Archivados';
  }

  @override
  String get medsDiscontinueError =>
      'No se pudo suspender el medicamento. Inténtalo de nuevo.';

  @override
  String get medsDiscontinueBarrierLabel => 'Cerrar suspender medicamento';

  @override
  String get medsDiscontinue => 'Suspender';

  @override
  String get medsLowStock => 'STOCK BAJO';

  @override
  String get medsBadgeActive => 'ACTIVO';

  @override
  String get medsScheduleNotSet => 'Horario no definido';

  @override
  String get medsFrequencyAsNeeded => 'Según necesidad';

  @override
  String medsFrequencySelectedDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '${count}x en días seleccionados',
      one: '1x en días seleccionados',
    );
    return '$_temp0';
  }

  @override
  String medsFrequencyCyclical(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '${count}x cíclico',
      one: '1x cíclico',
    );
    return '$_temp0';
  }

  @override
  String get medsFrequencyTapering => 'Pauta descendente';

  @override
  String medsFrequencyDaily(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '${count}x al día',
      one: '1x al día',
    );
    return '$_temp0';
  }

  @override
  String medsNextDoseTomorrow(String time) {
    return 'Mañana $time';
  }

  @override
  String medsNextDoseWeekday(String day, String time) {
    return '$day $time';
  }

  @override
  String medsEnds(String date) {
    return 'Termina el $date';
  }

  @override
  String medsNext(String time) {
    return 'Próxima: $time';
  }

  @override
  String get medsWeekdayMon => 'lun';

  @override
  String get medsWeekdayTue => 'mar';

  @override
  String get medsWeekdayWed => 'mié';

  @override
  String get medsWeekdayThu => 'jue';

  @override
  String get medsWeekdayFri => 'vie';

  @override
  String get medsWeekdaySat => 'sáb';

  @override
  String get medsWeekdaySun => 'dom';

  @override
  String get medsFormCapsule => 'Cápsula';

  @override
  String get medsFormDrops => 'Gotas';

  @override
  String get medsFormInjection => 'Inyección';

  @override
  String medsDayOf(int day, int total) {
    return 'Día $day de $total';
  }

  @override
  String medsDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'quedan $count días',
      one: 'queda 1 día',
    );
    return '$_temp0';
  }

  @override
  String medsUnitTablet(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'comprimidos',
      one: 'comprimido',
    );
    return '$_temp0';
  }

  @override
  String medsUnitCapsule(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'cápsulas',
      one: 'cápsula',
    );
    return '$_temp0';
  }

  @override
  String medsUnitBottle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'frascos',
      one: 'frasco',
    );
    return '$_temp0';
  }

  @override
  String medsUnitDose(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dosis',
      one: 'dosis',
    );
    return '$_temp0';
  }

  @override
  String get inventoryTitle => 'Inventario';

  @override
  String inventoryMedicationsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count medicamentos',
      one: '1 medicamento',
    );
    return '$_temp0';
  }

  @override
  String get inventoryTrackedSupply => 'Suministro registrado';

  @override
  String inventoryLowStockCount(int count) {
    return '$count STOCK BAJO';
  }

  @override
  String get inventoryFilterAll => 'Todos';

  @override
  String get inventoryFilterLow => 'Stock bajo';

  @override
  String get inventoryFilterOk => 'OK';

  @override
  String get inventoryEmptyFilter => 'No hay medicamentos en este filtro';

  @override
  String get inventoryStatusLow => 'BAJO';

  @override
  String get inventoryStatusOk => 'OK';

  @override
  String get inventoryRunningLow => 'Por agotarse — pide reabastecimiento';

  @override
  String get inventoryRefill => 'Recargar →';

  @override
  String get inventoryAdjustCount => 'Ajustar cantidad';

  @override
  String get inventorySufficient => 'Suministro suficiente';

  @override
  String get inventoryEdit => 'Editar';

  @override
  String inventoryCountUpdated(String name, int count) {
    return '$name actualizado a $count';
  }

  @override
  String inventorySupplyDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '~$count días',
      one: '~1 día',
    );
    return '$_temp0';
  }

  @override
  String get inventoryAdjustSave => 'Guardar cantidad';

  @override
  String inventoryCurrentOnHand(int quantity, String unit) {
    return 'Disponible actual: $quantity $unit';
  }

  @override
  String inventoryAfterRefill(int quantity) {
    return 'Tras reabastecer: $quantity';
  }

  @override
  String inventoryFullBottle(int quantity) {
    return 'Frasco completo: $quantity';
  }

  @override
  String inventoryHalfPack(int quantity) {
    return 'Medio paquete: $quantity';
  }

  @override
  String get addManualColorWhite => 'Blanco';

  @override
  String get addManualColorYellow => 'Amarillo';

  @override
  String get addManualColorPink => 'Rosa';

  @override
  String get addManualColorBlue => 'Azul';

  @override
  String get addManualColorOrange => 'Naranja';

  @override
  String get addManualColorPeach => 'Durazno';

  @override
  String get addManualColorGreen => 'Verde';

  @override
  String get addManualDraftSaved => 'Borrador guardado: ¡complétalo más tarde!';

  @override
  String get addMedTitle => 'Agregar medicamento';

  @override
  String get addManualRxVerified => 'RX VERIFICADA';

  @override
  String get medsMedicationDetails => 'DETALLES DEL MEDICAMENTO';

  @override
  String get medsFieldName => 'Nombre del medicamento';

  @override
  String get medsFieldStrength => 'Concentración';

  @override
  String get medsFieldForm => 'Forma del medicamento';

  @override
  String get addManualSelectForm => 'Seleccionar forma';

  @override
  String get addManualColorOptional => 'Color (opcional)';

  @override
  String get medsFieldInstructions => 'Instrucciones especiales';

  @override
  String get addManualOptional => 'Opcional';

  @override
  String get addManualInstructionsHint =>
      'p. ej. Tomar con comida después del desayuno, evitar toronja...';

  @override
  String get addManualContinueToSchedule => 'Continuar al horario →';

  @override
  String get addManualSaveDraft => 'Guardar como borrador';

  @override
  String get addManualNameHint => 'Ingresa el nombre del medicamento';

  @override
  String get addManualMatchesIndex => 'Coincide con el índice clínico';

  @override
  String get addManualStrengthHint => 'p. ej. 500';

  @override
  String get addManualFormOther => 'Otra';

  @override
  String get addManualFormOtherSubtitle => 'Ingresa otra forma de medicamento';

  @override
  String get addManualCustomForm => 'Forma personalizada';

  @override
  String get addManualCustomFormHint =>
      'p. ej. Crema, Inhalador, Parche, Aerosol...';

  @override
  String get addManualCustomFormRequired => 'Ingresa la forma del medicamento';

  @override
  String get addManualInteractionTitle =>
      'Verificaciones automáticas de interacción';

  @override
  String get addManualInteractionBody =>
      'Compararemos esta dosis con tus medicamentos ya registrados en el siguiente paso.';

  @override
  String get addMedScanLabel => 'Escanear etiqueta';

  @override
  String get addMedSearch => 'Buscar';

  @override
  String get addMedManualEntry => 'Entrada manual';

  @override
  String addMedMatchingCount(int count) {
    return 'Medicamentos coincidentes ($count)';
  }

  @override
  String get addMedTipTitle => 'Consejo: revisa el envase';

  @override
  String get addMedTipBody =>
      'Elige la opción que coincida con el nombre y la concentración impresos en el envase de tu medicamento.';

  @override
  String get addMedSearchFailed => 'No se pudo buscar. Inténtalo de nuevo.';

  @override
  String get addMedCheckFailedTitle => 'No se pudo comprobar las interacciones';

  @override
  String get addMedCheckFailedBody =>
      'No pudimos leer tus otros medicamentos, así que este no se comprobó por duplicados ni interacciones. Inténtalo de nuevo o continúa sin la comprobación.';

  @override
  String get addMedCheckSkip => 'Continuar sin comprobar';

  @override
  String get addMedCantFind => '¿No encuentras tu medicamento?';

  @override
  String get addMedAddManually => 'Agregar manualmente';

  @override
  String get addMedEmptyTitle => 'Busca un medicamento';

  @override
  String get addMedEmptySubtitle =>
      'Escribe el nombre arriba o escanea su etiqueta';

  @override
  String get addMedNoResultsTitle => 'No se encontraron medicamentos';

  @override
  String addMedNoResultsFor(String query) {
    return 'Sin resultados para \"$query\"';
  }

  @override
  String get addMedSelectAction => 'Seleccionar ›';

  @override
  String get reviewScanNameRequired => 'Ingresa el nombre del medicamento.';

  @override
  String get reviewScanStrengthRequired =>
      'Ingresa la concentración del medicamento.';

  @override
  String get reviewScanTitle => 'Revisar escaneo';

  @override
  String get scanCaptureFailed => 'Captura fallida, inténtalo de nuevo.';

  @override
  String get scanCaptureError =>
      'No se pudo capturar la imagen. Inténtalo de nuevo.';

  @override
  String get scanGalleryError =>
      'No se pudo abrir la imagen. Inténtalo de nuevo.';

  @override
  String scanDetectedOne(String name) {
    return '✓ Detectado: $name';
  }

  @override
  String scanDetectedCount(int count) {
    return '✓ $count medicamentos detectados';
  }

  @override
  String get scanTextNoMedicine =>
      'Se detectó texto, pero no se pudieron identificar los detalles del medicamento.';

  @override
  String get scanNoText =>
      'No se detectó texto. Mantén el documento claro, plano y bien iluminado.';

  @override
  String get scanReadError => 'No se pudo leer la imagen. Inténtalo de nuevo.';

  @override
  String get scanRescanAgain => 'Escanea el medicamento de nuevo.';

  @override
  String get scanFitFrameHint =>
      'Coloca la etiqueta del medicamento o la receta completa dentro del marco';

  @override
  String get scanEnterManually => 'Ingresar medicamento manualmente';

  @override
  String get scanRetakePhoto => 'Tomar foto de nuevo';

  @override
  String get scanReadingPrescription => 'Leyendo receta...';

  @override
  String get scanStatusReading => 'LEYENDO';

  @override
  String get scanStatusFound => 'ENCONTRADO';

  @override
  String get scanStatusInFrame => 'EN MARCO';

  @override
  String get scanStatusReady => 'LISTO';

  @override
  String get scanCameraUnavailable => 'Cámara no disponible';

  @override
  String get scanStartingCamera => 'Iniciando cámara...';

  @override
  String get scanCapturingDocument => 'Capturando documento...';

  @override
  String get scanReadingMedicineText => 'Leyendo texto del medicamento...';

  @override
  String get scanMedicineDetected => 'Medicamento detectado';

  @override
  String scanMedicinesDetected(int count) {
    return '$count medicamentos detectados';
  }

  @override
  String get scanImageCaptured => 'Imagen capturada';

  @override
  String get scanMedicineOrRxDetected => 'Medicamento o receta detectados';

  @override
  String get scanPointCameraHint => 'Apunta la cámara al medicamento o receta';

  @override
  String get scanFlash => 'Flash';

  @override
  String get scanShutter => 'Escanear';

  @override
  String get scanGallery => 'Galería';

  @override
  String get scanTryAgain => 'Reintentar';

  @override
  String scanMedicineBadgeNumber(int index) {
    return 'MEDICAMENTO $index DETECTADO';
  }

  @override
  String get scanMedicineBadgeSingular => 'MEDICAMENTO DETECTADO';

  @override
  String get scanFieldStrength => 'Concentración';

  @override
  String get scanFieldForm => 'Forma';

  @override
  String get scanFieldFrequency => 'Frecuencia';

  @override
  String get medsFieldInstructionsShort => 'Instrucciones';

  @override
  String get scanReviewAdd => 'Revisar y agregar medicamento';

  @override
  String get stepSchedule => 'Horario';

  @override
  String get reviewScanScanned => 'ESCANEADO';

  @override
  String get reviewScanReadSuccess =>
      'Hemos leído estos datos de tu etiqueta: ¡revisa y corrige si es necesario!';

  @override
  String get reviewScanInstructionsHint =>
      'Ingresa las instrucciones del medicamento';

  @override
  String get reviewScanStrengthUnclear =>
      'El campo de concentración no fue claro en la foto: verifícalo manualmente.';

  @override
  String get reviewScanRequired => 'OBLIGATORIO';

  @override
  String get reviewScanStrengthHint => 'Ingresa la concentración, p. ej. 500mg';

  @override
  String get reviewScanConfirmContinue => 'Confirmar y continuar →';

  @override
  String get couldNotLoadSettings => 'No se pudieron cargar los ajustes';

  @override
  String get notificationsTitle => 'Notificaciones';

  @override
  String get sectionAlertTypes => 'Tipos de alerta';

  @override
  String get sectionEscalationTiming => 'Tiempo de repetición';

  @override
  String get sectionQuietHours => 'Horas de silencio';

  @override
  String get escalationLabel => 'Recordar de nuevo después de';

  @override
  String get escalationMinutesDesc =>
      'Si una dosis no se confirma, recordar de nuevo';

  @override
  String get quietHoursLabel => 'Horas de silencio';

  @override
  String get quietHoursDoseNote =>
      'El horario de silencio solo retrasa los avisos de reposición y de citas. Tus recordatorios de dosis siempre suenan a su hora.';

  @override
  String get btnSavePreferences => 'Guardar preferencias';

  @override
  String get snackbarSaved => 'Preferencias guardadas';

  @override
  String get snackbarSavedDone => '¡Preferencias guardadas!';

  @override
  String minutesFormat(int minutes) {
    return '$minutes minutos';
  }

  @override
  String get appBlockedUpdateTitle => 'Actualización necesaria';

  @override
  String get appBlockedUpdateBody =>
      'Esta versión de MedRemind ya no es compatible. Actualízala para continuar. Los recordatorios ya programados en este dispositivo seguirán sonando.';

  @override
  String get appBlockedUpdateButton => 'Actualizar ahora';

  @override
  String get appBlockedMaintenanceTitle => 'En mantenimiento';

  @override
  String get appBlockedMaintenanceBody =>
      'MedRemind no está disponible por un momento mientras hacemos mejoras. Los recordatorios ya programados en este dispositivo seguirán sonando. Inténtalo de nuevo pronto.';

  @override
  String get appBlockedRetryButton => 'Reintentar';

  @override
  String get legalReconsentTitle => 'Acepta nuestras condiciones';

  @override
  String get legalReconsentBody =>
      'Para seguir usando MedRemind, revisa y acepta las Condiciones del servicio y la Política de privacidad. Los recordatorios ya programados en este dispositivo seguirán sonando.';

  @override
  String get legalReconsentAgree =>
      'He leído y acepto los Términos de servicio y la Política de privacidad';

  @override
  String get legalReconsentAccept => 'Aceptar y continuar';

  @override
  String get legalReconsentSignOut => 'Cerrar sesión';

  @override
  String get legalReconsentError =>
      'No se pudo guardar tu elección. Inténtalo de nuevo.';

  @override
  String get supportRequestTitle => 'Enviar una solicitud';

  @override
  String get supportRequestIntro =>
      'Cuéntanos qué salió mal o qué necesitas. Nuestro equipo te responderá por correo.';

  @override
  String get supportRequestSubjectLabel => 'Asunto';

  @override
  String get supportRequestSubjectHint => 'p. ej. Los recordatorios no suenan';

  @override
  String get supportRequestBodyLabel => 'Detalles';

  @override
  String get supportRequestBodyHint =>
      'Describe el problema y lo que esperabas que pasara';

  @override
  String get supportRequestSend => 'Enviar solicitud';

  @override
  String get supportRequestSubjectRequired => 'Ingresa un asunto';

  @override
  String get supportRequestBodyRequired => 'Describe tu solicitud';

  @override
  String get supportRequestSent =>
      'Solicitud enviada. Gracias: te responderemos por correo.';

  @override
  String get supportRequestQueued =>
      'Sin conexión. Tu solicitud está guardada y se enviará automáticamente cuando vuelvas a estar en línea.';

  @override
  String get supportRequestError =>
      'No se pudo enviar tu solicitud. Inténtalo de nuevo.';

  @override
  String get supportRequestSignIn => 'Inicia sesión para enviar una solicitud.';

  @override
  String helpSupportEmailOpenFailed(String email) {
    return 'No se pudo abrir tu app de correo. Escríbenos a $email';
  }

  @override
  String get appLockTitle => 'MedRemind está bloqueada';

  @override
  String get appLockSubtitle =>
      'Desbloquea con tu huella, rostro o PIN del teléfono para continuar.';

  @override
  String get appLockUnlock => 'Desbloquear';

  @override
  String get appLockSignOut => 'Cerrar sesión';

  @override
  String get appLockReasonUnlock => 'Desbloquear MedRemind';

  @override
  String get appLockReasonEnable =>
      'Confirma para activar el bloqueo de la app';

  @override
  String get appLockReasonDisable =>
      'Confirma para desactivar el bloqueo de la app';

  @override
  String get appLockUnsupported =>
      'Primero configura un bloqueo de pantalla o una huella en este teléfono para usar el bloqueo de la app.';

  @override
  String get appLockNotVerified =>
      'No se pudo verificar que eres tú. Inténtalo de nuevo.';

  @override
  String get rptTitle => 'Crear informe';

  @override
  String get rptProfile => 'PERFIL';

  @override
  String get rptProfileHelp => 'El informe es del perfil que estás viendo.';

  @override
  String get rptDateRange => 'PERIODO';

  @override
  String rptDaysTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '1 día',
    );
    return '$_temp0';
  }

  @override
  String get rptPreset7 => 'Últimos 7 días';

  @override
  String get rptPreset30 => 'Últimos 30 días';

  @override
  String get rptPreset90 => 'Últimos 90 días';

  @override
  String get rptPresetCustom => 'Personalizado';

  @override
  String get rptFrom => 'DESDE';

  @override
  String get rptTo => 'HASTA';

  @override
  String get rptErrFromAfterTo =>
      'La fecha de inicio debe ser anterior a la de fin.';

  @override
  String get rptErrTooLong => 'Un informe puede abarcar como máximo 365 días.';

  @override
  String get rptErrFuture => 'La fecha de fin no puede ser futura.';

  @override
  String get rptData => 'DATOS A INCLUIR';

  @override
  String rptSelectedCount(int count) {
    return '$count seleccionados';
  }

  @override
  String get rptOptAdherence => 'Adherencia';

  @override
  String get rptOptVitals => 'Signos vitales';

  @override
  String get rptOptSideEffects => 'Efectos secundarios';

  @override
  String get rptOptAdherenceDesc =>
      'Dosis tomadas, perdidas y omitidas por día y medicamento';

  @override
  String get rptOptVitalsDesc =>
      'Presión arterial, glucosa, peso y frecuencia cardíaca';

  @override
  String get rptOptSideEffectsDesc => 'Síntomas, gravedad y notas';

  @override
  String get rptHealthAccessNote =>
      'Los signos vitales y los efectos secundarios requieren acceso a la salud de este perfil.';

  @override
  String get rptSelectOne => 'Selecciona al menos un tipo de datos.';

  @override
  String get rptSummaryTitle => 'Tu informe incluirá';

  @override
  String get rptLargeNote =>
      'Un periodo largo puede tardar un poco más en prepararse.';

  @override
  String get rptGenerate => 'Generar informe';

  @override
  String get rptLoadingData => 'Cargando tus datos…';

  @override
  String get rptBuilding => 'Preparando PDF y CSV…';

  @override
  String get rptPrivacyNote =>
      'El informe se crea en este teléfono. No se envía nada a un servidor.';

  @override
  String get rptReadyTitle => 'Informe listo';

  @override
  String rptSectionNotIncluded(String section) {
    return 'No incluido: $section';
  }

  @override
  String rptSectionTruncated(String section) {
    return 'Solo se incluyen las entradas más recientes: $section';
  }

  @override
  String rptFileInfo(String pdf, String csv) {
    return 'PDF $pdf · CSV $csv';
  }

  @override
  String get rptNoDataTitle => 'No hay datos en este periodo';

  @override
  String get rptNoDataBody =>
      'No hay nada que informar en estas fechas. Prueba un periodo más largo.';

  @override
  String get rptTooLargeTitle => 'Este periodo es demasiado grande';

  @override
  String get rptTooLargeBody =>
      'Elige un periodo más corto e inténtalo de nuevo.';

  @override
  String get rptErrorTitle => 'No se pudo crear el informe';

  @override
  String get rptErrorBody => 'Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get rptTryAgain => 'Reintentar';

  @override
  String get rptChangeOptions => 'Cambiar periodo u opciones';

  @override
  String get rptLTitle => 'Informe de salud de MedRemind';

  @override
  String get rptLSubtitle => 'Informe de adherencia a la medicación';

  @override
  String get rptLProfile => 'Perfil';

  @override
  String get rptLDateRange => 'Periodo';

  @override
  String get rptLGeneratedAt => 'Generado el';

  @override
  String get rptLDisclaimerLabel => 'Aviso';

  @override
  String get rptLDisclaimer =>
      'Este informe se genera con la información introducida en la app. No es un diagnóstico médico. Coméntalo con tu médico.';

  @override
  String get rptLAdherenceSummary => 'Resumen de adherencia';

  @override
  String get rptLAdherenceByDay => 'Adherencia por día';

  @override
  String get rptLAdherenceByMedication => 'Adherencia por medicamento';

  @override
  String get rptLMissedReasons => 'Dosis perdidas y omitidas por motivo';

  @override
  String get rptLVitals => 'Signos vitales (resumen diario)';

  @override
  String get rptLSideEffects => 'Efectos secundarios';

  @override
  String get rptLDate => 'Fecha';

  @override
  String get rptLDateTime => 'Fecha y hora';

  @override
  String get rptLMedication => 'Medicamento';

  @override
  String get rptLTaken => 'Tomadas';

  @override
  String get rptLMissed => 'Perdidas';

  @override
  String get rptLSkipped => 'Omitidas';

  @override
  String get rptLPending => 'Pendientes';

  @override
  String get rptLAdherencePercent => 'Adherencia %';

  @override
  String get rptLReason => 'Motivo';

  @override
  String get rptLCount => 'Cantidad';

  @override
  String get rptLType => 'Tipo';

  @override
  String get rptLReadings => 'Mediciones';

  @override
  String get rptLAverage => 'Promedio';

  @override
  String get rptLMin => 'Mín.';

  @override
  String get rptLMax => 'Máx.';

  @override
  String get rptLUnit => 'Unidad';

  @override
  String get rptLSymptom => 'Síntoma';

  @override
  String get rptLSeverity => 'Gravedad (1-5)';

  @override
  String get rptLNotes => 'Notas';

  @override
  String get rptLReasonForgot => 'Olvido';

  @override
  String get rptLReasonSideEffect => 'Efecto secundario';

  @override
  String get rptLReasonRanOut => 'Se acabó';

  @override
  String get rptLReasonOther => 'Otro';

  @override
  String get rptLReasonUnspecified => 'Sin motivo indicado';

  @override
  String get rptLVitalBloodPressure => 'Presión arterial';

  @override
  String get rptLVitalGlucose => 'Glucosa';

  @override
  String get rptLVitalWeight => 'Peso';

  @override
  String get rptLVitalHeartRate => 'Frecuencia cardíaca';

  @override
  String get rptLNoData => 'No hay datos en este periodo';

  @override
  String get rptLNotAvailable =>
      'No disponible (sin acceso, o no se pudo cargar)';

  @override
  String get rptLTruncated =>
      'Solo se muestran las entradas más recientes (límite alcanzado)';

  @override
  String get rptLOverallAdherence => 'Adherencia general';

  @override
  String get rptLDecidedDoses => 'dosis con resultado';

  @override
  String get rptLDayOverview => 'Día a día';

  @override
  String get rptLLegendAllTaken => 'Todas tomadas';

  @override
  String get rptLLegendMissed => 'Perdidas';

  @override
  String get rptLLegendSkipped => 'Omitidas';

  @override
  String get rptLLegendPending => 'Pendientes';

  @override
  String get rptLLegendNoDoses => 'Sin dosis';

  @override
  String rptLPage(int page, int pages) {
    return 'Página $page de $pages';
  }

  @override
  String get rptPreviewPdf => 'Vista previa del PDF';

  @override
  String get rptSharePdf => 'Compartir PDF';

  @override
  String get rptShareCsv => 'Compartir CSV';

  @override
  String get rptShareFailed =>
      'No se pudo compartir el archivo. Inténtalo de nuevo.';

  @override
  String get rptViewerTitle => 'Vista previa del PDF';

  @override
  String get rptShareSubject => 'Informe de salud de MedRemind';

  @override
  String get rptViewerError => 'No se pudo mostrar el PDF.';

  @override
  String get rptProTitle => 'Los informes más largos son una función Pro';

  @override
  String get rptProBody =>
      'Los informes gratuitos cubren los últimos 7 días. Con Solo Pro puedes crear informes de 30 días, 90 días o cualquier rango de hasta un año.';

  @override
  String get rptProBadge => 'Pro';

  @override
  String get aiConsentTitle => 'Antes de usar el asistente de IA';

  @override
  String get aiConsentIntro =>
      'El asistente muestra orientación segura y datos de las etiquetas oficiales de tus medicamentos. Las respuestas escritas por IA aún no están disponibles, así que no se envía nada a ningún servicio de IA.';

  @override
  String get aiConsentSentTitle => 'Qué se guarda y se comparte';

  @override
  String get aiConsentSentBody =>
      'Tus chats se guardan en tu cuenta de MedRemind hasta que los elimines. Para buscar una etiqueta, el nombre del medicamento se envía al servicio público de etiquetas de la FDA (openFDA).';

  @override
  String get aiConsentNeverTitle => 'Qué no se envía en la búsqueda';

  @override
  String get aiConsentNeverBody =>
      'Tu nombre, fecha de nacimiento, correo, teléfono ni ningún otro dato sobre ti.';

  @override
  String get aiConsentLimits =>
      'El asistente no es un médico. Nunca cambia tus dosis, nunca diagnostica y siempre dirige las preguntas médicas a tu médico o farmacéutico. Puedes desactivarlo en cualquier momento en Ajustes > Privacidad y seguridad.';

  @override
  String get aiConsentAgree => 'Acepto';

  @override
  String get aiConsentNotNow => 'Ahora no';

  @override
  String get aiConsentSaveFailed =>
      'No se pudo guardar tu elección. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get aiSettingTitle => 'Asistente de IA';

  @override
  String get aiSettingSubtitle =>
      'Usar el asistente y guardar sus chats en tu cuenta';

  @override
  String get aiSettingWithdrawn => 'El asistente de IA está desactivado';

  @override
  String get aiSafetyEmergency =>
      'Esto podría ser una emergencia. Llama ahora al número de emergencias de tu zona o pide ayuda a alguien cercano. No puedo ayudar en emergencias.';

  @override
  String get aiSafetyDoseChange =>
      'No puedo aconsejar sobre cambiar, saltar, dejar o tomar de más ningún medicamento. Tu médico o farmacéutico es quien debe decidirlo. Consúltalo primero.';

  @override
  String get aiSafetyDiagnosis =>
      'No puedo diagnosticar síntomas ni explicar qué significa una erupción, un dolor o un resultado. Consulta a un médico que pueda examinarte.';

  @override
  String get aiReplyBlocked =>
      'No puedo responder eso de forma segura. Pregunta a tu médico o farmacéutico.';

  @override
  String get aiDisclaimer => 'Solo información general, no es consejo médico.';

  @override
  String get aiChatTitle => 'Asistente de IA';

  @override
  String get aiChatStatus =>
      'Datos oficiales de etiquetas y orientación segura';

  @override
  String get aiChatInputHint => 'Pregunta sobre tu medicamento...';

  @override
  String get aiChatFooter =>
      'No es consejo médico. Consulta siempre a tu médico o farmacéutico.';

  @override
  String get aiChatCaution =>
      'Las respuestas usan tu lista de medicamentos y las etiquetas oficiales de la FDA.';

  @override
  String get aiChatUnavailable =>
      'Las respuestas escritas por IA aún no están disponibles. Aun así puedes preguntar para qué sirve uno de tus medicamentos, o sobre sus efectos secundarios, advertencias o interacciones, y te mostraré la etiqueta oficial de la FDA.';

  @override
  String aiChatLabelNotFound(String name) {
    return 'No encontré una etiqueta oficial de la FDA para $name. Pregunta a tu farmacéutico.';
  }

  @override
  String get aiChatLabelUnavailable =>
      'No pude cargar la etiqueta de la FDA ahora. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get aiChatSaveFailed =>
      'No se pudo guardar este mensaje en tu historial.';

  @override
  String get aiChatFull => 'Este chat está lleno. Empieza un chat nuevo.';

  @override
  String get aiChatNewChat => 'Chat nuevo';

  @override
  String get aiChatLoadFailed => 'No se pudo abrir este chat.';

  @override
  String aiChatAskSideEffects(String name) {
    return '¿Cuáles son los efectos secundarios de $name?';
  }

  @override
  String aiChatAskUsedFor(String name) {
    return '¿Para qué sirve $name?';
  }

  @override
  String aiChatAskWarnings(String name) {
    return '¿Cuáles son las advertencias de $name?';
  }

  @override
  String get aiChatSuggested => 'Preguntas sugeridas';

  @override
  String get aiChatEmptyHint =>
      'Pregunta sobre uno de tus medicamentos. Puedo mostrarte su etiqueta oficial de la FDA.';

  @override
  String get aiHistoryTitle => 'Historial de chats';

  @override
  String get aiHistoryNew => 'Empezar un chat nuevo';

  @override
  String get aiHistoryPast => 'Conversaciones anteriores';

  @override
  String get aiHistoryHint => 'Toca una conversación para continuarla';

  @override
  String get aiHistorySaved =>
      'Los chats se guardan en tu cuenta. Puedes eliminarlos en cualquier momento.';

  @override
  String get aiHistoryEmpty => 'Aún no hay conversaciones';

  @override
  String get aiHistoryEmptyBody =>
      'Tus chats con el asistente aparecerán aquí.';

  @override
  String get aiHistoryError => 'No se pudieron cargar tus chats.';

  @override
  String get aiHistoryDeleteTitle => '¿Eliminar este chat?';

  @override
  String get aiHistoryDeleteBody =>
      'Se eliminarán la conversación y todos sus mensajes. No se puede deshacer.';

  @override
  String get aiHistoryDelete => 'Eliminar';

  @override
  String get aiHistoryDeleted => 'Chat eliminado';

  @override
  String get aiHistoryDeleteFailed => 'No se pudo eliminar el chat.';

  @override
  String get aiHistoryToday => 'Hoy';

  @override
  String get aiHistoryYesterday => 'Ayer';

  @override
  String get communityTitle => 'Comunidad';

  @override
  String get communityCreateTitle => 'Crea tu perfil de comunidad';

  @override
  String get communityEditTitle => 'Editar perfil';

  @override
  String get communityPrivacyNote =>
      'Este nombre es público. No uses tu nombre real, correo ni teléfono. Aquí nadie puede ver tus medicamentos ni tus datos de salud.';

  @override
  String get communityPseudonymLabel => 'Seudónimo';

  @override
  String get communityPseudonymHint => 'p. ej. calm_river';

  @override
  String get communitySuggest => 'Sugerir un nombre';

  @override
  String get communityAvatarLabel => 'Elige un avatar';

  @override
  String get communityBioLabel => 'Sobre ti (opcional)';

  @override
  String get communityJoin => 'Unirme a la comunidad';

  @override
  String get communitySave => 'Guardar';

  @override
  String get communitySaveFailed =>
      'No se pudo guardar. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get communityLoadFailed =>
      'No se pudo abrir la comunidad. Revisa tu conexión.';

  @override
  String get communityRetry => 'Reintentar';

  @override
  String get communityYourProfile => 'Tu perfil de comunidad';

  @override
  String get communityEditAction => 'Editar perfil';

  @override
  String get communityProfileSaved => 'Perfil guardado';

  @override
  String get communityErrEmpty => 'Escribe un nombre.';

  @override
  String get communityErrTooShort => 'Usa al menos 3 caracteres.';

  @override
  String get communityErrTooLong => 'Es demasiado largo.';

  @override
  String get communityErrChars =>
      'Usa solo letras, números, punto, guion y guion bajo.';

  @override
  String get communityErrContact =>
      'No incluyas un correo, un teléfono ni un enlace web.';

  @override
  String get communityGroupsTitle => 'Grupos';

  @override
  String get communityGroupsEmpty => 'Aún no hay grupos.';

  @override
  String get communityFeedEmpty => 'Aún no hay publicaciones en este grupo.';

  @override
  String get communityDeletedAuthor => '[eliminado]';

  @override
  String get communityEdited => 'editado';

  @override
  String get communityAgoNow => 'ahora mismo';

  @override
  String communityAgoMinutes(int n) {
    return 'hace $n min';
  }

  @override
  String communityAgoHours(int n) {
    return 'hace $n h';
  }

  @override
  String communityAgoDays(int n) {
    return 'hace $n d';
  }

  @override
  String get communityLoadMoreFailed =>
      'No se pudo cargar más. Toca para reintentar.';

  @override
  String communityVotesLabel(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n votos',
      one: '1 voto',
    );
    return '$_temp0';
  }

  @override
  String get communityNewPost => 'Nueva publicación';

  @override
  String get communityEditPost => 'Editar publicación';

  @override
  String get communityPostHint => 'Comparte algo con el grupo…';

  @override
  String get communityPostButton => 'Publicar';

  @override
  String get communityPostSafety =>
      'No pidas ni des consejos médicos aquí. Habla con tu médico o farmacéutico.';

  @override
  String get communityDenied =>
      'No se pudo guardar. Puede que la publicación ya no esté disponible.';

  @override
  String get communityNoProfile => 'Primero crea tu perfil de comunidad.';

  @override
  String get communityDeletePostTitle => '¿Eliminar esta publicación?';

  @override
  String get communityDeleteCommentTitle => '¿Eliminar este comentario?';

  @override
  String get communityDeleteBody => 'Esto no se puede deshacer.';

  @override
  String get communityDelete => 'Eliminar';

  @override
  String get communityEdit => 'Editar';

  @override
  String get communityCommentsTitle => 'Comentarios';

  @override
  String communityCommentsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n comentarios',
      one: '1 comentario',
    );
    return '$_temp0';
  }

  @override
  String get communityNoComments => 'Aún no hay comentarios. Sé el primero.';

  @override
  String get communityCommentHint => 'Escribe un comentario…';

  @override
  String get communitySend => 'Enviar';

  @override
  String get communityEditComment => 'Editar comentario';

  @override
  String get communityPostGone => 'Esta publicación ya no está disponible.';

  @override
  String get communityErrBodyEmpty => 'Escribe algo.';

  @override
  String communityErrBodyTooLong(int max) {
    return 'Es demasiado largo (máximo $max caracteres).';
  }

  @override
  String get communitySavedTitle => 'Publicaciones guardadas';

  @override
  String get communitySavedEmpty => 'Aún no has guardado ninguna publicación.';

  @override
  String get communitySavePost => 'Guardar publicación';

  @override
  String get communityUnsavePost => 'Quitar de guardados';

  @override
  String get communityUpvote => 'Votar a favor';

  @override
  String get communityRemoveUpvote => 'Quitar voto';

  @override
  String get communityVoteFailed =>
      'No se pudo actualizar tu voto. Inténtalo de nuevo.';

  @override
  String get communityRemoveFromSaved => 'Quitar de la lista';

  @override
  String get communitySavedButton => 'Guardados';

  @override
  String get communityErrInappropriate =>
      'Por favor, sé amable. Esta redacción no está permitida.';

  @override
  String get communityErrContactPost =>
      'No compartas correos electrónicos ni enlaces.';

  @override
  String get communityReport => 'Denunciar';

  @override
  String get communityBlock => 'Bloquear';

  @override
  String get communityReportTitle => 'Denunciar esto';

  @override
  String get communityReasonSpam => 'Spam';

  @override
  String get communityReasonAbuse => 'Abuso o acoso';

  @override
  String get communityReasonMedical => 'Consejo médico incorrecto';

  @override
  String get communityReasonOther => 'Otro motivo';

  @override
  String get communityReportSend => 'Enviar denuncia';

  @override
  String get communityReportThanks => 'Gracias. Lo revisaremos.';

  @override
  String get communityReportDenied =>
      'No se pudo enviar. Quizá ya lo denunciaste.';

  @override
  String communityBlockTitle(String name) {
    return '¿Bloquear a $name?';
  }

  @override
  String get communityBlockBody =>
      'Ya no verás sus publicaciones ni comentarios. Puedes desbloquearlo en Personas bloqueadas.';

  @override
  String get communityBlockedDone => 'Bloqueado.';

  @override
  String get communityBlockFailed => 'No se pudo bloquear. Inténtalo de nuevo.';

  @override
  String get communityBlockedTitle => 'Personas bloqueadas';

  @override
  String get communityBlockedEmpty => 'No has bloqueado a nadie.';

  @override
  String get communityUnblock => 'Desbloquear';

  @override
  String get communityBlockedButton => 'Bloqueados';

  @override
  String get communityWarnSelfHarmTitle => 'No estás solo';

  @override
  String get communityWarnSelfHarmBody =>
      'Si estás pensando en hacerte daño, habla con alguien de confianza o llama ahora a una línea de ayuda local o a emergencias. Aun así puedes publicarlo si quieres.';

  @override
  String get communityWarnMedicalTitle => 'Consulta a tu médico';

  @override
  String get communityWarnMedicalBody =>
      'Dejar o cambiar medicamentos por consejo de alguien puede ser peligroso. Sugiere hablar con un médico o farmacéutico. ¿Publicar de todos modos?';

  @override
  String get communityPostAnyway => 'Publicar de todos modos';

  @override
  String get communityGoBack => 'Volver';

  @override
  String get communityModerationButton => 'Moderación';

  @override
  String get communityModerationTitle => 'Denuncias';

  @override
  String get communityModerationEmpty => 'Sin denuncias. Todo en orden.';

  @override
  String communityReportsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n denuncias',
      one: '1 denuncia',
    );
    return '$_temp0';
  }

  @override
  String get communityHidePost => 'Ocultar publicación';

  @override
  String get communityUnhidePost => 'Mostrar de nuevo';

  @override
  String get communityDismissReports => 'Descartar denuncias';

  @override
  String get communityHiddenChip => 'Oculta';

  @override
  String get communityAlreadyRemoved => 'Ya eliminado.';

  @override
  String get communityModerationFailed =>
      'No se pudo hacer. Inténtalo de nuevo.';

  @override
  String get communityReportedPost => 'Publicación denunciada';

  @override
  String get communityReportedComment => 'Comentario denunciado';

  @override
  String get appErrorNetwork =>
      'Sin conexión a internet. Revísala e inténtalo de nuevo.';

  @override
  String get appErrorPermission =>
      'No tienes acceso a esto. Si algo cambió, vuelve atrás e inicia sesión de nuevo.';

  @override
  String get appErrorNotFound =>
      'No pudimos encontrarlo. Puede que se haya eliminado.';

  @override
  String get appErrorValidation =>
      'Algo no está bien. Revísalo e inténtalo de nuevo.';

  @override
  String get appErrorServer =>
      'Algo salió mal de nuestro lado. Inténtalo de nuevo en un momento.';

  @override
  String get appErrorUnknown => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get appErrorSessionExpired =>
      'Tu sesión ha caducado. Inicia sesión de nuevo.';

  @override
  String get appErrorRetry => 'Reintentar';

  @override
  String get offlineBannerText =>
      'Sin conexión: los cambios se sincronizarán cuando vuelvas a estar en línea.';

  @override
  String get offlineBackOnline => 'De nuevo en línea';

  @override
  String get savedQueuedNotice =>
      'Guardado en este teléfono. Se sincronizará cuando vuelvas a tener conexión.';

  @override
  String get appErrorSignInAgain => 'Iniciar sesión de nuevo';

  @override
  String get queuedWriteRejected =>
      'Un cambio que hiciste sin conexión no se pudo guardar.';

  @override
  String get accessLostNotice =>
      'Ya no tienes acceso a ese perfil. Se muestra tu propio perfil.';

  @override
  String get alarmScreenTitle => 'Es hora de su medicamento';

  @override
  String alarmHiddenItem(int number) {
    return 'Medicamento $number';
  }

  @override
  String get alarmActionFailed => 'No se pudo guardar. Inténtelo de nuevo.';

  @override
  String get alarmOpenApp => 'Abrir la aplicación';

  @override
  String get alarmStyleSection => 'Cómo suenan los recordatorios';

  @override
  String get alarmStyleAlarm => 'Alarma';

  @override
  String get alarmStyleAlarmDesc =>
      'Suena como una alarma hasta 2 minutos y puede abrirse sobre la pantalla de bloqueo.';

  @override
  String get alarmStyleNotify => 'Solo notificación';

  @override
  String get alarmStyleNotifyDesc =>
      'Un sonido y una notificación, como en otras aplicaciones.';

  @override
  String get alarmStylePhoneOnly =>
      'Esta opción se aplica a este teléfono y se guarda al momento.';

  @override
  String get alarmTestButton => 'Enviar una prueba';

  @override
  String get alarmTestSent =>
      'La prueba llega en 10 segundos. Bloquee el teléfono para verla así.';

  @override
  String get alarmTestNotAllowed =>
      'Las notificaciones están desactivadas, así que nada puede sonar. Actívelas en los ajustes del teléfono.';

  @override
  String get alarmTestFailed =>
      'No se pudo preparar la prueba. Inténtelo de nuevo.';

  @override
  String get alarmTestName => 'Recordatorio de prueba';

  @override
  String get notifChannelDosePlain => 'Notificaciones de dosis';

  @override
  String get sharedAlarmsTitle => 'Recordatorios de las personas que cuida';

  @override
  String get sharedAlarmsBody =>
      'Sus perfiles siempre le avisan. Active un perfil compartido para recibir también sus recordatorios en este teléfono.';

  @override
  String get reminderGenericTitle => 'Recordatorio de medicación';

  @override
  String get reminderGenericBody => 'Es hora de tomar tu medicación';

  @override
  String get apptNotifBodyHidden => 'Tienes una cita próxima';

  @override
  String get notifPrivacyTitle => 'Ocultar detalles en la pantalla de bloqueo';

  @override
  String get notifPrivacyBody =>
      'Los recordatorios muestran «Recordatorio de medicación» en lugar del nombre del medicamento o del médico.';

  @override
  String get dailyLimitReached =>
      'Has alcanzado el límite de hoy para esto. Inténtalo de nuevo mañana.';

  @override
  String get streaksTitle => 'Rachas y estadísticas';

  @override
  String get streaksShareTooltip => 'Compartir';

  @override
  String streaksBannerKeepUp(String name) {
    return '🔥 ¡Sigue así, $name!';
  }

  @override
  String get streaksBannerKeepUpNoName => '🔥 ¡Sigue así!';

  @override
  String get streaksBannerKeepUpBody =>
      'Estás creando una buena rutina con tus medicamentos.';

  @override
  String streaksBannerStart(String name) {
    return 'Cada dosis cuenta, $name';
  }

  @override
  String get streaksBannerStartNoName => 'Cada dosis cuenta';

  @override
  String get streaksBannerStartBody =>
      'Toma tu próxima dosis a tiempo para empezar una nueva racha.';

  @override
  String get streaksCurrent => 'Racha actual';

  @override
  String streaksDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '$count día',
    );
    return '$_temp0';
  }

  @override
  String streaksGoal(int days) {
    return 'Meta: $days días';
  }

  @override
  String streaksMoreToGoal(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '¡$days días más para llegar a tu meta! 🎉',
      one: '¡Solo 1 día más para llegar a tu meta! 🎉',
    );
    return '$_temp0';
  }

  @override
  String get streaksGoalReached => '¡Meta alcanzada! Mantén la racha. 🎉';

  @override
  String get streaksBest => 'Mejor racha';

  @override
  String get streaksBestFooter => 'Tu mejor marca 🏆';

  @override
  String get streaksNoStreakYet => 'Aún sin racha';

  @override
  String get streaksThisMonth => 'Este mes';

  @override
  String get streaksAdherenceRate => 'Tasa de cumplimiento';

  @override
  String get streaksTrendTitle => 'Tendencia de cumplimiento';

  @override
  String get streaksRange30 => '30 d';

  @override
  String get streaksRange90 => '90 d';

  @override
  String get streaksTrendNoData => 'Sin datos de tendencia';

  @override
  String streaksTarget(int percent) {
    return 'Meta $percent%';
  }

  @override
  String streaksTrendSemantics(int percent) {
    return 'Gráfico de tendencia de cumplimiento, último valor $percent%';
  }

  @override
  String get streaksAchievements => 'Logros';

  @override
  String get streaksAchievementsEmpty =>
      'Sigue adelante para desbloquear logros';

  @override
  String streaksAchStreakTitle(int days) {
    return 'Racha de $days días';
  }

  @override
  String get streaksAchStreak3Sub => 'Cogiendo impulso: ¡sigue así!';

  @override
  String get streaksAchStreak7Sub =>
      '¡Una semana completa tomando tus medicamentos a tiempo!';

  @override
  String get streaksAchStreak14Sub => 'Dos semanas seguidas: ¡sigue así!';

  @override
  String get streaksAchStreak30Sub =>
      '¡Un mes entero de constancia: excelente! 🔥';

  @override
  String get streaksAchPerfectWeekTitle => 'Semana perfecta';

  @override
  String get streaksAchPerfectWeekSub => '7 días sin dosis omitidas 🌟';

  @override
  String get streaksAchConsistencyTitle => 'Campeón de la constancia';

  @override
  String get streaksAchConsistencySub =>
      '30 dosis tomadas: ¡estás creando un hábito!';

  @override
  String get streaksAchFirstStepsTitle => 'Primeros pasos';

  @override
  String get streaksAchFirstStepsSub =>
      'Has empezado tu camino con los medicamentos 💊';

  @override
  String get streaksNoProfile => 'No hay ningún perfil seleccionado.';

  @override
  String streaksShareText(String current, String best, int percent) {
    return '🔥 Mi racha en MedRemind: $current seguidos. Mejor: $best. Este mes: $percent % de dosis tomadas.';
  }

  @override
  String get streaksShareFailed =>
      'No se pudo abrir el menú de compartir. Inténtalo de nuevo.';

  @override
  String get vitalsChartTitleBp => 'Tendencia de la presión arterial';

  @override
  String get vitalsChartTitleGlucose => 'Tendencia de la glucosa en sangre';

  @override
  String get vitalsChartTitleWeight => 'Tendencia del peso';

  @override
  String get vitalsChartTitleHr => 'Tendencia de la frecuencia cardíaca';

  @override
  String get vitalsChartSeriesBp => 'Sistólica / Diastólica';

  @override
  String get vitalsChartSeriesGlucose => 'Glucosa en sangre';

  @override
  String get vitalsChartSeriesWeight => 'Peso';

  @override
  String get vitalsChartSeriesHr => 'Frecuencia cardíaca';

  @override
  String get vitalsChartSystolic => 'Sistólica';

  @override
  String get vitalsChartDiastolic => 'Diastólica';

  @override
  String get vitalsChartRefBp => 'Objetivo <120/80';

  @override
  String get vitalsChartRefGlucose => 'Referencia 70–140';

  @override
  String get vitalsChartRefHr => 'En reposo 60–100';

  @override
  String vitalsChartRange(int days) {
    return '$days d';
  }

  @override
  String vitalsChartAvg(String value) {
    return 'PROM. $value';
  }

  @override
  String get vitalsChartNoReadings => 'No hay lecturas en este período.';

  @override
  String get vitalsChartTapHint => 'Toca un punto para ver cada lectura';

  @override
  String get vitalsChartLatest => 'Última lectura';

  @override
  String get vitalsChartNoLatest => 'No hay ninguna lectura reciente.';

  @override
  String vitalsChartPulse(String value) {
    return 'Pulso $value lpm';
  }

  @override
  String vitalsChartToday(String time) {
    return 'Hoy, $time';
  }

  @override
  String get vitalsChartStatusNormal => 'Normal';

  @override
  String get vitalsChartStatusElevated => 'Elevada';

  @override
  String get vitalsChartStatusReview => 'Revisar';

  @override
  String get vitalsChartStatusRecorded => 'Registrado';

  @override
  String get vitalsChartTrendNotEnough =>
      'Añade más lecturas para ver una tendencia.';

  @override
  String get vitalsChartTrendNotEnoughDetail =>
      'Sigue registrando lecturas para ver cómo cambian.';

  @override
  String vitalsChartTrendStable(int days) {
    return 'Estable en los últimos $days días';
  }

  @override
  String vitalsChartTrendUp(String metric, int days) {
    return '$metric ha subido en los últimos $days días';
  }

  @override
  String vitalsChartTrendDown(String metric, int days) {
    return '$metric ha bajado en los últimos $days días';
  }

  @override
  String get vitalsChartMetricBp => 'La presión arterial';

  @override
  String get vitalsChartMetricGlucose => 'La glucosa en sangre';

  @override
  String get vitalsChartMetricWeight => 'El peso';

  @override
  String get vitalsChartMetricHr => 'La frecuencia cardíaca';

  @override
  String get vitalsChartDetailInRange =>
      'Tu última lectura está dentro del rango de referencia del gráfico.';

  @override
  String get vitalsChartDetailOutRange =>
      'Tu última lectura está fuera del rango de referencia del gráfico. Si te preocupa, habla con tu médico.';

  @override
  String get vitalsChartDetailNoRange =>
      'Sigue registrando con regularidad para ver los cambios a largo plazo.';

  @override
  String get vitalsChartLogNew => 'Registrar nueva lectura';

  @override
  String get vitalsChartBack => 'Volver a signos vitales';

  @override
  String get vitalsChartSaved => 'Lectura guardada ✓';

  @override
  String vitalsChartSemantics(String title, String value, String unit) {
    return '$title, última $value $unit';
  }

  @override
  String get vitalsListTitle => 'Lista de signos vitales';

  @override
  String get vitalsListProfile => 'Perfil';

  @override
  String vitalsListTracked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mediciones registradas',
      one: '1 medición registrada',
    );
    return '$_temp0';
  }

  @override
  String get vitalsListNoneLogged => 'Aún no hay signos vitales registrados';

  @override
  String vitalsListLastUpdated(String when) {
    return 'Última actualización: $when';
  }

  @override
  String vitalsWhenToday(String time) {
    return 'hoy, $time';
  }

  @override
  String vitalsWhenYesterday(String time) {
    return 'ayer, $time';
  }

  @override
  String vitalsCardYesterday(String time) {
    return 'Ayer, $time';
  }

  @override
  String get vitalsListHint => 'Toca una tarjeta para ver el historial';

  @override
  String get vitalsDetailBp => 'Objetivo: <120/80';

  @override
  String get vitalsDetailGlucose => 'Referencia: 70–140 mg/dL';

  @override
  String get vitalsDetailHr => 'En reposo: 60–100 lpm';

  @override
  String get vitalsDetailFirst => 'Primera lectura';

  @override
  String get vitalsDetailNoChange => 'Sin cambios desde la última lectura';

  @override
  String vitalsDetailChange(String change) {
    return '$change kg desde la última lectura';
  }

  @override
  String get vitalsNameBp => 'Presión arterial';

  @override
  String get vitalsNameGlucose => 'Glucosa en sangre';

  @override
  String get vitalsNameWeight => 'Peso';

  @override
  String get vitalsNameHr => 'Frecuencia cardíaca';

  @override
  String get vitalsAddTitle => 'Registrar signos vitales';

  @override
  String get vitalsAddType => 'Tipo de signo vital';

  @override
  String get vitalsAddValuesBp => 'Valores de presión arterial';

  @override
  String vitalsAddValue(String name) {
    return 'Valor de $name';
  }

  @override
  String vitalsAddTarget(String target) {
    return 'Objetivo: $target';
  }

  @override
  String get vitalsAddSystolic => 'Sistólica (superior)';

  @override
  String get vitalsAddDiastolic => 'Diastólica (inferior)';

  @override
  String get vitalsAddPulse => 'Pulso en ese momento';

  @override
  String get vitalsAddWhen => 'Cuándo';

  @override
  String get vitalsAddTime => 'Hora de la medición';

  @override
  String get vitalsAddChange => 'Cambiar';

  @override
  String get vitalsAddTimeNote => 'Empieza con la hora actual de tu teléfono';

  @override
  String get vitalsAddTip =>
      'Mide a la misma hora cada día para poder comparar tus lecturas.';

  @override
  String get vitalsAddTipBp =>
      'Para la presión arterial, siéntate y descansa unos 5 minutos antes de medir.';

  @override
  String get vitalsAddSave => 'Guardar registro';

  @override
  String get schedTitle => 'Horario';

  @override
  String get schedSave => 'Guardar';

  @override
  String get schedTypeTitle => 'Tipo de horario';

  @override
  String get schedTypeDaily => 'Diario';

  @override
  String get schedTypeWeekdays => 'Días concretos';

  @override
  String get schedTypeCyclical => 'Cíclico (días con y sin toma)';

  @override
  String get schedTypePrn => 'Según necesidad (PRN)';

  @override
  String get schedTypeTaper => 'Reducción gradual';

  @override
  String get schedDescDaily => 'Todos los días a horas fijas';

  @override
  String get schedDescWeekdays => 'Días concretos de la semana';

  @override
  String get schedDescCyclical => 'Unos días sí y otros no';

  @override
  String get schedDescPrn => 'Tomar solo cuando haga falta';

  @override
  String get schedDescTaper => 'Reducir la dosis poco a poco';

  @override
  String get schedTimes => 'Horas';

  @override
  String get schedAddTime => 'Añadir hora';

  @override
  String get schedNoTimes =>
      'Aún no hay horas. Toca «Añadir hora» para agregar una.';

  @override
  String get schedPickTimeHelp => 'Elige la hora de la dosis';

  @override
  String get schedDaysOfWeek => 'Días de la semana';

  @override
  String get schedCycleTitle => 'Ajustes del ciclo';

  @override
  String get schedDaysOn => 'Días con toma';

  @override
  String get schedDaysOff => 'Días sin toma';

  @override
  String get schedCycleStart => 'Inicio del ciclo';

  @override
  String schedExample(String value) {
    return 'p. ej., $value';
  }

  @override
  String get schedPrnBody =>
      'Este medicamento se toma solo cuando hace falta, así que no necesita horas. Añade las indicaciones en los detalles del medicamento.';

  @override
  String get schedTaperTitle => 'Pasos de la reducción';

  @override
  String get schedAddStep => 'Añadir paso';

  @override
  String get schedNoSteps =>
      'Sin pasos. Añade pasos para reducir la dosis poco a poco.';

  @override
  String schedStepN(int n) {
    return 'Paso $n';
  }

  @override
  String get schedStepDays => 'Días';

  @override
  String get schedStepDose => 'Cantidad por dosis';

  @override
  String get schedAddStepTime => '+ Hora';

  @override
  String schedDeleteStep(int n) {
    return 'Eliminar el paso $n';
  }

  @override
  String get schedMealTitle => 'Relación con las comidas';

  @override
  String get schedMealBefore => 'Antes de comer';

  @override
  String get schedMealAfter => 'Después de comer';

  @override
  String get schedMealWith => 'Con la comida';

  @override
  String get schedMealNone => 'Sin relación concreta';

  @override
  String get schedDuration => 'Duración';

  @override
  String get schedStartDate => 'Fecha de inicio';

  @override
  String get schedEndDate => 'Fecha de fin (opcional)';

  @override
  String get schedSelectDate => 'Elige una fecha';

  @override
  String get schedClearDate => 'Borrar la fecha';

  @override
  String get schedErrNeedTime => 'Añade al menos una hora de dosis.';

  @override
  String get schedErrNeedDay => 'Elige al menos un día de la semana.';

  @override
  String get schedErrNeedCycle =>
      'Indica los días con toma, los días sin toma y el inicio del ciclo.';

  @override
  String get schedErrCycleNotPositive =>
      'Los días con y sin toma deben ser más de cero.';

  @override
  String get schedErrNeedStep => 'Añade al menos un paso.';

  @override
  String get schedErrStepDays => 'Cada paso necesita más de cero días.';

  @override
  String get schedErrStepDose => 'Cada paso necesita una dosis mayor que cero.';

  @override
  String get schedErrStepTime => 'Cada paso necesita al menos una hora.';

  @override
  String get schedErrEndBeforeStart =>
      'La fecha de fin no puede ser anterior a la de inicio.';

  @override
  String get schedErrInvalid => 'Este horario no es válido.';

  @override
  String get medFormEditTitle => 'Editar medicamento';

  @override
  String get medFormSave => 'Guardar';

  @override
  String get medFormDrug => 'Medicamento';

  @override
  String get medFormDrugName => 'Nombre del medicamento *';

  @override
  String get medFormStrength => 'Concentración';

  @override
  String get medFormForm => 'Forma';

  @override
  String get medFormDose => 'Dosis';

  @override
  String get medFormAmount => 'Cantidad';

  @override
  String get medFormUnit => 'Unidad';

  @override
  String get medFormInstructions => 'Indicaciones';

  @override
  String get medFormDirections => 'Cómo tomarlo';

  @override
  String get medFormDirectionsHint =>
      'p. ej., Tomar con comida, dos veces al día';

  @override
  String get medFormExampleForm => 'Comprimido';

  @override
  String get medFormExampleUnit => 'comprimido';

  @override
  String get medFormSetSchedule => 'Toca para definir el horario';

  @override
  String get medFormSearchTooltip => 'Buscar en el catálogo de medicamentos';

  @override
  String get medFormSourceSearch => 'Del catálogo de medicamentos';

  @override
  String get medFormSourceScan => 'De un escaneo de etiqueta';

  @override
  String get medFormNameRequired => 'Escribe el nombre del medicamento.';

  @override
  String get medFormScheduleRequired => 'Define un horario antes de guardar.';

  @override
  String get medFormAmountInvalid =>
      'Escribe la cantidad como número, por ejemplo 1 o 0,5.';

  @override
  String get medFormSaved => 'Medicamento guardado.';

  @override
  String get medFormUpdated => 'Medicamento actualizado.';

  @override
  String get medFormNotFound => 'No se encontró este medicamento.';

  @override
  String get medFormEditNote =>
      'Para cambiar de medicamento, suspéndelo y añade uno nuevo.';

  @override
  String schedSumCycle(int on, int off) {
    return '$on días con toma, $off sin toma';
  }

  @override
  String schedSumTaper(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pasos',
      one: '1 paso',
    );
    return '$_temp0';
  }

  @override
  String get medSearchTitle => 'Buscar medicamento';

  @override
  String get medSearchStart => 'Empieza a escribir el nombre de un medicamento';

  @override
  String get medSearchTryOther => 'Prueba con otro nombre u otra ortografía';

  @override
  String get warnTitleInteraction => 'Aviso de interacción';

  @override
  String get warnTitleDuplicate => 'Ya añadido';

  @override
  String get warnCardInteraction => 'Posible interacción entre medicamentos';

  @override
  String get warnCardDuplicate => 'Este medicamento ya está en tu lista';

  @override
  String get warnSeverityModerate => 'Interacción moderada';

  @override
  String get warnSeveritySevere => 'Interacción grave';

  @override
  String warnExplainInteraction(String drug, String others) {
    return '$drug puede interactuar con $others. Tomarlos juntos podría causar efectos secundarios inesperados.';
  }

  @override
  String warnExplainDuplicate(String drug) {
    return '$drug ya está en este perfil. Añadirlo de nuevo podría llevar a tomarlo dos veces.';
  }

  @override
  String get warnDisclaimer =>
      'Esto no es un consejo médico, y esta comprobación solo cubre algunas interacciones conocidas: que no haya aviso no significa que no haya riesgo. Consulta a tu médico o farmacéutico antes de cambiar cómo tomas tus medicamentos.';

  @override
  String get warnProceed => 'Lo entiendo, continuar de todos modos';

  @override
  String get warnProceedDuplicate => 'Añadir de todos modos';

  @override
  String get warnGoBack => 'Volver';

  @override
  String get medDetActive => 'Activo';

  @override
  String get medDetArchived => 'Archivado';

  @override
  String get medDetEdit => 'Editar';

  @override
  String get medDetSecMedicine => 'Medicamento';

  @override
  String get medDetSecSchedule => 'Horario';

  @override
  String get medDetSecSafety => 'Seguridad';

  @override
  String get medDetName => 'Nombre';

  @override
  String get medDetStrength => 'Concentración';

  @override
  String get medDetForm => 'Forma';

  @override
  String get medDetDose => 'Dosis';

  @override
  String get medDetInstructions => 'Instrucciones';

  @override
  String get medDetSource => 'Añadido por';

  @override
  String get medDetType => 'Tipo';

  @override
  String get medDetSummary => 'Resumen';

  @override
  String get medDetMeal => 'Comidas';

  @override
  String get medDetStarts => 'Comienza';

  @override
  String get medDetEnds => 'Termina';

  @override
  String get medDetNextDose => 'Próxima dosis';

  @override
  String medDetNextToday(String time) {
    return 'Hoy $time';
  }

  @override
  String get medDetNextPrn => 'Se toma solo cuando hace falta';

  @override
  String get medDetNextNone => 'Ninguna dosis en las próximas 5 semanas';

  @override
  String get medDetSafetyAllergyTitle => 'Alergia registrada';

  @override
  String medDetSafetyAllergyBody(String name, String allergens) {
    return '$name coincide con una alergia registrada: $allergens.';
  }

  @override
  String get medDetSafetyInteractionTitle => 'Posible interacción';

  @override
  String medDetSafetyInteractionBody(String name, String others) {
    return '$name puede interactuar con: $others.';
  }

  @override
  String get medDetSafetyLowTitle => 'Existencias bajas';

  @override
  String get medDetSafetyLowBody =>
      'La reserva se está acabando. Planifica una recarga.';

  @override
  String get medDetSafetyNone =>
      'No se encontró ninguna alergia, interacción ni existencias bajas.';

  @override
  String get medDetSafetyFailedTitle =>
      'Comprobación de seguridad no disponible';

  @override
  String get medDetSafetyFailedBody =>
      'No se pudieron leer las alergias ni los demás medicamentos. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get medDetNotFoundTitle => 'Medicamento no encontrado';

  @override
  String get medDetNotFoundBody =>
      'Es posible que este medicamento se haya eliminado o que no tengas acceso a él.';

  @override
  String get inventoryDecrease => 'Reducir cantidad';

  @override
  String get inventoryIncrease => 'Aumentar cantidad';

  @override
  String get inventoryCountField => 'Cantidad disponible';

  @override
  String get inventoryReasonLabel => '¿Por qué la cambias?';

  @override
  String get inventoryReasonRefill => 'Reabastecido';

  @override
  String get inventoryReasonCorrection => 'Corregí la cantidad';

  @override
  String get inventoryReasonLost => 'Perdido o dañado';

  @override
  String inventoryEnoughFor(String days) {
    return 'Suficiente para $days';
  }

  @override
  String get inventoryNoEstimate =>
      'No se pueden calcular los días restantes: no se conoce el uso diario.';

  @override
  String get refillTitle => 'Detalle del aviso de recarga';

  @override
  String refillUnitsRemaining(String unit) {
    return '$unit restantes';
  }

  @override
  String get refillRunsOut => 'Se estima que se acabará el';

  @override
  String get refillRunOutUnknown =>
      'No se puede calcular: no se conoce el uso diario';

  @override
  String get refillStatusLow => 'La reserva se está acabando';

  @override
  String get refillStatusOk => 'Hay reserva disponible';

  @override
  String get refillYourPharmacy => 'Tu farmacia';

  @override
  String get refillMarkRefilled => 'Marcar como recargado';

  @override
  String get refillCallPharmacy => 'Llamar a la farmacia';

  @override
  String get pharmacyTitle => 'Detalles de la farmacia';

  @override
  String get pharmacyOpenNowBadge => 'ABIERTA';

  @override
  String get pharmacyClosedBadge => 'CERRADA';

  @override
  String pharmacyOpenUntil(String time) {
    return 'Abierta hasta las $time';
  }

  @override
  String get pharmacyOpenNowText => 'Abierta ahora';

  @override
  String get pharmacyClosedText => 'Cerrada';

  @override
  String get pharmacyContact => 'Contacto';

  @override
  String get pharmacyPrimary => 'Farmacia principal';

  @override
  String get pharmacyCall => 'Llamar';

  @override
  String get pharmacyDirections => 'Cómo llegar';

  @override
  String get pharmacyLinkedTitle => 'Medicamentos vinculados';

  @override
  String pharmacyLinkedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count medicamentos',
      one: '1 medicamento',
    );
    return '$_temp0';
  }

  @override
  String get pharmacyNoneLinked => 'Ningún medicamento vinculado';

  @override
  String pharmacyLowIn(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '1 día',
    );
    return '$name necesita una recarga en $_temp0.';
  }

  @override
  String pharmacyLowNow(String name) {
    return '$name se está acabando.';
  }

  @override
  String get pharmacyHoursTitle => 'Horario';

  @override
  String get pharmacyEditDetails => 'Editar datos de la farmacia';

  @override
  String get pharmacyAddAnother => 'Añadir otra farmacia';

  @override
  String get pharmacyFormEditTitle => 'Editar farmacia';

  @override
  String get pharmacyFormSectionDetails => 'Datos de la farmacia';

  @override
  String get pharmacyFormName => 'Nombre de la farmacia';

  @override
  String get pharmacyFormNameHint => 'p. ej. Farmacia Central';

  @override
  String get pharmacyFormPhone => 'Número de teléfono';

  @override
  String get pharmacyFormPhoneHint => 'p. ej. +34 600 123 456';

  @override
  String get pharmacyFormAddress => 'Dirección (opcional)';

  @override
  String get pharmacyFormAddressHint => 'Calle, ciudad';

  @override
  String get pharmacyFormErrNameEmpty => 'Escribe el nombre de la farmacia';

  @override
  String get pharmacyFormErrNameShort => 'El nombre es demasiado corto';

  @override
  String get pharmacyFormErrPhoneEmpty => 'Escribe un número de teléfono';

  @override
  String get pharmacyFormErrPhoneShort =>
      'Escribe un teléfono válido (al menos 7 dígitos)';

  @override
  String get pharmacyFormPrimary => 'Farmacia principal';

  @override
  String get pharmacyFormPrimaryHelp =>
      'Se muestra primero y se usa para los medicamentos que no están vinculados a otra farmacia.';

  @override
  String get pharmacyFormPrimaryLocked =>
      'Esta es la farmacia principal. Para cambiarla, marca otra farmacia como principal.';

  @override
  String get pharmacyFormLinkTitle =>
      'Medicamentos que suministra esta farmacia';

  @override
  String get pharmacyFormLinkHelp =>
      'Elige los medicamentos que obtienes en esta farmacia.';

  @override
  String pharmacyFormSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seleccionados',
      one: '1 seleccionado',
    );
    return '$_temp0';
  }

  @override
  String get pharmacyFormNoMedicines =>
      'Aún no hay medicamentos activos para vincular';

  @override
  String get pharmacyFormSharedNote =>
      'Las personas que pueden ver este perfil también ven estos datos.';

  @override
  String get pharmacyFormSave => 'Guardar farmacia';

  @override
  String get pharmacyFormSaving => 'Guardando…';

  @override
  String get warnTitleAllergy => 'Aviso de alergia';

  @override
  String get warnCardAllergy =>
      'Este medicamento coincide con una alergia registrada';

  @override
  String warnExplainAllergy(String drug, String allergens) {
    return '$drug coincide con una alergia registrada: $allergens. Tomarlo podría provocar una reacción alérgica.';
  }

  @override
  String get warnDisclaimerAllergy =>
      'Esta comprobación solo compara nombres. No conoce medicamentos relacionados, así que la ausencia de aviso no significa que no haya riesgo. Consulta a tu médico o farmacéutico.';

  @override
  String addAllergyDuplicate(String name) {
    return '$name ya está en tu lista de alergias.';
  }

  @override
  String get sideEffectsMedicineUnknown =>
      'No se encuentra el medicamento vinculado';

  @override
  String get sideEffectsDelete => 'Eliminar entrada';

  @override
  String sideEffectsDeleteTitle(String symptom) {
    return '¿Eliminar $symptom?';
  }

  @override
  String get sideEffectsDeleteBody =>
      'Se elimina de los efectos secundarios de este perfil y no aparecerá en los informes que se hagan después.';

  @override
  String get sideEffectsDeleteConfirm => 'Eliminar';

  @override
  String get sideEffectsDeleted => 'Entrada eliminada';

  @override
  String get sideEffectsEditNote => 'Editar nota';

  @override
  String get sideEffectsNoteHint => 'Añade una nota (opcional)';

  @override
  String get sideEffectsSaveNote => 'Guardar nota';

  @override
  String get sideEffectsNoteSaved => 'Nota guardada';

  @override
  String get addSymptomMedsLoadFailed =>
      'No se pudieron cargar tus medicamentos. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String doctorsCall(String name) {
    return 'Llamar a $name';
  }

  @override
  String get doctorsAppointmentsUnknown => 'Abre la lista para ver tus citas';

  @override
  String get apptRemindersOff =>
      'Cita guardada, pero las notificaciones están desactivadas en este teléfono, así que sus recordatorios no sonarán. Actívalas en los ajustes del teléfono.';

  @override
  String get apptRemindersFailed =>
      'Cita guardada, pero no se pudieron programar sus recordatorios en este teléfono.';

  @override
  String get apptRemindersPassed =>
      'Cita guardada. Las horas de recordatorio elegidas ya pasaron, así que no se programó ningún recordatorio.';

  @override
  String get notesDeleteFailed =>
      'No se pudo eliminar. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get profilesTitle => 'Perfiles';

  @override
  String profilesManagedTitle(int count) {
    return 'Perfiles gestionados ($count)';
  }

  @override
  String get profilesHint =>
      'Toca un perfil para cambiar a él y gestionar sus medicamentos.';

  @override
  String get profilesEmptyTitle => 'Aún no hay perfiles';

  @override
  String get profilesEmptyMessage => 'Tus perfiles aparecerán aquí.';

  @override
  String get profilesActive => 'Activo';

  @override
  String profilesMedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count medicamentos activos',
      one: '1 medicamento activo',
    );
    return '$_temp0';
  }

  @override
  String profilesPermissionsFor(String name) {
    return 'Permisos de $name';
  }

  @override
  String get profilesAddInvite => 'Añadir / invitar a un familiar';

  @override
  String get profilesAccessNote =>
      'Lo que cada persona puede ver o cambiar depende de los permisos que le des. Abre Permisos en un perfil para revisarlo.';

  @override
  String get relSelf => 'Yo';

  @override
  String get relMember => 'Familiar';

  @override
  String get relMother => 'Madre';

  @override
  String get relFather => 'Padre';

  @override
  String get relSon => 'Hijo';

  @override
  String get relDaughter => 'Hija';

  @override
  String get relOther => 'Otro';

  @override
  String obStepOf(int step, int total) {
    return 'Paso $step de $total';
  }

  @override
  String get obSkip => 'Omitir';

  @override
  String get hpTitle => 'Tu perfil de salud';

  @override
  String get hpSubtitle =>
      'Opcional. Las alergias que añadas aquí se comprueban al añadir un medicamento.';

  @override
  String get hpCommonConditions => 'Afecciones frecuentes';

  @override
  String get hpKnownAllergies => 'Alergias conocidas';

  @override
  String get hpAddOther => 'Añadir otra afección';

  @override
  String get hpAddConditionTitle => 'Añadir afección';

  @override
  String get hpConditionName => 'Nombre de la afección';

  @override
  String get hpConditionHint => 'p. ej., Artritis';

  @override
  String get hpConditionEmpty => 'Escribe el nombre de la afección.';

  @override
  String get hpAllergyHint => 'Escribe una alergia (p. ej., Penicilina)';

  @override
  String get hpAddAllergy => 'Añadir alergia';

  @override
  String hpRemoveAllergy(String name) {
    return 'Quitar $name';
  }

  @override
  String hpAllergyDuplicate(String name) {
    return '$name ya está en tu lista.';
  }

  @override
  String get hpAllergyEmpty => 'Escribe primero el nombre de una alergia.';

  @override
  String get hpAllergyNote =>
      'Puedes indicar el tipo, la gravedad y la reacción más tarde en la pantalla Alergias.';

  @override
  String get hpContinue => 'Continuar';

  @override
  String get hpSaving => 'Guardando...';

  @override
  String get hpRetry => 'Reintentar';

  @override
  String get hpLoadFailed =>
      'No se pudieron cargar tus datos de salud. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get hpSaveFailed =>
      'No se pudo guardar tu perfil de salud. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get hpNoProfile => 'No se encontró ningún perfil para tu cuenta.';

  @override
  String get hpCondDiabetes => 'Diabetes';

  @override
  String get hpCondHypertension => 'Hipertensión';

  @override
  String get hpCondHeartDisease => 'Enfermedad cardíaca';

  @override
  String get hpCondThyroid => 'Tiroides';

  @override
  String get hpCondAsthma => 'Asma';

  @override
  String get hpCondDepression => 'Depresión';

  @override
  String get nsTitle => 'Mantente al día';

  @override
  String get nsSubtitle =>
      'Permite las notificaciones para que MedRemind te recuerde tus dosis y citas.';

  @override
  String get nsBenefitDose => 'Recordatorios de dosis a la hora programada';

  @override
  String get nsBenefitAppointment => 'Recordatorios antes de tus citas médicas';

  @override
  String get nsBenefitRepeat => 'Recordatorios repetidos si no respondes';

  @override
  String get nsHint =>
      '¿Ahora no? Puedes permitir las notificaciones más tarde en los ajustes del teléfono.';

  @override
  String get nsAllow => 'Permitir notificaciones';

  @override
  String get nsNotNow => 'Ahora no';

  @override
  String get nsDenied =>
      'Las notificaciones están desactivadas, así que tus recordatorios no sonarán. Puedes activarlas más tarde en los ajustes del teléfono.';

  @override
  String get nsFailed =>
      'No se pudo pedir el permiso de notificaciones. Puedes permitirlas más tarde en los ajustes del teléfono.';

  @override
  String get invTitle => 'Invitar a un miembro';

  @override
  String get invTypeSection => '¿A quién añades?';

  @override
  String get invTypeAdult => 'Invitar a un adulto';

  @override
  String get invTypeAdultSub =>
      'Usa su propia cuenta y ve este perfil en su teléfono';

  @override
  String get invTypeDependent => 'Crear un perfil de dependiente';

  @override
  String get invTypeDependentSub =>
      'Para alguien a quien cuidas, como un niño. Tú gestionas todo por esa persona';

  @override
  String invSharing(String name) {
    return 'Compartiendo: $name';
  }

  @override
  String invOnlyOwner(String name) {
    return 'Solo el propietario de $name puede invitar a personas.';
  }

  @override
  String get invNoProfile => 'Elige primero un perfil.';

  @override
  String get invAccessSection => '¿Qué puede hacer?';

  @override
  String get invViewer => 'Observador';

  @override
  String get invViewerSub =>
      'Puede ver los medicamentos y dosis de este perfil. No puede cambiar nada';

  @override
  String get invCaregiver => 'Cuidador';

  @override
  String get invCaregiverSub =>
      'Puede ayudar a cuidar este perfil, según lo permitido abajo';

  @override
  String get invPermEdit => 'Añadir y cambiar medicamentos';

  @override
  String get invPermLog => 'Registrar dosis tomadas u omitidas';

  @override
  String get invPermHealth =>
      'Ver datos de salud (constantes, síntomas, médicos)';

  @override
  String get invRelationship => 'Relación (opcional)';

  @override
  String get invCreate => 'Crear código de invitación';

  @override
  String get invCreating => 'Creando...';

  @override
  String get invCodeTitle => 'Código de invitación';

  @override
  String invCodeNote(int days) {
    return 'Válido durante $days días y para una persona. Cualquiera que tenga este código puede unirse hasta que se use, así que compártelo solo con la persona indicada.';
  }

  @override
  String get invCopy => 'Copiar código';

  @override
  String get invShare => 'Compartir';

  @override
  String get invCopied => 'Código copiado';

  @override
  String invShareText(String profile, String code) {
    return 'Únete a $profile en MedRemind. Abre MedRemind, ve a Perfiles, elige \"Unirse con un código\" e introduce: $code';
  }

  @override
  String get invAnother => 'Crear otro';

  @override
  String get invOpenSection => 'Invitaciones abiertas';

  @override
  String invOpenItem(String role, String date) {
    return '$role · hasta $date';
  }

  @override
  String get invRevoke => 'Revocar';

  @override
  String invRevokeCode(String code) {
    return 'Revocar la invitación $code';
  }

  @override
  String get invRevokeTitle => '¿Revocar esta invitación?';

  @override
  String get invRevokeBody =>
      'El código deja de funcionar. Quienes ya se unieron conservan su acceso.';

  @override
  String get invRevoked => 'Invitación revocada';

  @override
  String get invFailed =>
      'No se pudo crear la invitación. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get invRevokeFailed =>
      'No se pudo revocar la invitación. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get invLoadFailed =>
      'No se pudieron cargar tus invitaciones abiertas.';

  @override
  String get invDepName => 'Nombre';

  @override
  String get invDepNameHint => 'p. ej., Sara';

  @override
  String get invDepNameEmpty => 'Escribe un nombre.';

  @override
  String get invDepNote =>
      'Un dependiente no tiene inicio de sesión. Ves y gestionas sus medicamentos desde tu cuenta.';

  @override
  String get invDepCreate => 'Crear perfil';

  @override
  String invDepCreated(String name) {
    return 'Se creó el perfil de $name';
  }

  @override
  String get invDepFailed =>
      'No se pudo crear el perfil. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get profilesJoin => 'Unirse con un código';

  @override
  String get profilesJoinSub => '¿Te invitaron? Introduce su código';

  @override
  String get joinTitle => 'Unirse con un código';

  @override
  String get joinHint => 'Introduce el código de invitación que recibiste.';

  @override
  String get joinCodeLabel => 'Código de invitación';

  @override
  String get joinLookUp => 'Comprobar código';

  @override
  String get joinChecking => 'Comprobando...';

  @override
  String get joinBadCode =>
      'Ese no es un código válido. Tiene 12 letras y números.';

  @override
  String get joinNotFound =>
      'No se encontró ninguna invitación con este código. Revísalo e inténtalo de nuevo.';

  @override
  String get joinOwnInvite =>
      'Esta es tu propia invitación. Envía el código a la persona que quieres invitar.';

  @override
  String get joinUsed => 'Esta invitación ya se usó.';

  @override
  String get joinRevoked => 'El propietario canceló esta invitación.';

  @override
  String get joinExpired =>
      'Esta invitación caducó. Pide una nueva al propietario.';

  @override
  String get joinAlready => 'Ya tienes acceso a este perfil.';

  @override
  String get joinLookupFailed =>
      'No se pudo comprobar el código. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String joinFrom(String name, String profile) {
    return '$name te invitó al perfil de $profile';
  }

  @override
  String joinFromUnknown(String profile) {
    return 'Te invitaron al perfil de $profile';
  }

  @override
  String get joinYouCan => 'Podrás:';

  @override
  String get joinCanView => 'Ver los medicamentos y dosis de este perfil';

  @override
  String get joinCannotChange => 'No podrás cambiar nada';

  @override
  String joinUntil(String date) {
    return 'Válida hasta $date';
  }

  @override
  String get joinAccept => 'Aceptar y unirme';

  @override
  String get joinJoining => 'Uniéndome...';

  @override
  String get joinFailed =>
      'No se pudo unir. Puede que la invitación se acabe de usar o que el perfil esté lleno. Inténtalo de nuevo o pide un código nuevo.';

  @override
  String joinDone(String profile) {
    return 'Te uniste al perfil de $profile';
  }

  @override
  String get joinOpen => 'Abrir este perfil';

  @override
  String get joinDoneButton => 'Listo';

  @override
  String get mpTitle => 'Permisos';

  @override
  String mpSubtitle(String name) {
    return 'Personas con acceso a $name';
  }

  @override
  String mpEmpty(String name) {
    return 'Nadie más tiene acceso a $name todavía.';
  }

  @override
  String get mpEmptyHint => 'Invita a alguien para compartir este perfil.';

  @override
  String get mpInvite => 'Invitar a alguien';

  @override
  String get mpMemberFallback => 'Miembro';

  @override
  String mpJoined(String date) {
    return 'Se unió el $date';
  }

  @override
  String get mpReadOnly => 'Solo lectura';

  @override
  String mpOnlyOwner(String name) {
    return 'Solo el propietario de $name puede cambiar quién tiene acceso.';
  }

  @override
  String get mpLoadFailed =>
      'No se pudo cargar a las personas con acceso. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String mpEditTitle(String name) {
    return 'Acceso de $name';
  }

  @override
  String get mpSave => 'Guardar cambios';

  @override
  String get mpSaving => 'Guardando...';

  @override
  String get mpSaved => 'Acceso actualizado';

  @override
  String get mpSaveFailed =>
      'No se pudieron guardar los cambios. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get mpRemove => 'Quitar acceso';

  @override
  String mpRemoveTitle(String name) {
    return '¿Quitar a $name?';
  }

  @override
  String mpRemoveBody(String name, String profile) {
    return '$name perderá el acceso a $profile de inmediato. Lo que registró permanece en el perfil.';
  }

  @override
  String mpRemoved(String name) {
    return '$name ya no tiene acceso';
  }

  @override
  String get mpRemoveFailed =>
      'No se pudo quitar el acceso. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get leaveAction => 'Salir del perfil';

  @override
  String leaveTooltip(String name) {
    return 'Salir de $name';
  }

  @override
  String leaveTitle(String name) {
    return '¿Salir de $name?';
  }

  @override
  String leaveBody(String name) {
    return 'Perderás el acceso a $name de inmediato. Para volver, el propietario tiene que invitarte de nuevo.';
  }

  @override
  String leaveDone(String name) {
    return 'Saliste de $name';
  }

  @override
  String get leaveFailed =>
      'No se pudo salir del perfil. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get fsTitle => 'Conecta a tu familia';

  @override
  String get fsSubtitle =>
      'Comparte tus medicamentos con un familiar o cuidador, o únete al perfil de otra persona. También puedes hacerlo más tarde desde Perfiles.';

  @override
  String get fsInviteTitle => 'Invitar a un cuidador o familiar';

  @override
  String get fsInviteSub =>
      'Obtienes un código para dárselo. Lo introducen en su propio teléfono';

  @override
  String get fsFinish => 'Terminar la configuración';

  @override
  String communityAvatarOption(int n) {
    return 'Avatar $n';
  }

  @override
  String get communityRulesNote =>
      'Sé amable. No des ni pidas consejo médico. Las publicaciones se pueden denunciar y los moderadores pueden eliminar lo que incumpla estas normas.';

  @override
  String get communityLoadMore => 'Cargar más';

  @override
  String get communityRefreshFailed =>
      'No se pudo actualizar. Se muestran las publicaciones cargadas antes.';

  @override
  String get communityAllBlocked =>
      'Las publicaciones de aquí son de personas que bloqueaste.';

  @override
  String get communityPostUnconfirmed =>
      'No pudimos confirmar tu publicación. Aún puede enviarse cuando vuelvas a tener conexión; revisa el grupo antes de publicar otra vez.';

  @override
  String get communityDiscardTitle => '¿Descartar lo que escribiste?';

  @override
  String get communityDiscard => 'Descartar';

  @override
  String get communityKeepWriting => 'Seguir escribiendo';

  @override
  String get communityMoreOptions => 'Más opciones';

  @override
  String get communityCommentUnconfirmed =>
      'No pudimos confirmar tu comentario. Aún puede enviarse cuando vuelvas a tener conexión; revisa los comentarios antes de enviarlo otra vez.';

  @override
  String get communityCommentsAllBlocked =>
      'Los comentarios de aquí son de personas que bloqueaste.';

  @override
  String get communitySavedAllBlocked =>
      'Tus publicaciones guardadas son de personas que bloqueaste.';

  @override
  String get communityDismissTitle => '¿Descartar estos reportes?';

  @override
  String get communityDismissBody =>
      'La publicación o el comentario se mantiene. Los reportes se eliminan y no se pueden recuperar.';

  @override
  String get communityDismissHiddenBody =>
      'Esta publicación seguirá oculta. Sin reportes ya no podrás volver a mostrarla desde aquí. Para mostrarla, cancela y elige primero mostrarla de nuevo.';

  @override
  String get splashTagline => 'Tu salud. Tu familia. A tiempo.';

  @override
  String get splashFooter => '© 2026 MedRemind · Seguro y privado';

  @override
  String get onboardTitle1 => 'No olvides ninguna dosis';

  @override
  String get onboardBody1 =>
      'Recibe recordatorios de cada medicamento, para ti y tu familia.';

  @override
  String get onboardTitle2 => 'Mantén el rumbo';

  @override
  String get onboardBody2 =>
      'Un horario de medicamentos simple y claro, cada día.';

  @override
  String get onboardTitle3 => 'Cuida a tu familia';

  @override
  String get onboardBody3 =>
      'Gestiona los recordatorios de tus seres queridos desde un solo lugar.';

  @override
  String get onboardTitle4 => 'Tu salud, más fácil';

  @override
  String get onboardBody4 =>
      'Crea buenos hábitos con recordatorios que se adaptan a tu rutina.';

  @override
  String get onboardNext => 'Siguiente';

  @override
  String get onboardStart => 'Empezar';

  @override
  String get onboardSkip => 'Omitir';

  @override
  String onboardPage(int page, int total) {
    return 'Página $page de $total';
  }

  @override
  String get appBlockedStoreError =>
      'No se pudo abrir la tienda. Abre tu tienda de aplicaciones y actualiza MedRemind.';

  @override
  String get appBlockedStillBlocked =>
      'Todavía no ha cambiado nada. Inténtalo más tarde.';

  @override
  String get aiConsentLater =>
      'Si más adelante se añaden respuestas escritas por IA, antes te volveremos a preguntar.';

  @override
  String get aiChatSend => 'Enviar';

  @override
  String get aiLabelBoxed => 'Advertencia en recuadro';

  @override
  String get aiLabelUses => 'Para qué se usa';

  @override
  String get aiLabelDoNotUse => 'No usar si';

  @override
  String get aiLabelWarnings => 'Advertencias';

  @override
  String get aiLabelSideEffects => 'Efectos secundarios';

  @override
  String get aiLabelInteractions => 'Interacciones';

  @override
  String get aiLabelStorage => 'Conservación';

  @override
  String get aiLabelEnglish =>
      'El texto oficial de la etiqueta está en inglés.';

  @override
  String get aiHistoryDeleteUnconfirmed =>
      'No pudimos confirmar la eliminación. Revisa tu conexión y vuelve a abrir esta lista.';

  @override
  String aiChatAssumedMedicine(String name) {
    return 'Esto es sobre $name, el medicamento de tu lista. Para otro medicamento, consulta a tu farmacéutico.';
  }

  @override
  String get notifActionTaken => 'Tomada';

  @override
  String get notifActionSkip => 'Omitir';

  @override
  String get notifActionSnooze => 'Posponer';

  @override
  String get notifChannelDoseQuiet => 'Avisos de alarmas sin responder';

  @override
  String get notifChannelDose => 'Recordatorios de dosis';

  @override
  String get notifChannelDoseDesc =>
      'Recordatorios programados de medicamentos';

  @override
  String get accountPurgeLoginRemains =>
      'Tus datos se eliminaron y se cerró la sesión, pero no se pudo quitar tu acceso (correo y contraseña). Contacta con soporte para eliminarlo.';

  @override
  String get scanCameraDenied => 'No se permite el acceso a la cámara';

  @override
  String get scanOpenSettings => 'Abrir ajustes';

  @override
  String get photoTitle => 'Foto de perfil';

  @override
  String get photoSubtitle => 'La foto se guarda en este teléfono.';

  @override
  String get photoGallery => 'Elegir de la galería';

  @override
  String get photoGalleryHint => 'Usa una foto de este teléfono';

  @override
  String get photoCamera => 'Hacer una foto';

  @override
  String get photoCameraHint => 'Usar la cámara';

  @override
  String get photoRemove => 'Quitar foto';

  @override
  String get photoRemoveHint => 'Mostrar el icono predeterminado';

  @override
  String get photoUpdated => 'Foto de perfil actualizada';

  @override
  String get photoRemoved => 'Foto de perfil eliminada';

  @override
  String get photoUpdateFailed =>
      'No se pudo actualizar la foto. Inténtalo de nuevo.';

  @override
  String get photoRemoveFailed =>
      'No se pudo quitar la foto. Inténtalo de nuevo.';

  @override
  String get photoAccessDenied =>
      'No se permitió el acceso. Puedes permitirlo en los ajustes del teléfono.';

  @override
  String get passwordShow => 'Mostrar contraseña';

  @override
  String get passwordHide => 'Ocultar contraseña';

  @override
  String get loadingLabel => 'Cargando';
}
