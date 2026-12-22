import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_fonts/google_fonts.dart';

import 'services/supa.dart';
import 'theme/app_theme.dart';
import 'screens/landing_screen.dart';
import 'screens/account_status_screen.dart';
import 'screens/admin/admin_shell.dart';
import 'screens/clinician/clinician_shell.dart';

void main() async {
  // needed before using Supabase
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: supabaseUrl, anonKey: supabaseKey);
  runApp(const DiaPredictApp());
}

class DiaPredictApp extends StatelessWidget {
  const DiaPredictApp({super.key});

  @override
  Widget build(BuildContext context) {
        return MaterialApp(
      title: 'DiaPredict',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark.copyWith(
        textTheme: GoogleFonts.nunitoTextTheme(AppTheme.dark.textTheme),
      ),
      home: const AuthGate(),
    );
  }
}

// Step 1: is anyone signed in?
//   No  -> Landing page (public self-check or staff login)
//   Yes -> ProfileGate checks the user's account status in the pengguna table
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: sb.auth.onAuthStateChange,
      builder: (context, snapshot) {
        if (!snapshot.hasData && sb.auth.currentSession == null) {
          return snapshot.connectionState == ConnectionState.waiting
              ? const _LoadingScreen()
              : const LandingScreen();
        }
        final user = sb.auth.currentSession?.user;
        if (user == null) {
          return const LandingScreen();
        }
        // the key makes a new ProfileGate if a different user signs in
        return ProfileGate(key: ValueKey(user.id), uid: user.id);
      },
    );
  }
}

// Step 2: read the user's row in the pengguna table and route by account status and role.
// Only approved accounts can reach the app; everyone else sees a status screen.
class ProfileGate extends StatefulWidget {
  final String uid;

  const ProfileGate({super.key, required this.uid});

  @override
  State<ProfileGate> createState() => _ProfileGateState();
}

class _ProfileGateState extends State<ProfileGate> {
  late Stream<Map<String, dynamic>?> _profileStream;

  @override
  void initState() {
    super.initState();
    _listen();
  }

  // created once (and again only when retrying), so the stream is not
  // restarted on every rebuild
  void _listen() {
    _profileStream = watchRow('pengguna', 'id_pengguna', widget.uid);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Map<String, dynamic>?>(
      stream: _profileStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          // when signing out, the old listener fails with permission-denied
          // for a moment; that is expected, so just wait for the Login screen
          if (sb.auth.currentUser == null) {
            return const _LoadingScreen();
          }
          debugPrint('ProfileGate error: ${snapshot.error}');
          return AccountStatusScreen(
            status: 'error',
            onRetry: () => setState(_listen),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _LoadingScreen();
        }

        final data = snapshot.data;
        if (data == null) {
          return const AccountStatusScreen(status: 'missing');
        }

        // ignore capital letters and extra spaces (e.g. "Approved ")
        final status =
            (data['status'] ?? 'menunggu').toString().trim().toLowerCase();

        if (status == 'diluluskan') {
          final role =
              (data['peranan'] ?? '').toString().trim().toLowerCase();
          if (role == 'pentadbir') {
            return const AdminShell();
          }
          if (role == 'doktor' || role == 'jururawat') {
            return ClinicianShell(role: role);
          }
          // any other role value is not recognised
          return AccountStatusScreen(status: 'role: $role');
        }
        return AccountStatusScreen(status: status);
      },
    );
  }
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}