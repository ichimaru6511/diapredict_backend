// Accessibility checks for the four form steps on small phones with
// larger text: no overflow, the end of each step can be reached by
// scrolling and is not hidden by the bottom bar, and Next scrolls to the
// first error. A RenderFlex overflow is reported as an error and fails
// the test. The real Roboto font is used, so text widths are realistic.

import 'package:diapredict_app/public/language_switch.dart';
import 'package:diapredict_app/public/public_screening_screen.dart';
import 'package:diapredict_app/public/public_strings.dart';
import 'package:diapredict_app/public/screening_rules.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'public_questionnaire_test.dart' show loadRealFont;

// Small phones (logical pixels) and text sizes to try.
const screens = [Size(320, 568), Size(360, 640)];
const textScales = [1.0, 1.3, 2.0];

Future<void> openForm(
  WidgetTester tester,
  Size size,
  double scale, {
  ThemeData? theme,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  // same button text size and weight as the app theme
  const buttonText = TextStyle(
    fontFamily: 'Roboto',
    fontSize: 16,
    fontWeight: FontWeight.w600,
  );
  await tester.pumpWidget(
    MaterialApp(
      theme:
          theme ??
          ThemeData(
            fontFamily: 'Roboto',
            filledButtonTheme: FilledButtonThemeData(
              style: FilledButton.styleFrom(
                minimumSize: const Size(64, 52),
                textStyle: buttonText,
              ),
            ),
            outlinedButtonTheme: OutlinedButtonThemeData(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(64, 52),
                textStyle: buttonText,
              ),
            ),
          ),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: const PublicScreeningScreen(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Finder get scrollView => find.byType(SingleChildScrollView).first;
Finder get nextButton => find.byType(FilledButton);

// Scrolls to the end of the step. The last card must then be fully
// inside the scroll area, and the scroll area must end above the
// bottom bar, so nothing is hidden behind it.
Future<void> expectEndReachable(WidgetTester tester, String where) async {
  await tester.drag(scrollView, const Offset(0, -20000));
  await tester.pumpAndSettle();
  final area = tester.getRect(scrollView);
  final lastCard = tester.getRect(find.byType(Card).last);
  expect(
    lastCard.bottom,
    lessThanOrEqualTo(area.bottom + 0.5),
    reason: '$where: end of the step cannot be reached',
  );
  expect(
    area.bottom,
    lessThanOrEqualTo(tester.getRect(nextButton).top),
    reason: '$where: bottom bar covers the content',
  );
}

// From the end of the step, press Next with something missing. The page
// must scroll back so the first missing item's text is on screen, and its
// error too, unless that item is taller than the screen (very large text).
Future<void> expectNextShowsFirstError(
  WidgetTester tester,
  String itemText,
  String errorText,
  String where,
) async {
  await tap(tester, nextButton);
  final area = tester.getRect(scrollView);
  final item = tester.getRect(find.text(itemText).first);
  final error = tester.getRect(find.text(errorText).first);
  expect(
    item.top,
    greaterThanOrEqualTo(area.top - 0.5),
    reason: '$where: first missing item is above the screen',
  );
  // a question block has 14 px padding above its text
  final block = find.ancestor(
    of: find.text(itemText).first,
    matching: find.byWidgetPredicate(
      (w) =>
          w is Padding && w.padding == const EdgeInsets.symmetric(vertical: 14),
    ),
  );
  final top = block.evaluate().isEmpty
      ? item.top
      : tester.getRect(block.first).top;
  final fitsOnScreen = error.bottom - top <= area.height;
  // the item's text must be fully visible, unless the text alone is
  // taller than the screen (then its start is shown, checked above)
  if (item.bottom - top <= area.height) {
    expect(
      item.bottom,
      lessThanOrEqualTo(area.bottom + 0.5),
      reason: '$where: first missing item is below the screen',
    );
  }
  if (fitsOnScreen) {
    expect(
      error.bottom,
      lessThanOrEqualTo(area.bottom + 0.5),
      reason: '$where: first error is below the screen',
    );
  }
}

// Picks 15 January 1990, making sure each item is fully on screen before
// tapping it (the list and calendar are small with large text).
Future<void> pickDob(WidgetTester tester, Lang lang) async {
  await tap(tester, find.byIcon(Icons.cake_outlined));
  final year = find.text('1990');
  await tester.scrollUntilVisible(
    year,
    100,
    scrollable: find.descendant(
      of: find.byType(YearPicker),
      matching: find.byType(Scrollable),
    ),
  );
  await tap(tester, year);
  await tap(tester, find.text('15'));
  await tap(tester, find.text(lang == Lang.bm ? 'Pilih' : 'OK'));
  expect(find.text('15/01/1990'), findsOneWidget);
}

Future<void> answerAllNo(WidgetTester tester, Lang lang) async {
  final no = find.text(Txt.no.of(lang));
  final count = no.evaluate().length;
  for (var i = 0; i < count; i++) {
    await tap(tester, no.at(i));
  }
}

// The whole check for one language, screen and text size: every step,
// then the result page. theme: the app's real theme (used by a one-off
// run with the real fonts); by default a plain theme with Roboto.
Future<void> checkAllSteps(
  WidgetTester tester,
  Lang lang,
  Size size,
  double scale, {
  ThemeData? theme,
}) async {
  publicLang.value = lang;
  await openForm(tester, size, scale, theme: theme);
  String t(Tx text) => text.of(lang);

  // step 1
  await expectEndReachable(tester, 'step 1');
  await expectNextShowsFirstError(
    tester,
    t(Txt.fullName),
    t(Txt.nameRequired),
    'step 1',
  );
  Finder field(Tx label) => find.widgetWithText(TextFormField, t(label));
  await tester.enterText(field(Txt.fullName), 'Siti Aminah');
  await tester.enterText(field(Txt.heightCm), '160');
  await tester.enterText(field(Txt.weightKg), '55');
  // close the keyboard first, as a user would
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.byIcon(Icons.cake_outlined));
  await tester.pumpAndSettle();
  await pickDob(tester, lang);
  await tap(tester, find.text(t(Txt.female)));
  await tap(tester, nextButton);

  // steps 2, 3 and 4 (the first question of each step)
  const firstQuestion = {2: 'diagnosed', 3: 'frequent_urination', 4: 'family'};
  for (final step in [2, 3, 4]) {
    expect(find.text(t(Txt.stepOf(step))), findsOneWidget);
    await expectEndReachable(tester, 'step $step');
    await expectNextShowsFirstError(
      tester,
      t(questionText(firstQuestion[step]!, Sex.female)),
      t(Txt.chooseAnswer),
      'step $step',
    );
    await answerAllNo(tester, lang);
    await tap(tester, nextButton);
  }

  // the result page: its last item can be reached too
  expect(find.text(t(Txt.resultTitle)), findsOneWidget);
  await tester.drag(
    find.byType(SingleChildScrollView).last,
    const Offset(0, -20000),
  );
  await tester.pumpAndSettle();
  final exit = tester.getRect(find.text(t(Txt.exit)));
  expect(exit.bottom, lessThanOrEqualTo(size.height));
}

void main() {
  tearDown(() => publicLang.value = Lang.bm);

  for (final lang in Lang.values) {
    for (final size in screens) {
      for (final scale in textScales) {
        final name =
            '${lang.name}, ${size.width.toInt()}x'
            '${size.height.toInt()}, text x$scale';
        testWidgets('all steps fit and errors are shown: $name', (
          tester,
        ) async {
          await loadRealFont(tester);
          await checkAllSteps(tester, lang, size, scale);
        });
      }
    }
  }
}
