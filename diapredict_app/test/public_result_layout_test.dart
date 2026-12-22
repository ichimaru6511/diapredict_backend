// Layout tests for the public result and report pages.
// A RenderFlex overflow is reported as an error, which fails the test,
// so "no overflow" is checked on every screen size and text size.

import 'package:diapredict_app/public/screening_labels.dart';
import 'package:diapredict_app/public/screening_report_screen.dart';
import 'package:diapredict_app/public/screening_result_screen.dart';
import 'package:diapredict_app/public/screening_rules.dart';
import 'package:diapredict_app/public/screening_summary.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Screen sizes (logical pixels) and text sizes to try.
const sizes = [Size(320, 640), Size(360, 800)];
const textScales = [1.0, 2.0];

// A person with a high BMI and a high waist, plus the given "Yes" ids.
ScreeningSummary person({
  String name = 'Siti Aminah binti Abdullah',
  int age = 45,
  Set<String> yesIds = const {},
}) {
  return ScreeningSummary(
    name: name,
    dob: DateTime(1980, 3, 14),
    age: age,
    screeningDate: DateTime(2026, 12, 23),
    sex: Sex.female,
    heightCm: 155,
    weightKg: 72.5,
    waistCm: 92,
    yesIds: yesIds,
  );
}

// Real results from checkScreening(), one for each level.
ScreeningResult resultFor(ScreeningLevel level) {
  int age = 25;
  final answers = <String, bool>{};
  switch (level) {
    case ScreeningLevel.underAge:
      age = 15;
    case ScreeningLevel.alreadyDiagnosed:
      answers[diagnosedId] = true;
    case ScreeningLevel.hasSymptoms:
      answers['thirst'] = true;
    case ScreeningLevel.meetsCriteria:
      answers[prediabetesId] = true;
    case ScreeningLevel.ageOnly:
      age = 45;
    case ScreeningLevel.noCriteria:
      break;
  }
  final result = checkScreening(
    age: age,
    sex: Sex.female,
    heightCm: 160,
    weightKg: 51, // BMI 19.9, normal
    answers: answers,
  );
  expect(result.level, level); // make sure the test data is right
  return result;
}

// Every symptom and risk factor answered "Yes".
final allYes = {
  ...symptomQuestions.map((q) => q.id),
  ...riskFactorQuestions.map((q) => q.id),
  prediabetesId,
  gdmId,
};

// Shows a page at one screen size and text size.
Future<void> showPage(
    WidgetTester tester, Widget page, Size size, double scale) async {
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
  group('result page has no overflow', () {
    for (final level in ScreeningLevel.values) {
      for (final size in sizes) {
        for (final scale in textScales) {
          testWidgets('${level.name}, $size, text x$scale', (tester) async {
            final page = ScreeningResultScreen(
              result: resultFor(level),
              summary: person(yesIds: allYes), // many chips
            );
            await showPage(tester, page, size, scale);
            expect(tester.takeException(), isNull);
            expect(find.text('Screening Result'), findsOneWidget);
          });
        }
      }
    }
  });

  group('report page has no overflow', () {
    for (final withName in [true, false]) {
      for (final size in sizes) {
        for (final scale in textScales) {
          testWidgets('name: $withName, $size, text x$scale', (tester) async {
            final page = ScreeningReportScreen(
              result: resultFor(ScreeningLevel.hasSymptoms),
              summary: person(name: withName ? 'Siti Aminah' : '', yesIds: allYes),
            );
            await showPage(tester, page, size, scale);
            expect(tester.takeException(), isNull);
            expect(find.text('Name'), withName ? findsOneWidget : findsNothing);
          });
        }
      }
    }
  });

  testWidgets('noCriteria shows "This does not rule out diabetes."',
      (tester) async {
    await showPage(
        tester,
        ScreeningResultScreen(
            result: resultFor(ScreeningLevel.noCriteria), summary: person()),
        const Size(360, 800),
        1);
    expect(find.text('This does not rule out diabetes.'), findsOneWidget);
  });

  testWidgets('only hasSymptoms shows the "very unwell" line', (tester) async {
    for (final level in ScreeningLevel.values) {
      await showPage(
          tester,
          ScreeningResultScreen(result: resultFor(level), summary: person()),
          const Size(360, 800),
          1);
      expect(find.text(veryUnwellText),
          level == ScreeningLevel.hasSymptoms ? findsOneWidget : findsNothing,
          reason: level.name);
    }
  });

  test('every symptom and risk factor id has a short label', () {
    for (final q in symptomQuestions) {
      expect(symptomLabels[q.id], isNotNull, reason: q.id);
    }
    for (final q in riskFactorQuestions) {
      expect(riskFactorLabels[q.id], isNotNull, reason: q.id);
    }
    expect(riskFactorLabels[prediabetesId], isNotNull);
    expect(riskFactorLabels[gdmId], isNotNull);
  });
}
