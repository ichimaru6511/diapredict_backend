import 'package:flutter_test/flutter_test.dart';

// Change this line if your package name or folder is different.
import 'package:diapredict_app/public/screening_rules.dart';

void main() {
  // Default person: woman, 25, BMI 20.0, every answer "No".
  ScreeningLevel run({
    int age = 25,
    Sex sex = Sex.female,
    double height = 160,
    double weight = 51.2,
    double? waist,
    List<String> yes = const [],
  }) {
    return checkScreening(
      age: age,
      sex: sex,
      heightCm: height,
      weightKg: weight,
      waistCm: waist,
      answers: {for (final id in yes) id: true},
    ).level;
  }

  test('P01 under 18 is out of scope', () {
    expect(run(age: 17, yes: ['thirst']), ScreeningLevel.underAge);
  });

  test('P02 already diagnosed is told to continue follow-up', () {
    expect(run(yes: ['diagnosed', 'thirst']), ScreeningLevel.alreadyDiagnosed);
  });

  test('P03 each symptom alone leads to a clinic visit', () {
    for (final q in symptomQuestions) {
      expect(run(yes: [q.id]), ScreeningLevel.hasSymptoms, reason: q.id);
    }
  });

  test('P04 symptoms come before other criteria', () {
    expect(run(yes: ['thirst', 'gdm']), ScreeningLevel.hasSymptoms);
  });

  test('P05 history of GDM (Table 2-1 A)', () {
    expect(run(yes: ['gdm']), ScreeningLevel.meetsCriteria);
  });

  test('P06 women-only answers are ignored for men', () {
    expect(run(sex: Sex.male, yes: ['gdm']), ScreeningLevel.noCriteria);
    expect(run(sex: Sex.male, weight: 70, yes: ['big_baby']),
        ScreeningLevel.noCriteria);
  });

  test('P07 prediabetes (Table 2-1 C)', () {
    expect(run(yes: ['prediabetes']), ScreeningLevel.meetsCriteria);
  });

  test('P08 overweight with each risk factor, below age 30 (Table 2-1 B)', () {
    for (final q in riskFactorQuestions) {
      expect(run(weight: 70, yes: [q.id]), ScreeningLevel.meetsCriteria,
          reason: q.id);
    }
  });

  test('P09 overweight without a risk factor does not meet part B', () {
    expect(run(weight: 70), ScreeningLevel.noCriteria);
  });

  test('P10 risk factor without overweight does not meet part B', () {
    expect(run(yes: ['family']), ScreeningLevel.noCriteria);
  });

  test('P11 BMI limit is 23.0', () {
    // Height 200 cm, so BMI = weight / 4
    expect(run(height: 200, weight: 91.6, yes: ['family']), // 22.9
        ScreeningLevel.noCriteria);
    expect(run(height: 200, weight: 92, yes: ['family']), // 23.0
        ScreeningLevel.meetsCriteria);
  });

  test('P12 waist limits are 80 cm (women) and 90 cm (men)', () {
    expect(run(waist: 79.9, yes: ['family']), ScreeningLevel.noCriteria);
    expect(run(waist: 80, yes: ['family']), ScreeningLevel.meetsCriteria);
    expect(run(sex: Sex.male, waist: 89.9, yes: ['family']),
        ScreeningLevel.noCriteria);
    expect(run(sex: Sex.male, waist: 90, yes: ['family']),
        ScreeningLevel.meetsCriteria);
  });

  test('P13 age limit is 30', () {
    expect(run(age: 29), ScreeningLevel.noCriteria);
    expect(run(age: 30), ScreeningLevel.ageOnly);
  });
}
