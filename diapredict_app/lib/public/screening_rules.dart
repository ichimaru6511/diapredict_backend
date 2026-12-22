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
// Only ids here. The question text (BM and EN) is in public_strings.dart.
// Source of the questions: docs/public_questionnaire.md
class Question {
  final String id;
  final bool womenOnly;

  const Question(this.id, {this.womenOnly = false});
}

const String diagnosedId = 'diagnosed';
const String prediabetesId = 'prediabetes';
const String gdmId = 'gdm';

// Step 2: Q1-Q3
const List<Question> historyQuestions = [
  Question(diagnosedId), // Q1, not a criterion
  Question(prediabetesId), // Q2, Table 2-1 C
  Question(gdmId, womenOnly: true), // Q3, Table 2-1 A
];

// Step 3: Q4-Q10, CPG Section 2.2: symptoms suggestive of T2DM
const List<Question> symptomQuestions = [
  Question('frequent_urination'),
  Question('night_urination'),
  Question('thirst'),
  Question('hunger'),
  Question('weight_loss'),
  Question('fatigue'),
  Question('genital_itch'),
];

// Step 4: Q11-Q18, CPG Table 2-1, part B: risk factors that count
// when overweight
const List<Question> riskFactorQuestions = [
  Question('family'),
  Question('hypertension'),
  Question('cvd'),
  Question('inactive'),
  Question('skin_patches'),
  Question('pcos', womenOnly: true),
  Question('medicines'),
  Question('big_baby', womenOnly: true),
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

// Only the level. Titles and advice (BM and EN) are in public_strings.dart.
class ScreeningResult {
  final ScreeningLevel level;

  const ScreeningResult(this.level);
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
    return const ScreeningResult(ScreeningLevel.underAge);
  }
  if (answers[diagnosedId] == true) {
    return const ScreeningResult(ScreeningLevel.alreadyDiagnosed);
  }

  // Step 2: symptoms
  final symptoms = symptomQuestions.where(yes).toList();

  // Step 3: Table 2-1 criteria
  final partA = sex == Sex.female && answers[gdmId] == true; // GDM
  final partC = answers[prediabetesId] == true; // prediabetes

  final bmi = calculateBmi(heightCm, weightKg);
  final bmiHigh = bmi >= bmiLimit;
  final waistHigh = isWaistHigh(sex, waistCm);
  final riskFactors = riskFactorQuestions.where(yes).toList();

  // Part B: overweight AND at least one risk factor
  final partB = (bmiHigh || waistHigh) && riskFactors.isNotEmpty;

  // Step 4: choose one result, most important first
  if (symptoms.isNotEmpty) {
    return const ScreeningResult(ScreeningLevel.hasSymptoms);
  }
  if (partA || partB || partC) {
    return const ScreeningResult(ScreeningLevel.meetsCriteria);
  }
  if (age >= screeningStartAge) {
    return const ScreeningResult(ScreeningLevel.ageOnly);
  }
  return const ScreeningResult(ScreeningLevel.noCriteria);
}
