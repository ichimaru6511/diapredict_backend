// Tests for lib/public/screening_answers.dart (two runs, incomplete
// results and uncertain items). No Flutter widgets needed.

import 'package:diapredict_app/public/public_strings.dart';
import 'package:diapredict_app/public/screening_answers.dart';
import 'package:diapredict_app/public/screening_rules.dart';
import 'package:diapredict_app/public/screening_summary.dart';
import 'package:flutter_test/flutter_test.dart';

// Base person: age 25, 160 cm, 51 kg (BMI 19.9), waist empty, all No.
ScreeningSummary person({
  int age = 25,
  Sex sex = Sex.female,
  double weight = 51,
  double? waist,
  Map<String, Answer> changes = const {},
}) {
  final answers = <String, Answer>{
    for (final q in allQuestions)
      if (appliesTo(q, sex)) q.id: Answer.no,
    ...changes,
  };
  return ScreeningSummary(
    name: 'Test',
    dob: DateTime(2000, 1, 1),
    age: age,
    screeningDate: DateTime(2026, 12, 23),
    sex: sex,
    heightCm: 160,
    weightKg: weight,
    waistCm: waist,
    answers: answers,
  );
}

// English text of a list of labels, easier to read in the tests.
List<String> en(List<Tx> labels) => labels.map((t) => t.en).toList();

void main() {
  test('diagnosed Yes: alreadyDiagnosed', () {
    final s = person(changes: {diagnosedId: Answer.yes});
    expect(s.level, ScreeningLevel.alreadyDiagnosed);
  });

  test('diagnosed Not sure: noCriteria and incomplete', () {
    final s = person(changes: {diagnosedId: Answer.notSure});
    expect(s.level, ScreeningLevel.noCriteria);
    expect(s.outcome.isIncomplete, isTrue);
    expect(en(s.uncertain), contains('Previous diabetes diagnosis'));
  });

  test('woman, diagnosed No and gdm Yes: meetsCriteria', () {
    final s = person(changes: {diagnosedId: Answer.no, gdmId: Answer.yes});
    expect(s.level, ScreeningLevel.meetsCriteria);
  });

  test('woman, gdm Never been pregnant: not incomplete, not uncertain', () {
    final s = person(changes: {gdmId: Answer.notApplicable});
    expect(s.level, ScreeningLevel.noCriteria);
    expect(s.outcome.isIncomplete, isFalse);
    expect(s.uncertain, isEmpty);
  });

  test('woman, pcos Yes with and without overweight', () {
    // 70 kg = BMI 27.3
    expect(person(weight: 70, changes: {'pcos': Answer.yes}).level,
        ScreeningLevel.meetsCriteria);

    // 51 kg, waist empty: the waist could change the result
    final noWaist = person(changes: {'pcos': Answer.yes});
    expect(noWaist.level, ScreeningLevel.noCriteria);
    expect(noWaist.outcome.isIncomplete, isTrue);
    expect(en(noWaist.uncertain), ['Waist not measured']);

    // same with waist 70 cm: nothing is missing
    final withWaist = person(waist: 70, changes: {'pcos': Answer.yes});
    expect(withWaist.level, ScreeningLevel.noCriteria);
    expect(withWaist.outcome.isIncomplete, isFalse);
    expect(withWaist.uncertain, isEmpty);
  });

  test('skin_patches and pcos are listed separately', () {
    final s = person(
        weight: 70,
        changes: {'skin_patches': Answer.yes, 'pcos': Answer.yes});
    expect(
        en(s.riskFactors),
        containsAll([
          'Dark, thick skin patches (possible acanthosis nigricans)',
          'PCOS',
        ]));
  });

  test('man: old women-only answers are ignored everywhere', () {
    final s = person(sex: Sex.male, weight: 70, changes: {
      gdmId: Answer.yes,
      'pcos': Answer.yes,
      'big_baby': Answer.notSure,
    });
    expect(s.level, ScreeningLevel.noCriteria); // only "Elevated BMI"
    expect(s.outcome.isIncomplete, isFalse);
    expect(s.uncertain, isEmpty);
    expect(en(s.riskFactors), ['Elevated BMI']);
  });

  test('family Yes, type unknown: meetsCriteria with its own label', () {
    final s = person(weight: 70, changes: {familyId: Answer.yesTypeUnknown});
    expect(s.level, ScreeningLevel.meetsCriteria);
    expect(en(s.riskFactors),
        contains('First-degree relative with diabetes (type unknown)'));
  });

  test('family Not sure: noCriteria and incomplete', () {
    final s = person(weight: 70, changes: {familyId: Answer.notSure});
    expect(s.level, ScreeningLevel.noCriteria);
    expect(s.outcome.isIncomplete, isTrue);
    expect(en(s.uncertain), ['Family history of diabetes']);
  });

  test('thirst Not sure: incomplete, at age 25 and at age 30', () {
    final young = person(changes: {'thirst': Answer.notSure});
    expect(young.level, ScreeningLevel.noCriteria);
    expect(young.outcome.isIncomplete, isTrue);

    final older = person(age: 30, changes: {'thirst': Answer.notSure});
    expect(older.level, ScreeningLevel.ageOnly);
    expect(older.outcome.isIncomplete, isTrue);
  });

  test('thirst Yes and family Not sure: hasSymptoms, not incomplete', () {
    final s = person(
        changes: {'thirst': Answer.yes, familyId: Answer.notSure});
    expect(s.level, ScreeningLevel.hasSymptoms);
    expect(s.outcome.isIncomplete, isFalse);
    expect(en(s.uncertain), contains('Family history of diabetes'));
  });

  test('every question as Not sure is listed as uncertain', () {
    for (final q in allQuestions) {
      final s = person(changes: {q.id: Answer.notSure});
      expect(s.outcome.notSureIds, [q.id], reason: q.id);
      expect(s.uncertain.first, reportLabel(q.id, Answer.notSure),
          reason: q.id);
    }
  });
}
