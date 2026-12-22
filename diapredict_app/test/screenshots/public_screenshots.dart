// Screenshots of every public self-check screen, for the thesis.
//
// Run from diapredict_app/:
//   flutter test test/screenshots/public_screenshots.dart
// Images are written to docs/screenshots/public/.
//
// The file name does not end in _test.dart, so normal test runs skip it.
// It renders the real app widgets with the app's real theme and fonts:
//  * Inter and Nunito are downloaded by google_fonts, as in the app
//    (this needs internet; the script stops if a font cannot be loaded)
//  * Material Icons are loaded from the Flutter SDK
// All data is invented ("Aina Contoh", "Adam Contoh").

import 'dart:io';
import 'dart:ui' as ui;

import 'package:diapredict_app/public/language_switch.dart';
import 'package:diapredict_app/public/public_screening_screen.dart';
import 'package:diapredict_app/public/public_strings.dart';
import 'package:diapredict_app/public/screening_rules.dart';
import 'package:diapredict_app/screens/landing_screen.dart';
import 'package:diapredict_app/screens/login_screen.dart';
import 'package:diapredict_app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
// ignore: depend_on_referenced_packages
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

const double width = 360;
const double shortHeight = 800;
const double pixelRatio = 3;
final outDir = Directory('docs/screenshots/public');
final shotKey = GlobalKey();

// The same theme as main.dart (DiaPredictApp).
ThemeData appTheme() => AppTheme.dark.copyWith(
      textTheme: GoogleFonts.nunitoTextTheme(AppTheme.dark.textTheme),
    );

// google_fonts keeps a copy of each downloaded font. In a test there is
// no app folder, so give it a temporary one.
class _TempPaths extends PathProviderPlatform {
  final String path;
  _TempPaths(this.path);

  @override
  Future<String?> getApplicationSupportPath() async => path;
}

// Material Icons from the Flutter SDK (the app bundles the same font).
Future<void> loadIconFont() async {
  var dir = File(Platform.resolvedExecutable).parent;
  while (!Directory('${dir.path}/material_fonts').existsSync()) {
    if (dir.parent.path == dir.path) {
      throw StateError('Material Icons font not found in the Flutter SDK');
    }
    dir = dir.parent;
  }
  final fonts = '${dir.path}/material_fonts';
  Future<void> load(String family, List<String> files) async {
    final loader = FontLoader(family);
    for (final f in files) {
      loader.addFont(Future.value(
          ByteData.sublistView(File('$fonts/$f').readAsBytesSync())));
    }
    await loader.load();
  }

  await load('MaterialIcons', ['materialicons-regular.otf']);
  // Roboto is the phone's system font, used only if a character is
  // missing from Inter or Nunito.
  await load('Roboto',
      ['roboto-regular.ttf', 'roboto-medium.ttf', 'roboto-bold.ttf']);
}

// Loads all fonts before anything is drawn. This must run on the real
// clock (runAsync): inside the test's fake clock a download never ends.
// Building the theme asks google_fonts for every Inter and Nunito style
// the app uses. If a font cannot be downloaded, this throws and we stop.
bool _fontsLoaded = false;
Future<void> loadFonts(WidgetTester tester) async {
  if (_fontsLoaded) return;
  await tester.runAsync(() async {
    await loadIconFont();
    appTheme();
    await GoogleFonts.pendingFonts()
        .timeout(const Duration(seconds: 90));
  });
  _fontsLoaded = true;
}

// Lets images load for real, then redraws.
Future<void> settle(WidgetTester tester) async {
  await tester.pumpAndSettle();
  await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)));
  await tester.pumpAndSettle();
}

void setViewHeight(WidgetTester tester, double height) {
  tester.view.devicePixelRatio = pixelRatio;
  tester.view.physicalSize = Size(width * pixelRatio, height * pixelRatio);
}

// How much more the visible page could scroll (0 if it all fits).
double scrollLeft(WidgetTester tester) {
  final scrollables = find.byType(Scrollable).hitTestable();
  if (scrollables.evaluate().isEmpty) return 0;
  final state = tester.state<ScrollableState>(scrollables.first);
  return state.position.maxScrollExtent;
}

// Saves the screen as a PNG. Long pages are made taller until nothing
// needs scrolling, so the whole page and the bottom buttons are shown.
Future<void> shoot(WidgetTester tester, String name,
    {bool fullPage = true}) async {
  // close the keyboard focus, like a user who has finished typing
  FocusManager.instance.primaryFocus?.unfocus();
  await settle(tester);
  var height = shortHeight;
  if (fullPage) {
    for (var i = 0; i < 5 && scrollLeft(tester) > 0; i++) {
      height += scrollLeft(tester);
      setViewHeight(tester, height);
      await settle(tester);
    }
  }
  await tester.runAsync(() async {
    final boundary = shotKey.currentContext!.findRenderObject()!
        as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: pixelRatio);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    await File('${outDir.path}/$name.png')
        .writeAsBytes(png!.buffer.asUint8List());
    image.dispose();
  });
  // back to a normal phone height for the next steps
  setViewHeight(tester, shortHeight);
  await settle(tester);
}

Future<void> openApp(WidgetTester tester, Widget home) async {
  await loadFonts(tester);
  publicLang.value = Lang.bm;
  setViewHeight(tester, shortHeight);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: appTheme(),
    home: home,
    // the RepaintBoundary includes dialogs such as the date picker
    builder: (context, child) =>
        RepaintBoundary(key: shotKey, child: child),
  ));
  await settle(tester);
}

// The landing page (the app's first page when nobody is logged in),
// with the logo loaded before the first picture.
Future<void> openLanding(WidgetTester tester) async {
  await openApp(tester, const LandingScreen());
  await tester.runAsync(() => precacheImage(
      const AssetImage('assets/images/logo.png'),
      tester.element(find.byType(LandingScreen))));
  await settle(tester);
}

// ---------- Acting like a user ----------

Future<void> tapFinder(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await settle(tester);
}

Future<void> tapText(WidgetTester tester, String text) =>
    tapFinder(tester, find.text(text).first);

// Opens the self-check like a user: from the green card on the landing
// page. So the form has the same back arrow as in the real app.
Future<void> openForm(WidgetTester tester) async {
  await openLanding(tester);
  await tapText(tester, 'Saringan Kendiri Awam');
  expect(find.byType(PublicScreeningScreen), findsOneWidget);
}

Future<void> typeInto(WidgetTester tester, String label, String text) async {
  final field = find.widgetWithText(TextFormField, label);
  await tester.ensureVisible(field);
  await tester.enterText(field, text);
  await settle(tester);
}

// Opens the calendar, picks the year, then 15 January of that year.
Future<void> pickDob(WidgetTester tester, int year,
    {String? screenshot}) async {
  await tapFinder(tester, find.byIcon(Icons.cake_outlined));
  final yearText = find.text('$year');
  await tester.scrollUntilVisible(yearText, 100,
      scrollable: find.descendant(
          of: find.byType(YearPicker), matching: find.byType(Scrollable)));
  await tapFinder(tester, yearText);
  await tapFinder(tester, find.text('15'));
  if (screenshot != null) await shoot(tester, screenshot, fullPage: false);
  await tapText(tester, publicLang.value == Lang.bm ? 'Pilih' : 'OK');
}

// Step 1 in BM.
Future<void> fillStep1(
  WidgetTester tester, {
  required String name,
  required bool female,
  required int birthYear,
  required String height,
  required String weight,
  String? waist,
  String? pickerShot,
}) async {
  await typeInto(tester, 'Nama penuh', name);
  await pickDob(tester, birthYear, screenshot: pickerShot);
  await tapText(tester, female ? 'Perempuan' : 'Lelaki');
  await typeInto(tester, 'Tinggi (cm)', height);
  await typeInto(tester, 'Berat (kg)', weight);
  if (waist != null) await typeInto(tester, 'Lilitan pinggang (cm)', waist);
}

// Answers every question of a step: "Tidak" unless given in [answers].
Future<void> answerStep(WidgetTester tester, List<Question> questions,
    {required bool female, Map<String, String> answers = const {}}) async {
  for (final q in questions) {
    if (q.womenOnly && !female) continue;
    final label = answers[q.id] ?? 'Tidak';
    await tapFinder(
        tester,
        find.descendant(
            of: find.byKey(ValueKey(q.id)), matching: find.text(label)));
  }
}

Future<void> next(WidgetTester tester) async {
  final label =
      find.text('Lihat keputusan').evaluate().isNotEmpty ? 'Lihat keputusan' : 'Seterusnya';
  await tapText(tester, label);
}

// The woman of image 04: Aina, 28 years old, 160 cm, 70 kg, waist 84.
Future<void> aina(WidgetTester tester, {String? pickerShot}) => fillStep1(
      tester,
      name: 'Aina Contoh',
      female: true,
      birthYear: 1998, // 15 Jan 1998: 28 years old in December 2026
      height: '160',
      weight: '70',
      waist: '84',
      pickerShot: pickerShot,
    );

// Aina through all 4 steps with the given answers, to the result page.
Future<void> ainaToResult(WidgetTester tester,
    {Map<String, String> answers = const {}}) async {
  await aina(tester);
  await next(tester);
  for (final step in [historyQuestions, symptomQuestions, riskFactorQuestions]) {
    await answerStep(tester, step, female: true, answers: answers);
    await next(tester);
  }
}

const meetsCriteriaAnswers = {'family': 'Ya, jenis 2', 'inactive': 'Ya'};

void main() {
  setUpAll(() async {
    // real internet for google_fonts (tests block it by default)
    HttpOverrides.global = null;
    final cache = Directory.systemTemp.createTempSync('diapredict_fonts');
    PathProviderPlatform.instance = _TempPaths(cache.path);
    outDir.createSync(recursive: true);
  });

  testWidgets('01 landing page, 19 staff login', (tester) async {
    await openLanding(tester);
    await shoot(tester, '01_landing');
    await tapText(tester, 'Kakitangan Kesihatan');
    expect(find.byType(LoginScreen), findsOneWidget);
    await shoot(tester, '19_staff_login');
  });

  testWidgets('02-03 empty form and errors', (tester) async {
    await openForm(tester);
    await shoot(tester, '02_step1_empty');

    await next(tester);
    await shoot(tester, '03_step1_errors');
  });

  // a fresh form, so no error messages from image 03 are left over
  testWidgets('04-08 form steps, 10, 16, 18', (tester) async {
    await openForm(tester);
    await aina(tester, pickerShot: '05_date_picker');
    await shoot(tester, '04_step1_filled');

    await next(tester);
    await answerStep(tester, historyQuestions, female: true);
    await shoot(tester, '06_step2_history');

    await next(tester);
    await answerStep(tester, symptomQuestions, female: true);
    await shoot(tester, '07_step3_symptoms');

    await next(tester);
    await answerStep(tester, riskFactorQuestions,
        female: true, answers: meetsCriteriaAnswers);
    await shoot(tester, '08_step4_risk_factors');

    await next(tester);
    await shoot(tester, '10_result_meets_criteria');

    await tapText(tester, 'Lihat Laporan Saringan');
    await shoot(tester, '16_report');

    // 18: the same result in English
    await tester.pageBack();
    await settle(tester);
    await tapText(tester, 'EN');
    await shoot(tester, '18_result_english');
  });

  testWidgets('09 result: symptoms', (tester) async {
    await openForm(tester);
    await ainaToResult(tester, answers: {'thirst': 'Ya'});
    await shoot(tester, '09_result_symptoms');
  });

  testWidgets('11 result: age only', (tester) async {
    await openForm(tester);
    await fillStep1(tester,
        name: 'Adam Contoh',
        female: false,
        birthYear: 1981, // 45 years old
        height: '170',
        weight: '65', // BMI 22.5
        waist: '85'); // below 90 cm
    await next(tester);
    for (final step in [historyQuestions, symptomQuestions, riskFactorQuestions]) {
      await answerStep(tester, step, female: false);
      await next(tester);
    }
    await shoot(tester, '11_result_age_only');
  });

  testWidgets('12 result: no criteria', (tester) async {
    await openForm(tester);
    await ainaToResult(tester);
    await shoot(tester, '12_result_no_criteria');
  });

  testWidgets('13 result: incomplete', (tester) async {
    await openForm(tester);
    await ainaToResult(tester, answers: {'family': 'Tidak pasti'});
    await shoot(tester, '13_result_incomplete');
  });

  testWidgets('14 result: already diagnosed', (tester) async {
    await openForm(tester);
    await aina(tester);
    await next(tester);
    await answerStep(tester, historyQuestions,
        female: true, answers: {diagnosedId: 'Ya'});
    await next(tester); // straight to the result
    await shoot(tester, '14_result_already_diagnosed');
  });

  testWidgets('15 result: under 18', (tester) async {
    await openForm(tester);
    await fillStep1(tester,
        name: 'Adam Contoh',
        female: false,
        birthYear: 2012, // 14 years old
        height: '165',
        weight: '50');
    await next(tester); // straight to the result
    await shoot(tester, '15_result_under_18');
  });

  testWidgets('17 step 1 in English', (tester) async {
    await openForm(tester);
    await aina(tester);
    await tapText(tester, 'EN');
    await shoot(tester, '17_step1_english');
  });
}
