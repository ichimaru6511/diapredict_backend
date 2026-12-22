import 'package:flutter/material.dart';

import '../public/language_switch.dart';
import '../public/public_screening_screen.dart';
import '../public/public_strings.dart';
import '../theme/app_theme.dart';
import 'login_screen.dart';

// First page when nobody is logged in (shown by AuthGate in main.dart).
// Two ways in:
//   green card -> public self-check (no account, nothing saved)
//   white card -> login page for nurses, doctors and admins
// The language is the same BM | EN choice as the self-check (BM default).
class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key});

  // Texts of this page in BM and EN
  static const publicTitle = Tx(
    'Saringan Kendiri Awam',
    'Public Self-Screening',
  );
  static const publicText = Tx(
    'Tanpa akaun. Jawapan tidak disimpan.',
    'No account needed. Answers are not saved.',
  );
  static const staffTitle = Tx(
    'Kakitangan Kesihatan',
    'Healthcare Professionals',
  );
  static const staffText = Tx(
    'Log masuk untuk jururawat dan doktor.',
    'Login for nurses and doctors.',
  );
  static const footer = Tx(
    'Sokongan saringan sahaja, bukan diagnosis.',
    'Screening support only, not a diagnosis.',
  );

  // Each page is pushed on top, so Back (or "Keluar") returns here.
  // A new self-check page is made every time, so it always starts empty.
  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Lang>(
      valueListenable: publicLang,
      builder: (context, lang, _) {
        return Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: false,
            actions: const [LanguageSwitch()],
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // logo, name and tagline (same in both languages)
                  Image.asset(
                    'assets/images/logo.png',
                    width: 120,
                    height: 120,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'DiaPredict',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Diabetes Screening Support',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 32),
                  _ChoiceCard(
                    icon: Icons.health_and_safety_outlined,
                    title: publicTitle.of(lang),
                    text: publicText.of(lang),
                    filled: true,
                    onTap: () => _open(context, const PublicScreeningScreen()),
                  ),
                  const SizedBox(height: 16),
                  _ChoiceCard(
                    icon: Icons.medical_services_outlined,
                    title: staffTitle.of(lang),
                    text: staffText.of(lang),
                    filled: false,
                    onTap: () => _open(context, const LoginScreen()),
                  ),
                  const SizedBox(height: 32),
                  Text(
                    footer.of(lang),
                    textAlign: TextAlign.center,
                    style: AppText.helper,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// One big tappable card: icon, title, short text and an arrow.
//   filled = solid green with white text (the public self-check)
//   not filled = white with a green outline (staff login)
class _ChoiceCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String text;
  final bool filled;
  final VoidCallback onTap;

  const _ChoiceCard({
    required this.icon,
    required this.title,
    required this.text,
    required this.filled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final foreground = filled ? Colors.white : AppColors.textPrimary;
    final accent = filled ? Colors.white : AppColors.primary;
    return Semantics(
      button: true,
      child: Material(
        color: filled ? AppColors.primary : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: filled
              ? BorderSide.none
              : const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Icon(icon, size: 32, color: accent),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: foreground,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        text,
                        style: TextStyle(
                          fontSize: 14.5,
                          height: 1.35,
                          color: foreground,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(Icons.chevron_right, color: accent),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
