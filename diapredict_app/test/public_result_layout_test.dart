// Layout tests for the public result and report pages, in BM and EN.
// A RenderFlex overflow is reported as an error, which fails the test,
// so "no overflow" is checked on every screen size and text size.

import 'package:diapredict_app/public/language_switch.dart';
import 'package:diapredict_app/public/public_strings.dart';
import 'package:diapredict_app/public/screening_answers.dart';
import 'package:diapredict_app/public/screening_report_screen.dart';
import 'package:diapredict_app/public/screening_result_screen.dart';
import 'package:diapredict_app/public/screening_rules.dart';
import 'package:diapredict_app/public/screening_summary.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Screen sizes (logical pixels) and text sizes to try.
const sizes = [Size(320, 640), Size(360, 800)];
const textScales = [1.0, 1.3, 2.0];

// Every answer set to one value (Q1 "No" unless changed).
Map<String, Answer> allAnswers(Answer answer) => {
      for (final q in allQuestions) q.id: answer,
      diagnosedId: Answer.no,
    };

// A woman with a high BMI and an empty waist.
ScreeningSummary person({
  String name = 'Siti Aminah binti Abdullah',
  int age = 45,
  double weight = 72.5,
  Map<String, Answer> answers = const {},
}) {
  return ScreeningSummary(
    name: name,
    dob: DateTime(1980, 3, 14),
    age: age,
    screeningDate: DateTime(2026, 12, 23),
    sex: Sex.female,
    heightCm: 155,
    weightKg: weight,
    waistCm: null,
    answers: answers,
  );
}

// One person for each level, with long lists where possible.
ScreeningSummary personFor(ScreeningLevel level) {
  final ScreeningSummary s;
  switch (level) {
    case ScreeningLevel.underAge:
      s = person(age: 15);
    case ScreeningLevel.alreadyDiagnosed:
      s = person(answers: {diagnosedId: Answer.yes});
    case ScreeningLevel.hasSymptoms:
      // everything Yes: many symptoms and risk factors
      s = person(answers: {
        ...allAnswers(Answer.yes),
        diagnosedId: Answer.no,
        familyId: Answer.yesTypeUnknown,
      });
    case ScreeningLevel.meetsCriteria:
      // risk factors Yes, every symptom Not sure (long uncertain list)
      s = person(answers: {
        ...allAnswers(Answer.yes),
        for (final q in symptomQuestions) q.id: Answer.notSure,
      });
    case ScreeningLevel.ageOnly:
      // normal BMI, every risk factor Not sure
      s = person(weight: 50, answers: {
        ...allAnswers(Answer.no),
        for (final q in riskFactorQuestions) q.id: Answer.notSure,
      });
    case ScreeningLevel.noCriteria:
      // age 25, everything Not sure: the longest uncertain list
      s = person(age: 25, weight: 50, answers: allAnswers(Answer.notSure));
  }
  expect(s.level, level); // make sure the test data is right
  return s;
}

// Shows a page at one screen size, text size and language.
Future<void> showPage(WidgetTester tester, Widget page, Size size,
    double scale, Lang lang) async {
  publicLang.value = lang;
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    home: page,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(scale)),
      child: child!,
    ),
  ));
  await tester.pumpAndSettle();
}

void main() {
  tearDown(() => publicLang.value = Lang.bm);

  group('result page has no overflow', () {
    for (final lang in Lang.values) {
      for (final level in ScreeningLevel.values) {
        for (final size in sizes) {
          for (final scale in textScales) {
            testWidgets('${lang.name}, ${level.name}, $size, text x$scale',
                (tester) async {
              final page = ScreeningResultScreen(summary: personFor(level));
              await showPage(tester, page, size, scale, lang);
              expect(tester.takeException(), isNull);
              expect(find.text(Txt.resultTitle.of(lang)), findsOneWidget);
            });
          }
        }
      }
    }
  });

  group('report page has no overflow', () {
    final reportCases = {
      'many findings': ScreeningLevel.hasSymptoms,
      'long uncertain list': ScreeningLevel.noCriteria,
    };
    for (final lang in Lang.values) {
      for (final entry in reportCases.entries) {
        for (final withName in [true, false]) {
          for (final size in sizes) {
            for (final scale in textScales) {
              testWidgets(
                  '${lang.name}, ${entry.key}, name: $withName, $size, '
                  'text x$scale', (tester) async {
                final base = personFor(entry.value);
                final summary = ScreeningSummary(
                  name: withName ? base.name : '',
                  dob: base.dob,
                  age: base.age,
                  screeningDate: base.screeningDate,
                  sex: base.sex,
                  heightCm: base.heightCm,
                  weightKg: base.weightKg,
                  waistCm: base.waistCm,
                  answers: base.answers,
                );
                await showPage(tester, ScreeningReportScreen(summary: summary),
                    size, scale, lang);
                expect(tester.takeException(), isNull);
                expect(find.text(Txt.name.of(lang)),
                    withName ? findsOneWidget : findsNothing);
                // empty waist is shown as "Not provided"
                expect(find.text(Txt.notProvided.of(lang)), findsOneWidget);
              });
            }
          }
        }
      }
    }
  });

  testWidgets('noCriteria shows "This does not rule out diabetes."',
      (tester) async {
    await showPage(
        tester,
        ScreeningResultScreen(summary: person(age: 25, weight: 50)),
        const Size(360, 800),
        1,
        Lang.en);
    expect(find.text('This does not rule out diabetes.'), findsOneWidget);
  });

  testWidgets('only hasSymptoms shows the "very unwell" line', (tester) async {
    for (final level in ScreeningLevel.values) {
      await showPage(tester, ScreeningResultScreen(summary: personFor(level)),
          const Size(360, 800), 1, Lang.en);
      expect(find.text(Txt.veryUnwell.en),
          level == ScreeningLevel.hasSymptoms ? findsOneWidget : findsNothing,
          reason: level.name);
    }
  });

  testWidgets('uncertain section and incomplete note only when needed',
      (tester) async {
    // incomplete: everything Not sure
    await showPage(
        tester,
        ScreeningResultScreen(summary: personFor(ScreeningLevel.noCriteria)),
        const Size(360, 800),
        1,
        Lang.en);
    expect(find.text('Not sure or missing'), findsOneWidget);
    expect(find.text(Txt.incompleteTitle.en), findsOneWidget);
    expect(find.byType(IncompleteNote), findsNothing); // not repeated

    // complete: everything No, normal BMI
    await showPage(
        tester,
        ScreeningResultScreen(
            summary: person(age: 25, weight: 50, answers: allAnswers(Answer.no))),
        const Size(360, 800),
        1,
        Lang.en);
    expect(find.text('Not sure or missing'), findsNothing);
    expect(find.byType(IncompleteNote), findsNothing);
  });

  test('chips drop the part in brackets, except "(type unknown)"', () {
    expect(chipText(Txt.reportLabels['thirst']!, Lang.en), 'Excessive thirst');
    expect(chipText(Txt.reportLabels['thirst']!, Lang.bm), 'Dahaga berlebihan');
    expect(chipText(Txt.familyTypeUnknown, Lang.en),
        'First-degree relative with diabetes (type unknown)');
  });

  test('every question id has a report label', () {
    for (final q in allQuestions) {
      expect(reportLabel(q.id, Answer.yes).en, isNotEmpty, reason: q.id);
      expect(reportLabel(q.id, Answer.notSure).bm, isNotEmpty, reason: q.id);
    }
  });

  // ---------- Every level, complete and incomplete, in BM and EN ----------

  group('every level shows the right texts', () {
    // complete and incomplete people for each level. underAge and
    // alreadyDiagnosed can never be incomplete.
    Map<String, Answer> no(Map<String, Answer> changes) =>
        {...allAnswers(Answer.no), ...changes};
    final cases = <(String, ScreeningLevel, bool, ScreeningSummary)>[
      ('underAge', ScreeningLevel.underAge, false, person(age: 15)),
      ('alreadyDiagnosed', ScreeningLevel.alreadyDiagnosed, false,
          person(answers: no({diagnosedId: Answer.yes}))),
      ('hasSymptoms', ScreeningLevel.hasSymptoms, false,
          person(answers: no({'thirst': Answer.yes}))),
      ('hasSymptoms', ScreeningLevel.hasSymptoms, true,
          person(answers: no(
              {'thirst': Answer.yes, diagnosedId: Answer.notSure}))),
      ('meetsCriteria', ScreeningLevel.meetsCriteria, false,
          person(age: 25, answers: no({familyId: Answer.yes}))),
      ('meetsCriteria', ScreeningLevel.meetsCriteria, true,
          person(age: 25, answers: no(
              {familyId: Answer.yes, 'thirst': Answer.notSure}))),
      ('ageOnly', ScreeningLevel.ageOnly, false,
          person(weight: 50, answers: no({}))),
      ('ageOnly', ScreeningLevel.ageOnly, true,
          person(weight: 50, answers: no({familyId: Answer.notSure}))),
      ('noCriteria', ScreeningLevel.noCriteria, false,
          person(age: 25, weight: 50, answers: no({}))),
      ('noCriteria', ScreeningLevel.noCriteria, true,
          person(age: 25, weight: 50, answers: no({familyId: Answer.notSure}))),
    ];

    for (final (name, level, incomplete, summary) in cases) {
      final kind = incomplete ? 'incomplete' : 'complete';
      for (final lang in Lang.values) {
        testWidgets('$name, $kind, ${lang.name}', (tester) async {
          // the test data really gives this level
          expect(summary.level, level);
          expect(summary.outcome.isIncomplete, incomplete);

          final ownWording = level == ScreeningLevel.noCriteria && incomplete;
          final title = ownWording
              ? Txt.incompleteTitle
              : Txt.levelTitles[level]!;
          final message = ownWording
              ? Txt.incompleteResultMessage
              : Txt.levelMessages[level]!;
          final nextStep = ownWording
              ? Txt.incompleteNextStep
              : Txt.levelNextSteps[level]!;
          final note = incomplete && !ownWording;
          final hasReport = level != ScreeningLevel.underAge &&
              level != ScreeningLevel.alreadyDiagnosed;

          // result page
          await showPage(tester, ScreeningResultScreen(summary: summary),
              const Size(360, 800), 1, lang);
          expect(find.text(title.of(lang)), findsOneWidget);
          expect(find.text(message.of(lang)), findsOneWidget);
          expect(find.text(nextStep.of(lang)), findsOneWidget);
          expect(find.byType(IncompleteNote), note ? findsOneWidget : findsNothing);
          if (note) {
            expect(find.text(Txt.incompleteOther.of(lang)), findsOneWidget);
          }
          expect(find.text(Txt.notSureOrMissing.of(lang)),
              incomplete ? findsOneWidget : findsNothing);
          expect(find.text(Txt.viewReport.of(lang)),
              hasReport ? findsOneWidget : findsNothing);
          // the other language is not mixed in
          final other = lang == Lang.bm ? Lang.en : Lang.bm;
          expect(find.text(title.of(other)), findsNothing);

          // report page (only for levels that have one)
          if (hasReport) {
            await showPage(tester, ScreeningReportScreen(summary: summary),
                const Size(360, 800), 1, lang);
            expect(find.text(title.of(lang)), findsOneWidget);
            expect(find.text(nextStep.of(lang)), findsOneWidget);
            expect(find.byType(IncompleteNote),
                note ? findsOneWidget : findsNothing);
            expect(find.text(Txt.notSureOrMissing.of(lang)),
                incomplete ? findsOneWidget : findsNothing);
          }
        });
      }
    }
  });

  test('incomplete "no criteria" uses the approved wording', () {
    expect(Txt.incompleteTitle.bm, 'Keputusan saringan belum lengkap');
    expect(Txt.incompleteTitle.en, 'Screening result is incomplete');
    expect(Txt.incompleteResultMessage.bm,
        'Ada maklumat yang tiada atau tidak pasti yang boleh mengubah '
        'keputusan ini.');
    expect(Txt.incompleteResultMessage.en,
        'Some information is missing or uncertain and could change this '
        'result.');
    expect(Txt.incompleteNextStep.bm,
        'Tanya klinik sama ada anda perlu disaring. Keputusan ini tidak '
        'menolak kemungkinan diabetes.');
    expect(Txt.incompleteNextStep.en,
        'Ask a clinic whether you should be screened. This result does not '
        'rule out diabetes.');
  });
}
