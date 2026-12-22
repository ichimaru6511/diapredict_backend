// Tests for one self-check session: answers are kept while moving around,
// and a new session starts empty. Also checks the date picker language.

import 'dart:ui' show Tristate;

import 'package:diapredict_app/public/language_switch.dart';
import 'package:diapredict_app/public/public_screening_screen.dart';
import 'package:diapredict_app/public/public_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'public_questionnaire_test.dart' show answerAllNo, pickDob, tapText;

// The app opens the self-check from the login screen. Here a small home
// page with an "open" button plays that part.
Future<void> openFromHome(WidgetTester tester) async {
  tester.view.physicalSize = const Size(420, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    home: Builder(
      builder: (context) => Scaffold(
        body: TextButton(
          onPressed: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => const PublicScreeningScreen())),
          child: const Text('open'),
        ),
      ),
    ),
  ));
  await tapText(tester, 'open');
}

Finder field(String label) => find.widgetWithText(TextFormField, label);

// The answer button with this text inside one question.
Finder answerIn(String id, String text) => find.descendant(
    of: find.byKey(ValueKey(id)), matching: find.text(text));

Future<void> answer(WidgetTester tester, String id, String text) async {
  await tester.ensureVisible(answerIn(id, text));
  await tester.tap(answerIn(id, text));
  await tester.pumpAndSettle();
}

// True when that answer is the chosen one: a wide button shows a check
// icon, a compact one tells screen readers it is selected.
bool chosen(WidgetTester tester, String id, String text) {
  final button = find.ancestor(
      of: answerIn(id, text), matching: find.byType(OutlinedButton));
  final check = find.descendant(of: button, matching: find.byIcon(Icons.check));
  if (check.evaluate().isNotEmpty) return true;
  final node = tester.getSemantics(answerIn(id, text));
  return node.getSemanticsData().flagsCollection.isSelected == Tristate.isTrue;
}

// Fills step 1 in BM, including the optional waist.
Future<void> fillStep1(WidgetTester tester) async {
  await tester.enterText(field('Nama penuh'), 'Siti Aminah');
  await tester.enterText(field('Tinggi (cm)'), '160');
  await tester.enterText(field('Berat (kg)'), '55');
  await tester.enterText(field('Lilitan pinggang (cm)'), '82');
  await pickDob(tester, 1990);
  await tapText(tester, 'Perempuan');
}

void expectStep1Kept(WidgetTester tester) {
  expect(find.text('Siti Aminah'), findsOneWidget);
  expect(find.text('15/01/1990'), findsOneWidget);
  expect(find.text('160'), findsOneWidget);
  expect(find.text('55'), findsOneWidget);
  expect(find.text('82'), findsOneWidget);
  expect(find.byIcon(Icons.check), findsOneWidget); // Female chosen
}

void main() {
  setUp(() => publicLang.value = Lang.bm);
  tearDown(() => publicLang.value = Lang.bm);

  testWidgets('answers are kept across all steps, languages and the result',
      (tester) async {
    await openFromHome(tester);
    await fillStep1(tester);
    await tapText(tester, 'EN');
    expect(find.text('Siti Aminah'), findsOneWidget); // kept in EN
    expect(find.text('15/01/1990'), findsOneWidget);
    await tapText(tester, 'BM');
    await tapText(tester, 'Seterusnya');

    // step 2: a mix of answers
    await answerAllNo(tester);
    await answer(tester, 'prediabetes', 'Tidak pasti');
    await tapText(tester, 'EN');
    expect(chosen(tester, 'prediabetes', 'Not sure'), isTrue);
    await tapText(tester, 'Next');

    // step 3 in EN
    final noCount = find.text('No').evaluate().length;
    for (var i = 0; i < noCount; i++) {
      await tapText(tester, 'No', index: i);
    }
    await answer(tester, 'thirst', 'Yes');
    await tapText(tester, 'BM');
    expect(chosen(tester, 'thirst', 'Ya'), isTrue);
    await tapText(tester, 'Seterusnya');

    // step 4
    await answerAllNo(tester);
    await answer(tester, 'family', 'Ya, jenis 2');
    await tapText(tester, 'Lihat keputusan');
    expect(find.text('Keputusan Saringan'), findsOneWidget);

    // switch language on the result page, then come back
    await tapText(tester, 'EN');
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Step 4 of 4'), findsOneWidget);
    expect(chosen(tester, 'family', 'Yes, type 2'), isTrue);
    expect(chosen(tester, 'inactive', 'No'), isTrue);

    // back through every step: everything is still there
    await tapText(tester, 'Back');
    expect(chosen(tester, 'thirst', 'Yes'), isTrue);
    expect(chosen(tester, 'hunger', 'No'), isTrue);
    await tapText(tester, 'Back');
    expect(chosen(tester, 'prediabetes', 'Not sure'), isTrue);
    expect(chosen(tester, 'diagnosed', 'No'), isTrue);
    await tapText(tester, 'Back');
    await tapText(tester, 'BM');
    expectStep1Kept(tester);

    // and forward again to the result, still with the same answers
    await tapText(tester, 'Seterusnya');
    await tapText(tester, 'Seterusnya');
    await tapText(tester, 'Seterusnya');
    await tapText(tester, 'Lihat keputusan');
    expect(find.text('Dahaga berlebihan'), findsOneWidget); // thirst chip
  });

  testWidgets('a new session is empty after "Keluar" on the result page',
      (tester) async {
    await openFromHome(tester);
    await fillStep1(tester);
    await tapText(tester, 'Seterusnya');
    await answerAllNo(tester);
    await tapText(tester, 'Seterusnya');
    await answerAllNo(tester);
    await tapText(tester, 'Seterusnya');
    await answerAllNo(tester);
    await tapText(tester, 'Lihat keputusan');
    await tapText(tester, 'Keluar');
    expect(find.byType(PublicScreeningScreen), findsNothing);

    await tapText(tester, 'open');
    expect(find.text('Langkah 1 daripada 4'), findsOneWidget);
    expect(find.text('Siti Aminah'), findsNothing);
    expect(find.text('15/01/1990'), findsNothing);
    expect(find.text('160'), findsNothing);
    expect(find.text('82'), findsNothing);
    expect(find.byIcon(Icons.check), findsNothing); // no sex chosen
    // nothing filled in, so Next stays on step 1
    await tapText(tester, 'Seterusnya');
    expect(find.text('Langkah 1 daripada 4'), findsOneWidget);
  });

  testWidgets('a new session is empty after leaving step 1 with Back',
      (tester) async {
    await openFromHome(tester);
    await fillStep1(tester);
    // the phone's back button on step 1 leaves the self-check
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(PublicScreeningScreen), findsNothing);

    await tapText(tester, 'open');
    expect(find.text('Siti Aminah'), findsNothing);
    expect(find.text('15/01/1990'), findsNothing);
    expect(find.text('160'), findsNothing);
    expect(find.byIcon(Icons.check), findsNothing);
  });

  testWidgets('back button on later steps goes to the previous step',
      (tester) async {
    await openFromHome(tester);
    await fillStep1(tester);
    await tapText(tester, 'Seterusnya');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Langkah 1 daripada 4'), findsOneWidget);
    expectStep1Kept(tester);
  });

  // ---------- Date picker language ----------

  Future<void> openPickerOn1998(WidgetTester tester) async {
    await openFromHome(tester);
    await tester.tap(find.byIcon(Icons.cake_outlined));
    await tester.pumpAndSettle();
    final year = find.text('1998');
    await tester.scrollUntilVisible(year, 100,
        scrollable: find.descendant(
            of: find.byType(YearPicker), matching: find.byType(Scrollable)));
    await tester.tap(year);
    await tester.pumpAndSettle();
    await tester.tap(find.text('15'));
    await tester.pumpAndSettle();
  }

  testWidgets('date picker month and day names are in BM', (tester) async {
    await openPickerOn1998(tester);
    expect(find.text('Januari 1998'), findsOneWidget);
    expect(find.text('January 1998'), findsNothing);
    expect(find.text('Pilih tarikh lahir'), findsOneWidget);
    expect(find.text('Batal'), findsOneWidget);
    await tapText(tester, 'Pilih');
    expect(find.text('15/01/1998'), findsOneWidget);
  });

  testWidgets('date picker is in British English in EN', (tester) async {
    publicLang.value = Lang.en;
    await openPickerOn1998(tester);
    expect(find.text('January 1998'), findsOneWidget);
    expect(find.text('Thu 15 Jan'), findsOneWidget); // day before month
    await tapText(tester, 'OK');
    expect(find.text('15/01/1998'), findsOneWidget);
  });
}
