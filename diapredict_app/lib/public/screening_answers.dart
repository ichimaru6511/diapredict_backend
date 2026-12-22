// How the public self-check answers are handled.
// Source: docs/public_questionnaire.md, "Handling of answers".
// No Flutter code: this file can be tested on its own.

import 'screening_rules.dart';

// Answers are stored as these values by question id, never as text.
enum Answer {
  yes,
  yesTypeUnknown, // Q11 only: "Yes, diabetes type unknown"
  no,
  notSure,
  notApplicable, // "Never been pregnant" / "Never given birth"
}

const String familyId = 'family';
const String bigBabyId = 'big_baby';

// All 18 questions, in the order they are asked.
const List<Question> allQuestions = [
  ...historyQuestions,
  ...symptomQuestions,
  ...riskFactorQuestions,
];

// The answer buttons for one question.
List<Answer> answerOptions(String id) {
  if (id == familyId) {
    return const [Answer.yes, Answer.yesTypeUnknown, Answer.no, Answer.notSure];
  }
  if (id == gdmId || id == bigBabyId) {
    return const [Answer.yes, Answer.no, Answer.notSure, Answer.notApplicable];
  }
  return const [Answer.yes, Answer.no, Answer.notSure]; // standard
}

// Women-only questions do not apply to men.
bool appliesTo(Question q, Sex sex) => !q.womenOnly || sex == Sex.female;

// Only the answers that apply to this person (old women-only answers
// are dropped for men).
Map<String, Answer> applicableAnswers(Map<String, Answer> answers, Sex sex) {
  final result = <String, Answer>{};
  for (final q in allQuestions) {
    final answer = answers[q.id];
    if (answer != null && appliesTo(q, sex)) result[q.id] = answer;
  }
  return result;
}

// Confirmed run: Yes counts, No and "does not apply" do not,
// and "Not sure" is left out (never treated as No).
Map<String, bool> confirmedAnswers(Map<String, Answer> answers) {
  final map = <String, bool>{};
  answers.forEach((id, answer) {
    switch (answer) {
      case Answer.yes:
      case Answer.yesTypeUnknown:
        map[id] = true;
      case Answer.no:
      case Answer.notApplicable:
        map[id] = false;
      case Answer.notSure:
        break; // left out
    }
  });
  return map;
}

// "What if" run: the same, but every "Not sure" counts as Yes.
Map<String, bool> whatIfAnswers(Map<String, Answer> answers) {
  final map = confirmedAnswers(answers);
  answers.forEach((id, answer) {
    if (answer == Answer.notSure) map[id] = true;
  });
  return map;
}

double waistLimitFor(Sex sex) =>
    sex == Sex.female ? waistLimitWomen : waistLimitMen;

// The outcome shown to the user.
class ScreeningOutcome {
  final ScreeningLevel level; // always from the confirmed run
  final bool isIncomplete; // the uncertain information could change it
  final List<String> notSureIds; // in question order
  final bool waistCouldMatter; // waist empty and it could change the result

  const ScreeningOutcome({
    required this.level,
    required this.isIncomplete,
    required this.notSureIds,
    required this.waistCouldMatter,
  });
}

// Runs the same screening rule twice (incomplete-result rule):
//   1. confirmed answers only, waist as entered
//   2. every "Not sure" as Yes, and an empty waist set to the limit
// If the two levels differ, the result may be incomplete.
ScreeningOutcome runScreening({
  required int age,
  required Sex sex,
  required double heightCm,
  required double weightKg,
  double? waistCm,
  required Map<String, Answer> answers,
}) {
  final applicable = applicableAnswers(answers, sex);
  final confirmed = confirmedAnswers(applicable);
  final whatIf = whatIfAnswers(applicable);
  final limit = waistLimitFor(sex);

  // the unchanged rule from screening_rules.dart
  ScreeningLevel levelOf(Map<String, bool> map, double? waist) {
    return checkScreening(
      age: age,
      sex: sex,
      heightCm: heightCm,
      weightKg: weightKg,
      waistCm: waist,
      answers: map,
    ).level;
  }

  final level = levelOf(confirmed, waistCm);
  final whatIfLevel = levelOf(whatIf, waistCm ?? limit);

  // An empty waist "could matter" if, with every Not sure as Yes,
  // a waist at the limit gives a different level than no waist.
  final waistCouldMatter =
      waistCm == null && levelOf(whatIf, limit) != levelOf(whatIf, null);

  return ScreeningOutcome(
    level: level,
    isIncomplete: level != whatIfLevel,
    notSureIds: [
      for (final q in allQuestions)
        if (applicable[q.id] == Answer.notSure) q.id,
    ],
    waistCouldMatter: waistCouldMatter,
  );
}
