// What the user entered, for the result and report pages.
// Plain Dart object in memory only: nothing here is saved, logged or sent.

import 'screening_labels.dart';
import 'screening_rules.dart';

class ScreeningSummary {
  final String name; // empty when not entered (the name is optional)
  final DateTime dob;
  final int age;
  final DateTime screeningDate;
  final Sex sex;
  final double heightCm;
  final double weightKg;
  final double? waistCm; // null when not entered
  final Set<String> yesIds; // ids of questions answered "Yes"

  const ScreeningSummary({
    required this.name,
    required this.dob,
    required this.age,
    required this.screeningDate,
    required this.sex,
    required this.heightCm,
    required this.weightKg,
    required this.waistCm,
    required this.yesIds,
  });

  // Same BMI as the screening rule uses.
  double get bmi => calculateBmi(heightCm, weightKg);

  // "Yes", and the question applies to this person (women-only not for men).
  bool _isYes(Question q) {
    if (q.womenOnly && sex == Sex.male) return false;
    return yesIds.contains(q.id);
  }

  // Short labels of the symptoms answered "Yes".
  List<String> get symptoms => symptomQuestions
      .where(_isYes)
      .map((q) => symptomLabels[q.id] ?? q.text)
      .toList();

  // Short labels of the risk factors: history (prediabetes, gdm),
  // the risk factor questions, then BMI and waist if they are high.
  List<String> get riskFactors {
    final questions = [
      ...historyQuestions.where((q) => q.id != diagnosedId),
      ...riskFactorQuestions,
    ];
    final labels = questions
        .where(_isYes)
        .map((q) => riskFactorLabels[q.id] ?? q.text)
        .toList();
    // limits come from screening_rules.dart, not written again here
    if (bmi >= bmiLimit) labels.add(elevatedBmiLabel);
    if (isWaistHigh(sex, waistCm)) labels.add(elevatedWaistLabel);
    return labels;
  }
}
