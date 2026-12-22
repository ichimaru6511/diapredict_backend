// Tests for the bilingual questionnaire (lib/public/public_screening_screen.dart).

import 'dart:io';
import 'dart:ui' show Tristate;

import 'package:diapredict_app/public/language_switch.dart';
import 'package:diapredict_app/public/public_screening_screen.dart';
import 'package:diapredict_app/public/public_strings.dart';
import 'package:diapredict_app/public/screening_answers.dart';
import 'package:diapredict_app/public/screening_rules.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

// Opens the self-check on a tall screen, so most things are visible.
Future<void> openForm(WidgetTester tester) async {
  tester.view.physicalSize = const Size(420, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const MaterialApp(home: PublicScreeningScreen()));
  await tester.pumpAndSettle();
}

Future<void> tapText(WidgetTester tester, String text, {int index = 0}) async {
  final finder = find.text(text).at(index);
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

// Picks 15 January of a year in the calendar picker. It opens on the
// year list (typing is turned off), then shows January of that year.
Future<void> pickDob(WidgetTester tester, int year) async {
  await tester.tap(find.byIcon(Icons.cake_outlined));
  await tester.pumpAndSettle();
  expect(find.byIcon(Icons.edit_outlined), findsNothing); // no typing
  final yearText = find.text('$year');
  await tester.scrollUntilVisible(yearText, 100,
      scrollable: find.descendant(
          of: find.byType(YearPicker), matching: find.byType(Scrollable)));
  await tester.tap(yearText);
  await tester.pumpAndSettle();
  await tester.tap(find.text('15'));
  await tester.tap(find.text(publicLang.value == Lang.bm ? 'Pilih' : 'OK'));
  await tester.pumpAndSettle();
}

// Fills step 1 in BM.
Future<void> fillStep1(WidgetTester tester,
    {int birthYear = 1990, String sex = 'Perempuan'}) async {
  await tester.enterText(
      find.widgetWithText(TextFormField, 'Nama penuh'), 'Siti Aminah');
  await tester.enterText(
      find.widgetWithText(TextFormField, 'Tinggi (cm)'), '160');
  await tester.enterText(
      find.widgetWithText(TextFormField, 'Berat (kg)'), '55');
  await pickDob(tester, birthYear);
  await tapText(tester, sex);
}

// True when the first button with this text is marked as selected
// for screen readers.
bool isSelected(WidgetTester tester, String text) {
  final node = tester.getSemantics(find.text(text).first);
  return node.getSemanticsData().flagsCollection.isSelected == Tristate.isTrue;
}

// Loads the real Roboto font from the Flutter SDK, so text widths are
// like on a phone (the default test font draws every letter as a square).
Future<void> loadRealFont(WidgetTester tester) async {
  var dir = File(Platform.resolvedExecutable).parent;
  while (!Directory('${dir.path}/material_fonts').existsSync()) {
    if (dir.parent.path == dir.path) fail('Roboto font not found in the SDK');
    dir = dir.parent;
  }
  final fonts = '${dir.path}/material_fonts';
  await tester.runAsync(() async {
    final loader = FontLoader('Roboto');
    for (final file in ['roboto-regular.ttf', 'roboto-medium.ttf',
        'roboto-bold.ttf']) {
      final bytes = File('$fonts/$file').readAsBytesSync();
      loader.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    await loader.load();
  });
}

// Answers every question on the current step with "Tidak" (No).
Future<void> answerAllNo(WidgetTester tester) async {
  final count = find.text('Tidak').evaluate().length;
  for (var i = 0; i < count; i++) {
    await tapText(tester, 'Tidak', index: i);
  }
}

void main() {
  setUp(() => publicLang.value = Lang.bm); // default language

  test('women see 18 questions, men see 15', () {
    final women = allQuestions.where((q) => appliesTo(q, Sex.female));
    final men = allQuestions.where((q) => appliesTo(q, Sex.male));
    expect(women.length, 18);
    expect(men.length, 15);
    expect(men.map((q) => q.id), isNot(contains('pcos')));
    expect(men.map((q) => q.id), isNot(contains('gdm')));
    expect(men.map((q) => q.id), isNot(contains('big_baby')));
  });

  test('Q1 has the pregnancy wording for women only', () {
    expect(questionText(diagnosedId, Sex.female).en, contains('pregnancy'));
    expect(questionText(diagnosedId, Sex.female).bm, contains('mengandung'));
    expect(questionText(diagnosedId, Sex.male).en,
        isNot(contains('pregnancy')));
    expect(questionText(diagnosedId, Sex.male).bm,
        isNot(contains('mengandung')));
  });

  test('every text has a non-empty BM and EN version', () {
    for (final t in Txt.all) {
      expect(t.bm.trim(), isNotEmpty, reason: t.en);
      expect(t.en.trim(), isNotEmpty, reason: t.bm);
    }
  });

  testWidgets('men do not see the women-only question in step 2',
      (tester) async {
    await openForm(tester);
    await fillStep1(tester, sex: 'Lelaki');
    await tapText(tester, 'Seterusnya');
    expect(find.text('Langkah 2 daripada 4'), findsOneWidget);
    expect(find.text('Tidak'), findsNWidgets(2)); // Q1 and Q2 only
    expect(find.textContaining('mengandung'), findsNothing);
  });

  testWidgets('starts in BM; switching keeps step, answers and typed text',
      (tester) async {
    await openForm(tester);
    expect(find.text('Langkah 1 daripada 4'), findsOneWidget);

    await fillStep1(tester);
    // switch to EN on step 1: name, height and date of birth stay
    await tapText(tester, 'EN');
    expect(find.text('Step 1 of 4'), findsOneWidget);
    expect(find.text('Siti Aminah'), findsOneWidget);
    expect(find.text('160'), findsOneWidget);
    expect(find.text('15/01/1990'), findsOneWidget);
    expect(find.textContaining('Age: '), findsOneWidget);

    // back to BM, go to step 2 and answer Q1 (women's wording)
    await tapText(tester, 'BM');
    await tapText(tester, 'Seterusnya');
    expect(find.textContaining('Selain semasa mengandung'), findsOneWidget);
    await tapText(tester, 'Tidak', index: 0);

    // switch on step 2: the step and the answer stay
    await tapText(tester, 'EN');
    expect(find.text('Step 2 of 4'), findsOneWidget);
    expect(isSelected(tester, 'No'), isTrue); // Q1 still selected
    await tapText(tester, 'BM');
    expect(find.text('Langkah 2 daripada 4'), findsOneWidget);
    expect(isSelected(tester, 'Tidak'), isTrue);

    // back to step 1: everything typed is still there
    await tapText(tester, 'Kembali');
    expect(find.text('Siti Aminah'), findsOneWidget);
    expect(find.text('160'), findsOneWidget);
    expect(find.text('15/01/1990'), findsOneWidget);
  });

  testWidgets('an error on screen changes language', (tester) async {
    await openForm(tester);
    await tapText(tester, 'Seterusnya');
    expect(find.text('Sila pilih tarikh lahir'), findsOneWidget);
    expect(find.text('Sila pilih jantina'), findsOneWidget);
    expect(find.text('Masukkan nilai antara 100 hingga 250'), findsOneWidget);

    await tapText(tester, 'EN');
    expect(find.text('Please select your date of birth'), findsOneWidget);
    expect(find.text('Please select your sex'), findsOneWidget);
    expect(find.text('Enter a value from 100 to 250'), findsOneWidget);
    expect(find.text('Sila pilih tarikh lahir'), findsNothing);
  });

  testWidgets('Next is blocked when a question is unanswered', (tester) async {
    await openForm(tester);
    await fillStep1(tester);
    await tapText(tester, 'Seterusnya');
    await tapText(tester, 'Tidak', index: 0); // only Q1 answered
    await tapText(tester, 'Seterusnya');
    expect(find.text('Langkah 2 daripada 4'), findsOneWidget);
    expect(find.text('Sila pilih satu jawapan'), findsNWidgets(2));
  });

  testWidgets('Q1 Yes goes straight to the result after step 2',
      (tester) async {
    await openForm(tester);
    await fillStep1(tester);
    await tapText(tester, 'Seterusnya');
    await answerAllNo(tester);
    await tapText(tester, 'Ya', index: 0); // Q1 = Yes
    expect(find.text('Lihat keputusan'), findsOneWidget);
    await tapText(tester, 'Lihat keputusan');
    expect(find.text('Keputusan Saringan'), findsOneWidget);
    expect(find.text('Sila teruskan rawatan susulan di klinik'),
        findsOneWidget);

    // back returns to step 2 with the answers kept
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Langkah 2 daripada 4'), findsOneWidget);
  });

  testWidgets('under 18 goes straight to the result after step 1',
      (tester) async {
    await openForm(tester);
    await fillStep1(tester, birthYear: 2015);
    await tapText(tester, 'Lihat keputusan');
    expect(find.text('Saringan kendiri ini untuk orang dewasa'),
        findsOneWidget);
  });

  // The three standard answers sit in one row at normal text size,
  // and stack when the text is large.
  for (final width in [320.0, 360.0]) {
    testWidgets('standard answers in one row at $width px, BM and EN',
        (tester) async {
      await loadRealFont(tester);
      tester.view.physicalSize = Size(width, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
        theme: ThemeData(fontFamily: 'Roboto'),
        home: const PublicScreeningScreen(),
      ));
      await tester.pumpAndSettle();
      await fillStep1(tester);
      await tapText(tester, 'Seterusnya');

      // all three buttons of Q1 have the same vertical position
      void expectOneRow(List<String> labels) {
        final y = labels.map((l) => tester.getCenter(find.text(l).first).dy);
        expect(y.toSet().length, 1, reason: '$labels at $width px');
      }

      expectOneRow(['Ya', 'Tidak', 'Tidak pasti']);
      await tapText(tester, 'EN');
      expectOneRow(['Yes', 'No', 'Not sure']);

      // selected: no check icon, but marked as selected
      await tapText(tester, 'Not sure', index: 0);
      expect(isSelected(tester, 'Not sure'), isTrue);
      expect(isSelected(tester, 'Yes'), isFalse);
      // the 4-answer question (GDM) stays stacked with the check icon
      expect(find.byIcon(Icons.check), findsNothing);
      await tapText(tester, 'Never been pregnant');
      expect(find.byIcon(Icons.check), findsOneWidget);
      expect(
          tester.getCenter(find.text('Never been pregnant')).dy,
          greaterThan(tester.getCenter(find.text('Not sure').last).dy));
    });
  }

  testWidgets('standard answers stack with large text (2x)', (tester) async {
    await loadRealFont(tester);
    tester.view.physicalSize = const Size(320, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(fontFamily: 'Roboto'),
      home: const PublicScreeningScreen(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: const TextScaler.linear(2)),
        child: child!,
      ),
    ));
    await tester.pumpAndSettle();
    await fillStep1(tester);
    await tapText(tester, 'Seterusnya');
    expect(tester.getCenter(find.text('Tidak').first).dy,
        greaterThan(tester.getCenter(find.text('Ya').first).dy));
  });

  // ---------- Bottom bar: "Lihat keputusan" on one line ----------

  // True when the text is drawn on one line (its laid-out width is at
  // least the width it needs on a single line).
  bool isOneLine(WidgetTester tester, String text) {
    final p = tester.renderObject<RenderParagraph>(find.text(text));
    return p.getMaxIntrinsicWidth(double.infinity) <= p.size.width + 0.5;
  }

  for (final width in [320.0, 360.0]) {
    testWidgets('"Lihat keputusan" stays on one line at $width px, BM and EN',
        (tester) async {
      await loadRealFont(tester);
      tester.view.physicalSize = Size(width, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      // same button text size and weight as the app theme
      const buttonText = TextStyle(
          fontFamily: 'Roboto', fontSize: 16, fontWeight: FontWeight.w600);
      await tester.pumpWidget(MaterialApp(
        theme: ThemeData(
          fontFamily: 'Roboto',
          filledButtonTheme: FilledButtonThemeData(
              style: FilledButton.styleFrom(
                  minimumSize: const Size(64, 52), textStyle: buttonText)),
          outlinedButtonTheme: OutlinedButtonThemeData(
              style: OutlinedButton.styleFrom(
                  minimumSize: const Size(64, 52), textStyle: buttonText)),
        ),
        home: const PublicScreeningScreen(),
      ));
      await tester.pumpAndSettle();
      await fillStep1(tester);
      await tapText(tester, 'Seterusnya');
      await tapText(tester, 'Ya', index: 0); // Q1 Yes: result is next
      expect(find.text('Kembali'), findsOneWidget);
      expect(isOneLine(tester, 'Lihat keputusan'), isTrue);
      expect(isOneLine(tester, 'Kembali'), isTrue);

      await tapText(tester, 'EN');
      expect(isOneLine(tester, 'See my result'), isTrue);
      expect(isOneLine(tester, 'Back'), isTrue);
    });
  }

  // ---------- Errors are updated once the user fixes a field ----------

  testWidgets('no errors before Next; a fixed field loses its error at once',
      (tester) async {
    await openForm(tester);
    final name = find.widgetWithText(TextFormField, 'Nama penuh');
    final height = find.widgetWithText(TextFormField, 'Tinggi (cm)');
    const heightError = 'Masukkan nilai antara 100 hingga 250';

    // a wrong value before Next shows no error yet
    await tester.enterText(height, '5');
    await tester.pump();
    expect(find.text(heightError), findsNothing);

    await tapText(tester, 'Seterusnya');
    expect(find.text('Sila masukkan nama penuh'), findsOneWidget);
    expect(find.text(heightError), findsOneWidget);
    expect(find.text('Sila pilih jantina'), findsOneWidget);

    // fixing the name removes only the name error
    await tester.enterText(name, 'Siti Aminah');
    await tester.pump();
    expect(find.text('Sila masukkan nama penuh'), findsNothing);
    expect(find.text(heightError), findsOneWidget);

    // the height error follows what is typed
    await tester.enterText(height, '160');
    await tester.pump();
    expect(find.text(heightError), findsNothing);
    await tester.enterText(height, '1600');
    await tester.pump();
    expect(find.text(heightError), findsOneWidget);
    await tester.enterText(height, '160');
    await tester.pump();

    await tapText(tester, 'Perempuan');
    expect(find.text('Sila pilih jantina'), findsNothing);

    // nothing typed or chosen was lost
    expect(find.text('Siti Aminah'), findsOneWidget);
    expect(find.text('160'), findsOneWidget);
    expect(find.byIcon(Icons.check), findsOneWidget); // Perempuan chosen
  });

  testWidgets('a new step starts without errors; answer errors clear on tap',
      (tester) async {
    await openForm(tester);
    await tapText(tester, 'Seterusnya'); // errors on step 1
    await fillStep1(tester);
    await tapText(tester, 'Seterusnya');

    // step 2 starts clean, even after the errors on step 1
    expect(find.text('Langkah 2 daripada 4'), findsOneWidget);
    expect(find.text('Sila pilih satu jawapan'), findsNothing);

    await tapText(tester, 'Seterusnya');
    expect(find.text('Sila pilih satu jawapan'), findsNWidgets(3));
    await tapText(tester, 'Tidak', index: 0);
    expect(find.text('Sila pilih satu jawapan'), findsNWidgets(2));

    // back to step 1: no errors, everything kept
    await tapText(tester, 'Kembali');
    expect(find.text('Sila masukkan nama penuh'), findsNothing);
    expect(find.text('Siti Aminah'), findsOneWidget);
  });

  // ---------- App bar title in the same place on all three pages ----------

  testWidgets('app bar title starts at the same place on form, result and '
      'report', (tester) async {
    tester.view.physicalSize = const Size(360, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // opened from another page, like from the login screen
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => const PublicScreeningScreen())),
          child: const Text('open'),
        ),
      ),
    ));
    await tapText(tester, 'open');
    double titleLeft() =>
        tester.getTopLeft(find.byType(PublicAppBarTitle).last).dx;
    final formLeft = titleLeft();

    await fillStep1(tester);
    await tapText(tester, 'Seterusnya');
    await answerAllNo(tester);
    await tapText(tester, 'Seterusnya');
    await answerAllNo(tester);
    await tapText(tester, 'Seterusnya');
    await answerAllNo(tester);
    await tapText(tester, 'Lihat keputusan');
    expect(find.text('Keputusan Saringan'), findsOneWidget);
    expect(titleLeft(), formLeft);

    await tapText(tester, 'Lihat Laporan Saringan');
    expect(titleLeft(), formLeft);
  });
}
