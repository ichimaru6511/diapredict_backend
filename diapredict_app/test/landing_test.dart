// Tests for the landing page (lib/screens/landing_screen.dart) and how it
// connects to the self-check, the login page and AuthGate (main.dart).

import 'package:diapredict_app/main.dart' show AuthGate;
import 'package:diapredict_app/public/language_switch.dart';
import 'package:diapredict_app/public/public_screening_screen.dart';
import 'package:diapredict_app/public/public_strings.dart';
import 'package:diapredict_app/screens/landing_screen.dart';
import 'package:diapredict_app/screens/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'public_questionnaire_test.dart' show fillStep1, loadRealFont, tapText;

// Shows the landing page at one screen size and text size.
Future<void> openLanding(
  WidgetTester tester, {
  Size size = const Size(420, 2400),
  double scale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: const LandingScreen(),
    ),
  );
  await tester.pumpAndSettle();
}

// Supabase needs somewhere to keep a login code. Nothing is stored here.
class _MemoryStorage extends GotrueAsyncStorage {
  final Map<String, String> _items = {};
  @override
  Future<String?> getItem({required String key}) async => _items[key];
  @override
  Future<void> setItem({required String key, required String value}) async =>
      _items[key] = value;
  @override
  Future<void> removeItem({required String key}) async => _items.remove(key);
}

void main() {
  setUp(() => publicLang.value = Lang.bm);
  tearDown(() => publicLang.value = Lang.bm);

  testWidgets('shows both cards in BM by default', (tester) async {
    await openLanding(tester);
    expect(find.text('DiaPredict'), findsOneWidget);
    expect(find.text('Diabetes Screening Support'), findsOneWidget);
    expect(find.text('Saringan Kendiri Awam'), findsOneWidget);
    expect(find.text('Tanpa akaun. Jawapan tidak disimpan.'), findsOneWidget);
    expect(find.text('Kakitangan Kesihatan'), findsOneWidget);
    expect(find.text('Log masuk untuk jururawat dan doktor.'), findsOneWidget);
    expect(
      find.text('Sokongan saringan sahaja, bukan diagnosis.'),
      findsOneWidget,
    );
  });

  testWidgets('language switch changes the text, and the self-check follows', (
    tester,
  ) async {
    await openLanding(tester);
    await tapText(tester, 'EN');
    expect(find.text('Public Self-Screening'), findsOneWidget);
    expect(
      find.text('No account needed. Answers are not saved.'),
      findsOneWidget,
    );
    expect(find.text('Healthcare Professionals'), findsOneWidget);
    expect(find.text('Login for nurses and doctors.'), findsOneWidget);
    expect(
      find.text('Screening support only, not a diagnosis.'),
      findsOneWidget,
    );
    expect(find.text('Diabetes Screening Support'), findsOneWidget); // same
    expect(find.text('Saringan Kendiri Awam'), findsNothing);

    // the self-check opens in the chosen language
    await tapText(tester, 'Public Self-Screening');
    expect(find.text('Step 1 of 4'), findsOneWidget);

    // and back to BM
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tapText(tester, 'BM');
    expect(find.text('Saringan Kendiri Awam'), findsOneWidget);
  });

  testWidgets('green card opens the self-check; Back returns here', (
    tester,
  ) async {
    await openLanding(tester);
    await tapText(tester, 'Saringan Kendiri Awam');
    expect(find.byType(PublicScreeningScreen), findsOneWidget);
    expect(find.text('Langkah 1 daripada 4'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(LandingScreen), findsOneWidget);
    expect(find.byType(PublicScreeningScreen), findsNothing);
  });

  testWidgets('white card opens the login page; its back arrow returns here', (
    tester,
  ) async {
    await loadRealFont(tester);
    await openLanding(tester);
    await tapText(tester, 'Kakitangan Kesihatan');
    expect(find.byType(LoginScreen), findsOneWidget);
    // the login page: new tagline, no self-check button
    expect(find.text('Diabetes Screening Support'), findsOneWidget);
    expect(find.text('Saringan kendiri awam (tanpa akaun)'), findsNothing);
    expect(find.text('Public self-check (no account)'), findsNothing);
    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Forgot password?'), findsOneWidget);
    expect(find.text('Register'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(LandingScreen), findsOneWidget);
    expect(find.byType(LoginScreen), findsNothing);
  });

  testWidgets('"Keluar" returns to the landing page; the next form is empty', (
    tester,
  ) async {
    await openLanding(tester);
    await tapText(tester, 'Saringan Kendiri Awam');
    await fillStep1(tester, birthYear: 2015); // under 18: result after step 1
    await tapText(tester, 'Lihat keputusan');
    await tapText(tester, 'Keluar');
    expect(find.byType(LandingScreen), findsOneWidget);
    expect(find.byType(PublicScreeningScreen), findsNothing);

    await tapText(tester, 'Saringan Kendiri Awam');
    expect(find.text('Langkah 1 daripada 4'), findsOneWidget);
    expect(find.text('Siti Aminah'), findsNothing);
    expect(find.text('15/01/2015'), findsNothing);
    expect(find.text('160'), findsNothing);
    expect(find.byIcon(Icons.check), findsNothing);
  });

  testWidgets('phone Back on step 1 returns here; the next form is empty', (
    tester,
  ) async {
    await openLanding(tester);
    await tapText(tester, 'Saringan Kendiri Awam');
    await fillStep1(tester);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(LandingScreen), findsOneWidget);

    await tapText(tester, 'Saringan Kendiri Awam');
    expect(find.text('Siti Aminah'), findsNothing);
    expect(find.text('15/01/1990'), findsNothing);
  });

  // No overflow on small phones with large text (an overflow fails the
  // test). The real Roboto font is used, so text widths are realistic.
  for (final lang in Lang.values) {
    for (final size in const [Size(320, 568), Size(360, 640)]) {
      for (final scale in const [1.0, 2.0]) {
        testWidgets(
          'no overflow: ${lang.name}, ${size.width.toInt()} px, x$scale',
          (tester) async {
            await loadRealFont(tester);
            publicLang.value = lang;
            await openLanding(tester, size: size, scale: scale);
            expect(tester.takeException(), isNull);
            // the bottom text can be reached by scrolling
            final footer = find.text(LandingScreen.footer.of(lang));
            await tester.scrollUntilVisible(footer, 100);
            expect(
              tester.getRect(footer).bottom,
              lessThanOrEqualTo(size.height),
            );

            // the login page too, and its last item can be reached
            await tapText(tester, LandingScreen.staffTitle.of(lang));
            expect(tester.takeException(), isNull);
            final register = find.text('Register');
            await tester.scrollUntilVisible(
              register,
              100,
              scrollable: find
                  .descendant(
                    of: find.byType(LoginScreen),
                    matching: find.byType(Scrollable),
                  )
                  .first, // the page itself (text fields have their own),
            );
            expect(tester.takeException(), isNull);
            expect(
              tester.getRect(register).bottom,
              lessThanOrEqualTo(size.height),
            );
          },
        );
      }
    }
  }

  // ---------- AuthGate (main.dart) without a real Supabase server ----------
  //
  // Supabase is started with an address where nothing runs and with
  // nothing stored, so nobody is logged in. Logging in, the role menus and
  // logging out need the real server and are checked on the emulator.
  group('AuthGate, nobody logged in', () {
    setUpAll(() async {
      await Supabase.initialize(
        url: 'http://127.0.0.1:9',
        publishableKey: 'test-key',
        authOptions: FlutterAuthClientOptions(
          localStorage: const EmptyLocalStorage(),
          pkceAsyncStorage: _MemoryStorage(),
          autoRefreshToken: false,
          detectSessionInUri: false,
        ),
      );
    });

    testWidgets('shows the landing page, not the login page', (tester) async {
      tester.view.physicalSize = const Size(420, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const MaterialApp(home: AuthGate()));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
      expect(Supabase.instance.client.auth.currentSession, isNull);
      expect(find.byType(LandingScreen), findsOneWidget);
      expect(find.byType(LoginScreen), findsNothing);

      // from here the staff card opens the login page on top
      await tapText(tester, 'Kakitangan Kesihatan');
      expect(find.byType(LoginScreen), findsOneWidget);
    });
  });
}
