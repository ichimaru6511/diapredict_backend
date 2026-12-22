import 'package:flutter/material.dart';
import '../../services/supa.dart';

import '../../theme/app_theme.dart';
import '../../services/audit_log.dart';

class AdminProfileScreen extends StatelessWidget {
  const AdminProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = sb.auth.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          // identity (main focus)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              boxShadow: AppTheme.softShadow,
            ),
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 40,
                  backgroundColor: AppColors.surfaceLight,
                  child: Icon(Icons.admin_panel_settings_outlined,
                      size: 38, color: AppColors.primary),
                ),
                const SizedBox(height: 14),
                Text(
                  myName.isNotEmpty ? myName : 'Administrator',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                const Text(
                  'Administrator',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),

          const Padding(
            padding: EdgeInsets.fromLTRB(4, 24, 4, 10),
            child: Text('Account', style: AppText.sectionTitle),
          ),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.email_outlined,
                      size: 22, color: AppColors.textSecondary),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Email Address', style: AppText.fieldLabel),
                        const SizedBox(height: 4),
                        Text(user?.email ?? '-', style: AppText.fieldValue),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              'Administrators verify Doctor and Nurse registrations, manage '
              'user accounts and review the activity log on the DiaPredict '
              'admin web page. Administrators do not have access to patient '
              'records or diabetes assessments.',
              style: AppText.helper,
            ),
          ),
          const SizedBox(height: 28),

          OutlinedButton.icon(
            // records the logout in the activity log, then signs out
            onPressed: () => AuditLog.signOut(),
            icon: const Icon(Icons.logout),
            label: const Text('Logout'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.danger,
              side: BorderSide(color: AppColors.danger.withValues(alpha: 0.5)),
            ),
          ),
        ],
      ),
    );
  }
}
