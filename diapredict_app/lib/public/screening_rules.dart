// Public self-check rules for DiaPredict.
//
// Adapted from: Malaysian CPG, Management of Type 2 Diabetes Mellitus,
// 6th edition (2020), Section 2.2 and Table 2-1 (printed pages 22-23).
//
// This file has no Flutter code and no database code. If a doctor or
// supervisor changes a rule, this is the only file that needs editing.

// ---------- Limits taken from the CPG ----------
const int adultAge = 18;
const int screeningStartAge = 30; // Table 2-1 note: start at the age of 30
const double bmiLimit = 23.0;
const double waistLimitWomen = 80.0; // cm
const double waistLimitMen = 90.0; // cm

enum Sex { female, male }

// ---------- Questions ----------
class Question {
  final String id;
  final String text;
  final bool womenOnly;

  const Question(this.id, this.text, {this.womenOnly = false});
}

const String diagnosedId = 'diagnosed';
const String prediabetesId = 'prediabetes';
const String gdmId = 'gdm';

const List<Question> historyQuestions = [
  Question(diagnosedId, 'Has a doctor ever told you that you have diabetes?'),
  Question(prediabetesId, 'Have you ever been told you have prediabetes?'),
  Question(gdmId, 'Did you ever have diabetes during a pregnancy?',
      womenOnly: true),
];

// CPG Section 2.2: symptoms suggestive of T2DM
const List<Question> symptomQuestions = [
  Question('frequent_urination', 'Do you pass urine more often than usual?'),
  Question('night_urination', 'Do you often wake at night to pass urine?'),
  Question('thirst', 'Are you unusually thirsty?'),
  Question('hunger', 'Are you unusually hungry?'),
  Question('weight_loss', 'Have you lost weight without trying?'),
  Question('fatigue', 'Do you feel unusually tired or weak?'),
  Question('genital_itch', 'Do you have itching or soreness of the genitals?'),
];

// CPG Table 2-1, part B: risk factors that count when overweight
const List<Question> riskFactorQuestions = [
  Question('family', 'Does a parent, brother, sister or child have diabetes?'),
  Question('hypertension',
      'Do you have high blood pressure, or take medicine for it?'),
  Question('cvd', 'Have you ever had heart disease or a stroke?'),
  Question('inactive', 'Are you physically inactive, or sitting most of the day?'),
  Question('insulin_resistance',
      'Do you have dark, thick skin on the neck or armpits, or PCOS?'),
  Question('medicines',
      'Do you take any of these long term: steroids, HIV medicine, '
      'antipsychotics, thiazide diuretics, beta blockers or statins?'),
  Question('big_baby', 'Have you given birth to a baby of 4 kg or more?',
      womenOnly: true),
];

// ---------- Result ----------
enum ScreeningLevel {
  underAge, // below 18, different criteria apply
  alreadyDiagnosed, // screening is not for this person
  hasSymptoms, // CPG 2.2
  meetsCriteria, // CPG Table 2-1 A, B or C
  ageOnly, // no criteria above, but aged 30 or older
  noCriteria, // nothing met today
}

class ScreeningResult {
  final ScreeningLevel level;
  final String title;
  final String advice;
  final List<String> reasons;

  const ScreeningResult(this.level, this.title, this.advice, this.reasons);
}

// ---------- Calculations ----------

// BMI is rounded to one decimal so the value shown on screen
// is the same value that the rule uses.
double calculateBmi(double heightCm, double weightKg) {
  final heightM = heightCm / 100;
  final bmi = weightKg / (heightM * heightM);
  return double.parse(bmi.toStringAsFixed(1));
}

bool isWaistHigh(Sex sex, double? waistCm) {
  if (waistCm == null) return false; // waist is optional
  final limit = sex == Sex.female ? waistLimitWomen : waistLimitMen;
  return waistCm >= limit;
}

// ---------- Main rule ----------
ScreeningResult checkScreening({
  required int age,
  required Sex sex,
  required double heightCm,
  required double weightKg,
  double? waistCm,
  required Map<String, bool> answers,
}) {
  // A question counts as "yes" only if it applies to this person.
  bool yes(Question q) {
    if (q.womenOnly && sex == Sex.male) return false;
    return answers[q.id] == true;
  }

  // Step 1: people this self-check is not meant for
  if (age < adultAge) {
    return const ScreeningResult(
      ScreeningLevel.underAge,
      'This self-check is for adults',
      'Screening for people under 18 uses different criteria. '
          'Please talk to a doctor or clinic, especially if you feel unwell.',
      [],
    );
  }
  if (answers[diagnosedId] == true) {
    return const ScreeningResult(
      ScreeningLevel.alreadyDiagnosed,
      'Please continue your clinic follow-up',
      'This self-check is for people who have not been diagnosed. '
          'Keep to your clinic appointments and treatment plan.',
      [],
    );
  }

  // Step 2: collect symptoms
  final symptoms = symptomQuestions.where(yes).toList();

  // Step 3: collect Table 2-1 criteria
  final criteria = <String>[];

  if (sex == Sex.female && answers[gdmId] == true) {
    criteria.add('History of diabetes during pregnancy'); // Part A
  }
  if (answers[prediabetesId] == true) {
    criteria.add('History of prediabetes'); // Part C
  }

  final bmi = calculateBmi(heightCm, weightKg);
  final bmiHigh = bmi >= bmiLimit;
  final waistHigh = isWaistHigh(sex, waistCm);
  final riskFactors = riskFactorQuestions.where(yes).toList();

  // Part B: overweight AND at least one risk factor
  if ((bmiHigh || waistHigh) && riskFactors.isNotEmpty) {
    if (bmiHigh) {
      criteria.add('Your BMI is ${bmi.toStringAsFixed(1)}. '
          'The Malaysian guideline uses 23 or above for screening.');
    }
    if (waistHigh) {
      criteria.add('Waist measurement above the limit');
    }
    criteria.add(riskFactors.length == 1
        ? 'You reported 1 risk factor for diabetes'
        : 'You reported ${riskFactors.length} risk factors for diabetes');
  }

  // Step 4: choose one result, most important first
  if (symptoms.isNotEmpty) {
    return ScreeningResult(
      ScreeningLevel.hasSymptoms,
      'Please visit a clinic for a blood test',
      'You reported symptoms that should be checked. They can have other '
          'causes, and only a blood test can tell. If you feel very unwell, '
          'get medical care straight away.',
      [
        symptoms.length == 1
            ? 'You reported 1 symptom that should be checked'
            : 'You reported ${symptoms.length} symptoms that should be checked',
        ...criteria,
      ],
    );
  }
  if (criteria.isNotEmpty) {
    return ScreeningResult(
      ScreeningLevel.meetsCriteria,
      'Diabetes screening is recommended',
      'Please ask a clinic for a diabetes blood test. '
          'If the result is normal, repeat the test every year.',
      criteria,
    );
  }
  if (age >= screeningStartAge) {
    return const ScreeningResult(
      ScreeningLevel.ageOnly,
      'Routine screening is recommended at your age',
      'Adults are advised to start diabetes screening at age 30. '
          'If the result is normal, repeat the test every year.',
      ['Aged 30 or older'],
    );
  }
  return const ScreeningResult(
    ScreeningLevel.noCriteria,
    'No screening criteria met today',
    'This does not rule out diabetes. Check again if your health changes, '
        'and see a clinic if you develop symptoms.',
    [],
  );
}
