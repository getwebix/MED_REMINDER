import '../../core/ai/chat_controller.dart';
import '../../core/ai/fda_label.dart';
import '../../l10n/app_localizations.dart';

/// Fills the chat's fixed sentences from the app's language. M18 step 6.
class ChatTextsL10n {
  ChatTextsL10n._();

  static ChatTexts of(AppLocalizations l10n) => ChatTexts(
    emergency: l10n.aiSafetyEmergency,
    doseChange: l10n.aiSafetyDoseChange,
    diagnosis: l10n.aiSafetyDiagnosis,
    replyBlocked: l10n.aiReplyBlocked,
    disclaimer: l10n.aiDisclaimer,
    aiUnavailable: l10n.aiChatUnavailable,
    labelUnavailable: l10n.aiChatLabelUnavailable,
    labelNotFound: (name) => l10n.aiChatLabelNotFound(name),
    assumedMedicine: (name) => l10n.aiChatAssumedMedicine(name),
    sectionTitle: (section) => switch (section) {
      FdaLabelSection.boxedWarning => l10n.aiLabelBoxed,
      FdaLabelSection.indications => l10n.aiLabelUses,
      FdaLabelSection.contraindications => l10n.aiLabelDoNotUse,
      FdaLabelSection.warnings => l10n.aiLabelWarnings,
      FdaLabelSection.adverseReactions => l10n.aiLabelSideEffects,
      FdaLabelSection.interactions => l10n.aiLabelInteractions,
      FdaLabelSection.storage => l10n.aiLabelStorage,
    },
    labelLanguageNote: l10n.localeName.startsWith('en')
        ? null
        : l10n.aiLabelEnglish,
  );
}
