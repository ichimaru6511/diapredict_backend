// What the user entered, for the result and report pages.
// Plain Dart object in memory only: nothing here is saved, logged or sent.

import 'public_strings.dart';
import 'screening_answers.dart';
import 'screening_rules.dart';

class ScreeningSummary {
  final String name;
  final DateTime dob;
  final int age;
  final DateTime screeningDate;
  final Sex sex;
  final double heightCm;
  final double weightKg;
  final double? waistCm; // null when not entered
  final Map<String, Answer> answers; // by question id

  ScreeningSummary({
    required this.name,
    required this.dob,
    required this.age,
    required this.screeningDate,
    required this.sex,
    required this.heightCm,
    required this.weightKg,
    required this.waistCm,
    required this.answers,
  });

  // Both screening runs, worked out once (see screening_answers.dart).
  late final ScreeningOutcome outcome = runScreening(
    age: age,
    sex: sex,
    heightCm: heightCm,
    weightKg: weightKg,
    waistCm: waistCm,
    answers: answers,
  );

  ScreeningLevel get level => outcome.level;

  // Same BMI as the screening rule uses.
  double get bmi => calculateBmi(heightCm, weightKg);

  // Only answers that apply (women-only answers are ignored for men).
  Map<String, Answer> get _applicable => applicableAnswers(answers, sex);

  // Labels of the symptoms answered Yes.
  List<Tx> get symptoms {
    final a = _applicable;
    return [
      for (final q in symptomQuestions)
        if (a[q.id] == Answer.yes) reportLabel(q.id, Answer.yes),
    ];
  }

  // Labels of the risk factors: prediabetes, GDM, the step 4 questions,
  // then BMI and waist if they are high (limits from screening_rules.dart).
  List<Tx> get riskFactors {
    final a = _applicable;
    final questions = [
      ...historyQuestions.where((q) => q.id != diagnosedId),
      ...riskFactorQuestions,
    ];
    return [
      for (final q in questions)
        if (a[q.id] == Answer.yes || a[q.id] == Answer.yesTypeUnknown)
          reportLabel(q.id, a[q.id]!),
      if (bmi >= bmiLimit) Txt.elevatedBmi,
      if (isWaistHigh(sex, waistCm)) Txt.elevatedWaist,
    ];
  }

  // Labels of every "Not sure" item, plus "Waist not measured" when the
  // empty waist could change the result.
  List<Tx> get uncertain => [
    for (final id in outcome.notSureIds) reportLabel(id, Answer.notSure),
    if (outcome.waistCouldMatter) Txt.waistNotMeasured,
  ];
}
