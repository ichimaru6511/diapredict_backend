import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../utils/user_labels.dart';
import '../../widgets/status_chip.dart';
import '../../services/supa.dart';

// Shows one Doctor/Nurse account and lets the Administrator
// approve, reject, deactivate or reactivate it.
class UserDetailScreen extends StatefulWidget {
  final String uid;

  const UserDetailScreen({super.key, required this.uid});

  @override
  State<UserDetailScreen> createState() => _UserDetailScreenState();
}

class _UserDetailScreenState extends State<UserDetailScreen> {
  bool _busy = false;

  late final Stream<Map<String, dynamic>?> _userStream =
      watchRow('pengguna', 'id_pengguna', widget.uid);

  Future<bool> _confirm(String title, String message, String action) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(action),
          ),
        ],
      ),
    );
    return result == true;
  }

  Future<void> _changeStatus({
    required String newStatus,
    required String title,
    required String message,
    required String action,
    required String doneMessage,
    required bool closeAfter,
  }) async {
    final ok = await _confirm(title, message, action);
    if (!ok) return;

    setState(() => _busy = true);
    try {
      // one database function changes the status, records who did it,
      // removes a doctor who is no longer approved from the "on duty" list
      // and writes the activity log, e.g. 'account_approved' / 'Approve'
      await sb.rpc('tetapkan_status_pengguna', params: {
        'p_id_pengguna': widget.uid,
        'p_status': newStatus,
        'p_tindakan': action,
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(doneMessage)),
      );
      if (closeAfter) Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not update the account (${errorText(e)}).')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  // buttons shown depend on the current status
  List<Widget> _actionButtons(String status, String name) {
    if (status == 'menunggu') {
      return [
        _bigButton(
          label: 'Approve',
          icon: Icons.check_circle_outline,
          filled: true,
          onPressed: () => _changeStatus(
            newStatus: 'diluluskan',
            title: 'Approve registration?',
            message: '$name will be able to access DiaPredict.',
            action: 'Approve',
            doneMessage: 'Registration approved.',
            closeAfter: true,
          ),
        ),
        const SizedBox(height: 12),
        _bigButton(
          label: 'Reject',
          icon: Icons.cancel_outlined,
          filled: false,
          danger: true,
          onPressed: () => _changeStatus(
            newStatus: 'ditolak',
            title: 'Reject registration?',
            message: '$name will not be able to access DiaPredict.',
            action: 'Reject',
            doneMessage: 'Registration rejected.',
            closeAfter: true,
          ),
        ),
      ];
    }
    if (status == 'diluluskan') {
      return [
        _bigButton(
          label: 'Deactivate Account',
          icon: Icons.block,
          filled: false,
          danger: true,
          onPressed: () => _changeStatus(
            newStatus: 'dinyahaktif',
            title: 'Deactivate account?',
            message: '$name will no longer be able to access DiaPredict '
                'until the account is reactivated.',
            action: 'Deactivate',
            doneMessage: 'Account deactivated.',
            closeAfter: false,
          ),
        ),
      ];
    }
    if (status == 'dinyahaktif') {
      return [
        _bigButton(
          label: 'Reactivate Account',
          icon: Icons.restart_alt,
          filled: true,
          onPressed: () => _changeStatus(
            newStatus: 'diluluskan',
            title: 'Reactivate account?',
            message: '$name will be able to access DiaPredict again.',
            action: 'Reactivate',
            doneMessage: 'Account reactivated.',
            closeAfter: false,
          ),
        ),
      ];
    }
    if (status == 'ditolak') {
      return [
        _bigButton(
          label: 'Approve Registration',
          icon: Icons.check_circle_outline,
          filled: true,
          onPressed: () => _changeStatus(
            newStatus: 'diluluskan',
            title: 'Approve this registration?',
            message: 'This registration was rejected earlier. '
                '$name will be able to access DiaPredict.',
            action: 'Approve',
            doneMessage: 'Registration approved.',
            closeAfter: false,
          ),
        ),
      ];
    }
    return [];
  }

  Widget _bigButton({
    required String label,
    required IconData icon,
    required bool filled,
    required VoidCallback onPressed,
    bool danger = false,
  }) {
    final callback = _busy ? null : onPressed;
    return SizedBox(
      height: 50,
      child: filled
          ? FilledButton.icon(
              onPressed: callback,
              icon: Icon(icon),
              label: Text(label),
            )
          : OutlinedButton.icon(
              onPressed: callback,
              icon: Icon(icon),
              label: Text(label),
              style: OutlinedButton.styleFrom(
                foregroundColor: danger ? AppColors.danger : AppColors.primary,
                side: BorderSide(
                  color: danger ? AppColors.danger : AppColors.primary,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppColors.textSecondary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 12)),
                const SizedBox(height: 2),
                Text(value, style: const TextStyle(fontSize: 15)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Account Details')),
      body: StreamBuilder<Map<String, dynamic>?>(
        stream: _userStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Unable to load account.'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final data = snapshot.data;
          if (data == null) {
            return const Center(child: Text('Account not found.'));
          }

          final name = (data['nama'] ?? '-').toString();
          final role = data['peranan'] as String?;
          final status = (data['status'] ?? '').toString();
          final workplace = (data['tempat_kerja'] ?? '').toString();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // header
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: AppColors.surfaceLight,
                        child: Icon(
                          role == 'doktor'
                              ? Icons.medical_services_outlined
                              : Icons.health_and_safety_outlined,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(name,
                                style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold)),
                            const SizedBox(height: 4),
                            Text(roleLabel(role),
                                style: const TextStyle(
                                    color: AppColors.textSecondary)),
                          ],
                        ),
                      ),
                      StatusChip(status: status),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // professional information submitted at registration
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Professional Information',
                          style: TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      _infoRow(Icons.email_outlined, 'Email Address',
                          (data['emel'] ?? '-').toString()),
                      _infoRow(Icons.badge_outlined, 'Professional Role',
                          roleLabel(role)),
                      _infoRow(Icons.verified_user_outlined,
                          registrationLabel(role),
                          (data['no_pendaftaran'] ?? '-').toString()),
                      _infoRow(Icons.local_hospital_outlined,
                          'Workplace / Institution',
                          workplace.isEmpty ? 'Not provided' : workplace),
                      _infoRow(Icons.event_outlined, 'Registered On',
                          formatDate(data['tarikh_dicipta'])),
                      if (data['tarikh_status_dikemaskini'] != null)
                        _infoRow(Icons.update, 'Status Last Updated',
                            formatDate(data['tarikh_status_dikemaskini'])),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              if (status == 'menunggu')
                const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: Text(
                    'Please verify the professional registration number '
                    'before approving this account.',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                ),

              ..._actionButtons(status, name),
            ],
          );
        },
      ),
    );
  }
}
