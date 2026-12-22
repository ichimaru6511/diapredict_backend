import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../utils/user_labels.dart';
import '../../utils/duty.dart';
import '../../services/audit_log.dart';
import '../../services/supa.dart';
import 'edit_profile_screen.dart';

// Profile for Doctors and Nurses: view details, open Edit Profile, logout.
// Doctors also have the separate "On duty today" setting here
// (it is NOT part of Edit Profile).
class ClinicianProfileScreen extends StatelessWidget {
  const ClinicianProfileScreen({super.key});

  // availability for nurse referrals (doctors only)
  Widget _dutyCard(BuildContext context, String uid) => _DutyCard(uid: uid);

  // one label/value row inside an information card
  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 22, color: AppColors.textSecondary),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppText.fieldLabel),
                const SizedBox(height: 4),
                Text(value, style: AppText.fieldValue),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoCard(List<Widget> rows) {
    final children = <Widget>[];
    for (var i = 0; i < rows.length; i++) {
      if (i > 0) children.add(const Divider(height: 1, indent: 52));
      children.add(rows[i]);
    }
    return Card(margin: EdgeInsets.zero, child: Column(children: children));
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 24, 4, 10),
      child: Text(text, style: AppText.sectionTitle),
    );
  }

  // coloured pill showing the account status
  Widget _statusPill(String? status) {
    final color = statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, size: 8, color: color),
          const SizedBox(width: 6),
          Text(status == 'diluluskan' ? 'Active account' : statusLabel(status),
              style: TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w600, color: color)),
        ],
      ),
    );
  }

  String _orNotProvided(dynamic v) {
    final t = (v ?? '').toString().trim();
    return t.isEmpty ? 'Not provided' : t;
  }

  @override
  Widget build(BuildContext context) {
    final uid = myUid;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: StreamBuilder<Map<String, dynamic>?>(
        stream: watchRow('pengguna', 'id_pengguna', uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final data = snapshot.data ?? {};
          final role = data['peranan'] as String?;
          final status = (data['status'] ?? '').toString().trim().toLowerCase();

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              // ---------- profile header ----------
              Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: AppTheme.softShadow,
                ),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundColor: AppColors.surfaceLight,
                      child: Icon(
                        role == 'doktor'
                            ? Icons.medical_services_outlined
                            : Icons.health_and_safety_outlined,
                        size: 38,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      (data['nama'] ?? '-').toString(),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      roleLabel(role),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _statusPill(status),
                  ],
                ),
              ),

              // ---------- availability (doctor only, separate setting) ----------
              if (role == 'doktor') ...[
                _sectionTitle('Availability'),
                _dutyCard(context, uid),
              ],

              // ---------- professional registration ----------
              _sectionTitle('Professional Registration'),
              _infoCard([
                _infoRow(Icons.badge_outlined, 'Registration Type',
                    registrationTypeLabel(registrationTypeOf(role))),
                _infoRow(Icons.verified_user_outlined, registrationLabel(role),
                    (data['no_pendaftaran'] ?? '-').toString()),
              ]),

              // ---------- contact and workplace ----------
              _sectionTitle('Contact & Workplace'),
              _infoCard([
                _infoRow(Icons.email_outlined, 'Email',
                    (data['emel'] ?? '-').toString()),
                _infoRow(Icons.phone_outlined, 'Phone Number',
                    _orNotProvided(data['no_telefon'])),
                _infoRow(Icons.local_hospital_outlined, 'Workplace / Hospital',
                    _orNotProvided(data['tempat_kerja'])),
                _infoRow(Icons.apartment_outlined, 'Department / Unit',
                    _orNotProvided(data['jabatan'])),
              ]),

              // ---------- account ----------
              _sectionTitle('Account'),
              _infoCard([
                _infoRow(Icons.person_outline, 'Role', roleLabel(role)),
                _infoRow(Icons.shield_outlined, 'Account Status',
                    statusLabel(status)),
              ]),
              const SizedBox(height: 28),

              // ---------- actions ----------
              FilledButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => EditProfileScreen(data: data)),
                ),
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Edit Profile'),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => AuditLog.signOut(),
                icon: const Icon(Icons.logout),
                label: const Text('Logout'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.danger,
                  side: BorderSide(
                      color: AppColors.danger.withValues(alpha: 0.5)),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// Doctor only: "On duty today" switch.
// The status is read once when the screen opens and saved with the
// tetapkan_status_bertugas database function (which also writes the activity log).
class _DutyCard extends StatefulWidget {
  final String uid;

  const _DutyCard({required this.uid});

  @override
  State<_DutyCard> createState() => _DutyCardState();
}

class _DutyCardState extends State<_DutyCard> {
  bool _onDuty = false;
  bool _busy = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final row = await sb
          .from('pengguna')
          .select('tarikh_bertugas')
          .eq('id_pengguna', widget.uid)
          .maybeSingle();
      if (!mounted) return;
      setState(() => _onDuty = row != null && row['tarikh_bertugas'] == todayKey());
    } catch (e) {
      debugPrint('Duty status error: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _set(bool onDuty) async {
    setState(() {
      _onDuty = onDuty; // show the change straight away
      _busy = true;
    });
    try {
      // the database saves today's date (or clears it) and writes
      // 'duty_on' / 'duty_off' to the activity log
      await sb.rpc('tetapkan_status_bertugas', params: {'p_bertugas': onDuty});
    } catch (e) {
      if (!mounted) return;
      setState(() => _onDuty = !onDuty); // undo if it was not saved
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not update duty status (${errorText(e)}).')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: SwitchListTile(
        value: _onDuty,
        onChanged: _busy ? null : _set,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        title: const Text('On duty today', style: AppText.fieldValue),
        subtitle: const Padding(
          padding: EdgeInsets.only(top: 2),
          child: Text(
            'Nurses can refer flagged assessments to you today. '
            'Turns off automatically tomorrow.',
            style: AppText.helper,
          ),
        ),
      ),
    );
  }
}
