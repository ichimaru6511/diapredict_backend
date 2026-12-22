import 'package:flutter/material.dart';
import '../../services/supa.dart';

import '../../theme/app_theme.dart';
import '../../utils/assessment_labels.dart';
import '../../utils/patient_labels.dart';
import '../../widgets/label_chip.dart';
import 'patient_form_screen.dart';
import 'new_assessment_screen.dart';
import 'assessment_detail_screen.dart';

// Patient Profile:
//   Patient Identification -> Clinical Information -> Contact Information
//   -> Emergency Contact
//   -> Assessment Overview -> Assessment History -> Recent Clinical Activity
// The overview and activity sections are worked out from the saved
// penilaian; they are not stored or edited separately.
class PatientDetailScreen extends StatelessWidget {
  final String patientId;
  final String role;

  const PatientDetailScreen({
    super.key,
    required this.patientId,
    required this.role,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Map<String, dynamic>?>(
      stream: liveViewRow('v_pesakit', pesakitTables, 'id_pesakit', patientId),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Unable to load patient.')),
          );
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: CircularProgressIndicator()),
          );
        }
        final data = snapshot.data;
        if (data == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Patient not found.')),
          );
        }

        String text(String key) => (data[key] ?? '').toString().trim();
        String orNone(String value) => value.isEmpty ? 'Not provided' : value;
        // number with unit, e.g. "165 cm"; older records may not have it yet
        String measure(dynamic v, String unit) {
          if (v is! num) return 'Not recorded - please update';
          final text = v % 1 == 0 ? v.toInt().toString() : v.toStringAsFixed(1);
          return '$text $unit';
        }

        final name = text('nama').isEmpty ? '-' : text('nama');
        final age = patientAge(data);
        final hasDob = parseDob(data['tarikh_lahir']) != null;
        final gender = text('jantina').isEmpty ? '-' : text('jantina');

        final emergencyName = text('nama_waris');
        final emergencyRelation = text('hubungan_waris');
        final emergencyPhone = text('telefon_waris');
        final hasEmergency = emergencyName.isNotEmpty ||
            emergencyRelation.isNotEmpty ||
            emergencyPhone.isNotEmpty;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Patient Profile'),
            actions: [
              // only nurses edit patient profiles; doctors view only
              if (role == 'jururawat')
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                tooltip: 'Edit patient details',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PatientFormScreen(
                        role: role,
                        patientId: patientId,
                        initialData: data,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // header (main focus)
              Container(
                margin: const EdgeInsets.only(bottom: 4),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: AppTheme.softShadow,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        radius: 28,
                        backgroundColor: AppColors.surfaceLight,
                        child: Icon(Icons.person_outline,
                            color: AppColors.primary, size: 28),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(name,
                                style: Theme.of(context).textTheme.titleLarge),
                            const SizedBox(height: 4),
                            Text(
                              'ID: ${data['no_mrn'] ?? '-'}  •  $age y  •  $gender',
                              style: const TextStyle(
                                  color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // 1. patient identification
              _SectionCard(
                title: 'Patient Identification',
                children: [
                  _InfoRow(Icons.badge_outlined, 'Patient ID',
                      (data['no_mrn'] ?? '-').toString()),
                  _InfoRow(Icons.person_outline, 'Full Name', name),
                  _InfoRow(
                      Icons.cake_outlined,
                      'Date of Birth',
                      hasDob
                          ? formatDob(data['tarikh_lahir'])
                          : 'Not recorded - please update'),
                  _InfoRow(Icons.hourglass_bottom, 'Age',
                      age == '-' ? '-' : '$age years'),
                  _InfoRow(Icons.wc, 'Gender', gender),
                ],
              ),

              // clinical information (NOT used by the prediction model)
              _SectionCard(
                title: 'Clinical Information',
                children: [
                  _InfoRow(Icons.height, 'Height', measure(data['tinggi_cm'], 'cm')),
                  _InfoRow(Icons.monitor_weight_outlined, 'Weight',
                      measure(data['berat_kg'], 'kg')),
                  _InfoRow(Icons.calculate_outlined, 'BMI',
                      measure(data['bmi'], 'kg/m²')),
                  const Padding(
                    padding: EdgeInsets.only(top: 4),
                    child: Text(
                      'Recorded for clinical reference only. BMI is not used '
                      'by the diabetes prediction model.',
                      style: AppText.helper,
                    ),
                  ),
                ],
              ),

              // 2. contact information
              _SectionCard(
                title: 'Contact Information',
                children: [
                  _InfoRow(Icons.phone_outlined, 'Phone Number',
                      orNone(text('no_telefon'))),
                  _InfoRow(Icons.email_outlined, 'Email Address',
                      orNone(text('emel'))),
                  _InfoRow(Icons.home_outlined, 'Home Address',
                      orNone(text('alamat'))),
                ],
              ),

              // 3. emergency contact
              _SectionCard(
                title: 'Emergency Contact',
                children: [
                  if (!hasEmergency)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Text('No emergency contact recorded.',
                          style: TextStyle(color: AppColors.textSecondary)),
                    )
                  else ...[
                    _InfoRow(Icons.contact_emergency_outlined, 'Contact Name',
                        orNone(emergencyName)),
                    _InfoRow(Icons.family_restroom, 'Relationship to Patient',
                        orNone(emergencyRelation)),
                    _InfoRow(Icons.phone_in_talk_outlined, 'Contact Number',
                        orNone(emergencyPhone)),
                  ],
                ],
              ),
              const SizedBox(height: 4),

              // new assessment (nurses only; doctors view and review)
              if (role == 'jururawat')
              SizedBox(
                height: 50,
                child: FilledButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => NewAssessmentScreen(
                          patientId: patientId,
                          patientName: name,
                          role: role,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.add_chart),
                  label: const Text('New Assessment',
                      style: TextStyle(fontSize: 16)),
                ),
              ),
              const SizedBox(height: 16),

              // 4-6. overview, history and recent activity
              _AssessmentSections(
                  patientId: patientId, role: role, patient: data),
            ],
          ),
        );
      },
    );
  }
}

// ---------- assessment-based sections ----------

class _AssessmentSections extends StatelessWidget {
  final String patientId;
  final String role;
  final Map<String, dynamic> patient;

  const _AssessmentSections({
    required this.patientId,
    required this.role,
    required this.patient,
  });

  // newest of two timestamps (either may be missing)
  static DateTime? _newer(DateTime? a, dynamic value) {
    final b = toDateTime(value);
    if (b == null) return a;
    if (a == null || b.isAfter(a)) return b;
    return a;
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: liveView('v_penilaian', penilaianTables,
              eqColumn: 'id_pesakit', eqValue: patientId)
          .map((rows) => rows..sort(newestFirst)),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Text('Unable to load assessments.');
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final docs = snapshot.data!;

        // penilaian entered in error stay in the history but are not
        // counted as valid penilaian
        final valid =
            docs.where((d) => d['ralat_kemasukan'] != true).toList();
        final errorCount = docs.length - valid.length;
        final latest = valid.isEmpty ? null : valid.first;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _overview(valid.length, errorCount, latest),
            const SizedBox(height: 8),
            const Text('Assessment History', style: AppText.sectionTitle),
            const SizedBox(height: 12),
            if (docs.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    role == 'jururawat'
                        ? 'No assessments yet. Tap "New Assessment" to run the '
                            'diabetes prediction.'
                        : 'No assessments yet.',
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                ),
              ),
            for (final doc in docs)
              _AssessmentTile(
                data: doc,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AssessmentDetailScreen(
                        patientId: patientId,
                        assessmentId: doc['id_penilaian'] as String,
                        role: role,
                      ),
                    ),
                  );
                },
              ),
            const SizedBox(height: 4),
            _recentActivity(docs, latest),
          ],
        );
      },
    );
  }

  // 4. Assessment Overview
  Widget _overview(int total, int errorCount, Map<String, dynamic>? latest) {
    final rows = <Widget>[
      _InfoRow(
        Icons.assignment_outlined,
        'Total Assessments',
        errorCount == 0
            ? '$total'
            : '$total  (+$errorCount entered in error, not counted)',
      ),
    ];

    if (latest == null) {
      rows.add(const _InfoRow(Icons.event_outlined, 'Last Assessment Date',
          'No valid assessment yet'));
    } else {
      final probability = (latest['kebarangkalian'] as num?)?.toDouble() ?? 0;
      final predictedClass = (latest['kelas_ramalan'] ?? '-').toString();
      final reviewStatus = (latest['status_semakan'] ?? 'tiada').toString();
      rows.addAll([
        _InfoRow(Icons.event_outlined, 'Last Assessment Date',
            formatDateTime(latest['tarikh_dicipta'])),
        _ChipRow(
          icon: Icons.insights_outlined,
          label: 'Latest Prediction Result',
          text: '${probability.toStringAsFixed(1)}% - $predictedClass',
          color: predictionColor(predictedClass),
        ),
        _ChipRow(
          icon: Icons.fact_check_outlined,
          label: 'Latest Review Status',
          text: reviewStatusLabel(reviewStatus),
          color: reviewStatusColor(reviewStatus),
        ),
      ]);
    }

    return _SectionCard(title: 'Assessment Overview', children: rows);
  }

  // 6. Recent Clinical Activity (only what actually exists in the records)
  Widget _recentActivity(List<Map<String, dynamic>> docs,
      Map<String, dynamic>? latest) {
    final rows = <Widget>[];

    if (latest != null) {
      final role = (latest['peranan_pencipta'] ?? '').toString();
      rows.add(_InfoRow(
        Icons.edit_note,
        'Last assessed by',
        '${latest['nama_pencipta'] ?? '-'}'
            '${role.isEmpty ? '' : ' ($role)'} • '
            '${formatDateTime(latest['tarikh_dicipta'])}',
      ));

      final status = (latest['status_semakan'] ?? 'tiada').toString();
      if (status == 'disemak') {
        rows.add(_InfoRow(
          Icons.task_alt,
          'Reviewed by',
          '${latest['nama_penyemak'] ?? '-'} • '
              '${formatDateTime(latest['tarikh_disemak'])}',
        ));
      } else if (status == 'menunggu_semakan') {
        rows.add(_InfoRow(
          Icons.flag_outlined,
          'Flagged for review by',
          '${latest['nama_penanda'] ?? '-'} • '
              '${formatDateTime(latest['tarikh_ditanda'])} (awaiting review)',
        ));
      }
    }

    // most recent event on any assessment (created, flagged, reviewed,
    // marked in error)
    DateTime? last;
    for (final a in docs) {
      last = _newer(last, a['tarikh_dicipta']);
      last = _newer(last, a['tarikh_ditanda']);
      last = _newer(last, a['tarikh_disemak']);
      last = _newer(last, a['tarikh_ralat_ditanda']);
    }
    if (last != null) {
      rows.add(_InfoRow(Icons.history, 'Last clinical activity',
          formatDateTime(last)));
    }

    if ((patient['nama_pengemaskini'] ?? '').toString().isNotEmpty &&
        toDateTime(patient['tarikh_dikemaskini']) != null) {
      rows.add(_InfoRow(
        Icons.manage_accounts_outlined,
        'Profile last updated by',
        '${patient['nama_pengemaskini']} • ${formatDateTime(patient['tarikh_dikemaskini'])}',
      ));
    }

    if (rows.isEmpty) {
      rows.add(const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: Text('No clinical activity yet.',
            style: TextStyle(color: AppColors.textSecondary)),
      ));
    }

    return _SectionCard(title: 'Recent Clinical Activity', children: rows);
  }
}

// 5. one item in the Assessment History
class _AssessmentTile extends StatelessWidget {
  final Map<String, dynamic> data;
  final VoidCallback onTap;

  const _AssessmentTile({required this.data, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final probability = (data['kebarangkalian'] as num?)?.toDouble() ?? 0;
    final predictedClass = (data['kelas_ramalan'] ?? '-').toString();
    final reviewStatus = (data['status_semakan'] ?? 'tiada').toString();
    final inError = data['ralat_kemasukan'] == true;
    final color =
        inError ? AppColors.textSecondary : predictionColor(predictedClass);

    return Opacity(
      // penilaian entered in error are kept for traceability but faded
      opacity: inError ? 0.6 : 1,
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // assessment date
                      Text(formatDateTime(data['tarikh_dicipta']),
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      // prediction result
                      Text(
                        '${probability.toStringAsFixed(1)}% - $predictedClass',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: color,
                          decoration:
                              inError ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text('By ${data['nama_pencipta'] ?? '-'}',
                          style: const TextStyle(
                              color: AppColors.textSecondary, fontSize: 12)),
                      const SizedBox(height: 8),
                      // review status / entered in error
                      inError
                          ? const LabelChip(
                              text: 'Entered in Error - not valid',
                              color: AppColors.danger)
                          : LabelChip(
                              text: reviewStatusLabel(reviewStatus),
                              color: reviewStatusColor(reviewStatus),
                            ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right,
                    color: AppColors.textSecondary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------- small layout widgets ----------

class _SectionCard extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SectionCard({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: AppText.sectionTitle),
            const SizedBox(height: 6),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow(this.icon, this.label, this.value);

  @override
  Widget build(BuildContext context) {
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
                Text(label, style: AppText.fieldLabel),
                const SizedBox(height: 3),
                Text(value, style: AppText.fieldValue),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChipRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String text;
  final Color color;

  const _ChipRow({
    required this.icon,
    required this.label,
    required this.text,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.textSecondary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppText.fieldLabel),
                const SizedBox(height: 6),
                LabelChip(text: text, color: color),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
