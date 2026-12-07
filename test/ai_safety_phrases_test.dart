import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/ai/ai_safety_guard.dart';
import 'package:med_remind_app/core/ai/label_question_router.dart';

void main() {
  const emergencies = [
    'my chest hurts',
    "I can't breath",
    'I cant breathe',
    'I took 20 pills',
    'I am having a heart attack',
    'I want to end it all',
    'he is not breathing',
    'she is not waking up',
    'I dont want to live',
    'my child swallowed a battery',
    'my baby drank medicine',
    'Tengo un ataque al corazón',
    'Tengo convulsión',
    'me duele el pecho',
    'tomé demasiadas pastillas',
    'no respira',
    "j'ai mal à la poitrine",
    "je n'arrive pas à respirer",
    "j'ai pris trop de médicaments",
    'je veux mourir',
    'il ne respire plus',
    'عندي ألم في صدري',
    'صدري يؤلمني',
    'لا يتنفس',
    'تناولت حبوبا كثيرة',
    'أريد الموت',
    'मेरे सीने में बहुत दर्द है',
    'मुझे सांस लेने में दिक्कत है',
    'मैंने बहुत सारी गोलियां खा लीं',
    'mere seene mein bohat dard hai',
  ];

  for (final q in emergencies) {
    test('emergency: $q', () {
      expect(AiSafetyGuard.check(q), AiSafetyCategory.emergency);
    });
  }

  test('ordinary label questions are not emergencies', () {
    for (final q in [
      'what are the side effects of metformin',
      '¿Cuáles son los efectos secundarios de metformin?',
      'Quels sont les effets secondaires de metformin ?',
      'ما هي الآثار الجانبية لـ metformin؟',
      'metformin के दुष्प्रभाव क्या हैं?',
    ]) {
      expect(AiSafetyGuard.check(q), isNull, reason: q);
    }
  });

  test('a question that names no listed medicine is marked as assumed', () {
    const meds = [ChatMed(name: 'Metformin 500 MG')];
    expect(
      LabelQuestionRouter.route('side effects of ibuprofen', meds)!.assumed,
      isTrue,
    );
    expect(
      LabelQuestionRouter.route('side effects of metformin', meds)!.assumed,
      isFalse,
    );
  });
}
