import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../theme/app_theme.dart';
import '../../utils/assessment_labels.dart';
import '../../utils/duty.dart';
import '../../services/supa.dart';
import '../../widgets/label_chip.dart';

// Shows a saved assessment. Inputs and prediction cannot be edited.
//   Nurse:   edit notes, flag for doctor review (optionally refer to a doctor
//            on duty today), remove own flag (while pending)
//   Doctor:  review a flagged assessment and mark it as reviewed
//   Creator: mark the assessment as "entered in error" (cannot be undone)
class AssessmentDetailScreen extends StatefulWidget {
  final String patientId;
  final String assessmentId;
  final String role;

  const AssessmentDetailScreen({
    super.key,
    required this.patientId,
    required this.assessmentId,
    required this.role,
  });

  @override
  State<AssessmentDetailScreen> createState() => _AssessmentDetailScreenState();
}

class _AssessmentDetailScreenState extends State<AssessmentDetailScreen> {
  bool _busy = false;

  late final Stream<Map<String, dynamic>?> _stream =
      liveViewRow('v_penilaian', penilaianTables, 'id_penilaian', widget.assessmentId);

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // ---------- dialogs ----------

  // asks for some text; returns null if cancelled
  Future<String?> _askText({
    required String title,
    required String label,
    required String initial,
    required String action,
    String? helper,
  }) async {
    final controller = TextEditingController(text: initial);
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (helper != null) ...[
              Text(helper,
                  style: const TextStyle(color: AppColors.textSecondary)),
              const SizedBox(height: 12),
            ],
            TextField(
              controller: controller,
              maxLines: 4,
              decoration: InputDecoration(labelText: label),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: Text(action),
          ),
        ],
      ),
    );
    return result;
  }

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

  // Runs one database function for an action. The function checks the
  // user's role and the latest status, saves the change, sends any
  // notification and writes the activity log, all together.
  Future<void> _run(String function, Map<String, dynamic> params,
      String doneMessage) async {
    setState(() => _busy = true);
    try {
      await sb.rpc(function, params: params);
      _showMessage(doneMessage);
    } catch (e) {
      _showMessage(_errorText(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _errorText(Object e) {
    if (e is PostgrestException) {
      if (e.message == 'Not allowed') {
        return 'This action is no longer allowed. The assessment may have '
            'been changed by another user.';
      }
      return e.message;
    }
    return 'Could not update the assessment (${errorText(e)}).';
  }

  // reads the latest copy of the assessment before an action, in case
  // another user changed it while this screen was open.
  // (the database functions are the real protection; this check just
  // gives a clearer message)
  Future<Map<String, dynamic>?> _latest() async {
    try {
      return await sb
          .from('v_penilaian')
          .select()
          .eq('id_penilaian', widget.assessmentId)
          .maybeSingle();
    } catch (e) {
      _showMessage('Could not check the latest status (${errorText(e)}).');
      return null;
    }
  }

  // ---------- nurse actions ----------

  Future<void> _editNurseNotes(String current) async {
    final text = await _askText(
      title: 'Assessment Notes',
      label: 'Notes',
      initial: current,
      action: 'Save',
    );
    if (text == null) return;
    // the database keeps track of who last edited the shared notes
    await _run('kemaskini_nota_jururawat',
        {'p_id': widget.assessmentId, 'p_nota': text}, 'Notes saved.');
  }

  // Lets the nurse choose a doctor on duty today, or "Any doctor".
  // Returns {'id_pengguna': ..., 'nama': ...} (uid '' = any doctor), or null if cancelled.
  Future<Map<String, String>?> _pickDoctor() async {
    List<Map<String, String>> doctors = [];
    try {
      final rows = await sb
          .from(doctorsView)
          .select()
          .eq('tarikh_bertugas', todayKey());
      for (final row in rows) {
        doctors.add({
          'id_pengguna': (row['id_pengguna'] ?? '').toString(),
          'nama': (row['nama'] ?? 'Doctor').toString(),
        });
      }
      doctors.sort((a, b) => a['nama']!.compareTo(b['nama']!));
    } catch (e) {
      debugPrint('Could not load doctors on duty: $e');
    }
    if (!mounted) return null;

    String selected = ''; // '' = any doctor
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text('Flag for Doctor Review'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Refer this assessment to a doctor on duty today, or send '
                  'it to all doctors. Any doctor can still review it.',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 8),
                RadioListTile<String>(
                  value: '',
                  groupValue: selected,
                  onChanged: (v) => setDialogState(() => selected = v!),
                  title: const Text('Any doctor'),
                  subtitle: const Text('All doctors are notified'),
                  contentPadding: EdgeInsets.zero,
                ),
                if (doctors.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 4),
                    child: Text('No doctor has marked "On duty today".',
                        style: TextStyle(
                            color: AppColors.textSecondary, fontSize: 12)),
                  ),
                for (final d in doctors)
                  RadioListTile<String>(
                    value: d['id_pengguna']!,
                    groupValue: selected,
                    onChanged: (v) => setDialogState(() => selected = v!),
                    title: Text(d['nama']!),
                    subtitle: const Text('On duty today'),
                    contentPadding: EdgeInsets.zero,
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Flag'),
            ),
          ],
        ),
      ),
    );
    if (result != true) return null;

    String name = '';
    for (final d in doctors) {
      if (d['id_pengguna'] == selected) name = d['nama']!;
    }
    return {'id_pengguna': selected, 'nama': name};
  }

  Future<void> _flag(Map<String, dynamic> data) async {
    final doctor = await _pickDoctor();
    if (doctor == null) return;

    final latest = await _latest();
    if (latest == null) return;
    if (latest['ralat_kemasukan'] == true) {
      _showMessage('This assessment was marked as entered in error.');
      return;
    }
    if ((latest['status_semakan'] ?? 'tiada') != 'tiada') {
      _showMessage('This assessment has already been flagged.');
      return;
    }

    final referred = doctor['id_pengguna']!.isNotEmpty;

    // flag the assessment and notify the chosen doctor (or all doctors)
    await _run(
      'tanda_penilaian',
      {
        'p_id': widget.assessmentId,
        'p_doktor': referred ? doctor['id_pengguna'] : null,
      },
      referred
          ? 'Assessment referred to ${doctor['nama']}.'
          : 'Assessment flagged for doctor review.',
    );
  }

  Future<void> _removeFlag() async {
    final ok = await _confirm(
      'Remove flag?',
      'This assessment will be removed from the Doctor Review Queue.',
      'Remove Flag',
    );
    if (!ok) return;

    final latest = await _latest();
    if (latest == null) return;
    if (latest['status_semakan'] != 'menunggu_semakan') {
      _showMessage('The flag can no longer be removed because the '
          'assessment has already been reviewed.');
      return;
    }

    await _run('buang_tanda', {'p_id': widget.assessmentId}, 'Flag removed.');
  }

  // ---------- doctor actions ----------

  Future<void> _review(Map<String, dynamic> data, String currentNotes) async {
    final notes = await _askText(
      title: 'Doctor Review',
      label: 'Review notes (required)',
      initial: currentNotes,
      action: 'Mark as Reviewed',
      helper: 'Record your review of this assessment, e.g. recommended '
          'follow-up or confirmatory testing.',
    );
    if (notes == null) return;
    if (notes.isEmpty) {
      _showMessage('Please enter your review notes.');
      return;
    }

    // the case may have changed while the dialog was open
    final latest = await _latest();
    if (latest == null) return;
    if (latest['ralat_kemasukan'] == true) {
      _showMessage('This assessment was marked as entered in error, '
          'so no review is needed.');
      return;
    }
    if (latest['status_semakan'] == 'disemak') {
      _showMessage('This assessment has already been reviewed by '
          '${latest['nama_penyemak'] ?? 'another doctor'}.');
      return;
    }
    if (latest['status_semakan'] != 'menunggu_semakan') {
      _showMessage('The nurse removed the flag, so this assessment no '
          'longer needs review.');
      return;
    }

    // marks it reviewed and notifies the nurse who flagged it
    await _run(
      'semak_penilaian',
      {'p_id': widget.assessmentId, 'p_nota': notes},
      'Assessment marked as reviewed.',
    );
  }

  Future<void> _editReviewNotes(String current) async {
    final notes = await _askText(
      title: 'Edit Review Notes',
      label: 'Review notes',
      initial: current,
      action: 'Save',
    );
    if (notes == null) return;
    if (notes.isEmpty) {
      _showMessage('Review notes cannot be empty.');
      return;
    }
    await _run('kemaskini_nota_semakan',
        {'p_id': widget.assessmentId, 'p_nota': notes},
        'Review notes updated.');
  }

  // ---------- creator action ----------

  Future<void> _markEnteredInError() async {
    final reason = await _askText(
      title: 'Mark as entered in error?',
      label: 'Reason (required)',
      initial: '',
      action: 'Confirm',
      helper: 'This cannot be undone. The assessment will stay in the '
          'history but will be marked as entered in error.',
    );
    if (reason == null) return;
    if (reason.isEmpty) {
      _showMessage('Please give a reason.');
      return;
    }
    await _run(
      'tanda_ralat_kemasukan',
      {'p_id': widget.assessmentId, 'p_sebab': reason},
      'Assessment marked as entered in error.',
    );
  }

  // ---------- layout helpers ----------

  Widget _section(String title, List<Widget> children) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(label,
                style: const TextStyle(color: AppColors.textSecondary)),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(value,
                textAlign: TextAlign.right,
                style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Widget _fullButton({
    required String label,
    required IconData icon,
    required VoidCallback onPressed,
    bool outlined = false,
    Color? color,
  }) {
    final callback = _busy ? null : onPressed;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: SizedBox(
        width: double.infinity,
        height: 48,
        child: outlined
            ? OutlinedButton.icon(
                onPressed: callback,
                icon: Icon(icon),
                label: Text(label),
                style: OutlinedButton.styleFrom(
                  foregroundColor: color ?? AppColors.primary,
                  side: BorderSide(color: color ?? AppColors.primary),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              )
            : FilledButton.icon(
                onPressed: callback,
                icon: Icon(icon),
                label: Text(label),
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isNurse = widget.role == 'jururawat';
    final isDoctor = widget.role == 'doktor';

    return Scaffold(
      appBar: AppBar(title: const Text('Assessment Details')),
      body: StreamBuilder<Map<String, dynamic>?>(
        stream: _stream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Unable to load assessment.'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final data = snapshot.data;
          if (data == null) {
            return const Center(child: Text('Assessment not found.'));
          }

          final inputs = Map<String, dynamic>.from(data['data_input'] ?? {});
          final probability = (data['kebarangkalian'] as num?)?.toDouble() ?? 0;
          final predictedClass = (data['kelas_ramalan'] ?? '-').toString();
          final threshold = (data['nilai_ambang'] as num?)?.toDouble() ?? 0.5;
          final warnings = List<String>.from(data['amaran'] ?? []);
          final inError = data['ralat_kemasukan'] == true;
          final reviewStatus = (data['status_semakan'] ?? 'tiada').toString();
          final nurseNotes = (data['nota_jururawat'] ?? '').toString();
          final doctorNotes = (data['nota_doktor'] ?? '').toString();
          // nurse notes are first written by the creator (later edits are
          // recorded in the activity log)
          final notesBy = (data['nama_pencipta'] ?? '-').toString();
          final notesAt = data['tarikh_dicipta'];
          final isCreator = data['dicipta_oleh'] == myUid;
          final color = predictionColor(predictedClass);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // entered in error banner
              if (inError)
                Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  color: AppColors.danger.withValues(alpha: 0.15),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.report_outlined,
                                color: AppColors.danger),
                            SizedBox(width: 8),
                            Text('Marked as entered in error',
                                style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.danger)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text('Reason: ${data['sebab_ralat'] ?? '-'}'),
                      ],
                    ),
                  ),
                ),

              // prediction result
              _section('Prediction Result', [
                Text(
                  '${probability.toStringAsFixed(1)}%',
                  style: TextStyle(
                      fontSize: 40, fontWeight: FontWeight.bold, color: color),
                ),
                const Text('Predicted probability of diabetes',
                    style: TextStyle(color: AppColors.textSecondary)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Text('Predicted class: '),
                    LabelChip(text: predictedClass, color: color),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Model prediction (threshold '
                  '${(threshold * 100).toStringAsFixed(0)}%), '
                  'not a confirmed diagnosis.',
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 12),
                ),
              ]),

              // inputs
              _section('Inputs Used', [
                for (final key in featureOrder)
                  _row(featureLabels[key]!, featureValue(key, inputs[key])),
              ]),

              if (warnings.isNotEmpty)
                _section('Warnings', [
                  for (final w in warnings) Text('• $w'),
                ]),

              // who and when
              _section('Assessment Information', [
                _row('Assessed by',
                    '${data['nama_pencipta'] ?? '-'} (${data['peranan_pencipta'] ?? '-'})'),
                _row('Date', formatDateTime(data['tarikh_dicipta'])),
              ]),

              // nurse notes
              _section('Assessment Notes', [
                Text(nurseNotes.isEmpty ? 'No notes.' : nurseNotes,
                    style: TextStyle(
                        color: nurseNotes.isEmpty
                            ? AppColors.textSecondary
                            : null)),
                if (nurseNotes.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      'Assessment by $notesBy • ${formatDateTime(notesAt)}',
                      style: const TextStyle(
                          color: AppColors.textSecondary, fontSize: 12),
                    ),
                  ),
                if (isNurse && !inError)
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed:
                          _busy ? null : () => _editNurseNotes(nurseNotes),
                      icon: const Icon(Icons.edit_note),
                      label:
                          Text(nurseNotes.isEmpty ? 'Add Notes' : 'Edit Notes'),
                    ),
                  ),
              ]),

              // doctor review
              _section('Doctor Review', [
                Row(
                  children: [
                    const Text('Status: '),
                    LabelChip(
                      text: reviewStatusLabel(reviewStatus),
                      color: reviewStatusColor(reviewStatus),
                    ),
                  ],
                ),
                if (reviewStatus != 'tiada') ...[
                  const SizedBox(height: 8),
                  _row('Flagged by', (data['nama_penanda'] ?? '-').toString()),
                  _row('Flagged on', formatDateTime(data['tarikh_ditanda'])),
                  _row(
                      'Referred to',
                      (data['nama_doktor_dirujuk'] ?? '').toString().isEmpty
                          ? 'Any doctor'
                          : data['nama_doktor_dirujuk'].toString()),
                ],
                if (reviewStatus == 'disemak') ...[
                  _row('Reviewed by',
                      (data['nama_penyemak'] ?? '-').toString()),
                  _row('Reviewed on', formatDateTime(data['tarikh_disemak'])),
                  const SizedBox(height: 8),
                  const Text('Review notes',
                      style: TextStyle(color: AppColors.textSecondary)),
                  const SizedBox(height: 4),
                  Text(doctorNotes.isEmpty ? '-' : doctorNotes),
                ],

                // nurse: flag / remove flag
                if (isNurse && !inError && reviewStatus == 'tiada')
                  _fullButton(
                    label: 'Flag for Doctor Review',
                    icon: Icons.flag_outlined,
                    onPressed: () => _flag(data),
                  ),
                if (isNurse &&
                    reviewStatus == 'menunggu_semakan' &&
                    data['ditanda_oleh'] == myUid)
                  _fullButton(
                    label: 'Remove Flag',
                    icon: Icons.outlined_flag,
                    onPressed: _removeFlag,
                    outlined: true,
                  ),

                // doctor: review
                if (isDoctor && reviewStatus == 'menunggu_semakan' && !inError)
                  _fullButton(
                    label: 'Review & Mark as Reviewed',
                    icon: Icons.task_alt,
                    onPressed: () => _review(data, doctorNotes),
                  ),
                if (isDoctor &&
                    reviewStatus == 'disemak' &&
                    data['disemak_oleh'] == myUid)
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed:
                          _busy ? null : () => _editReviewNotes(doctorNotes),
                      icon: const Icon(Icons.edit_note),
                      label: const Text('Edit Review Notes'),
                    ),
                  ),
                if (reviewStatus == 'menunggu_semakan' && inError)
                  const Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: Text(
                      'This assessment was marked as entered in error, '
                      'so no review is needed.',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
              ]),

              // creator can mark the assessment as entered in error
              if (isCreator && !inError) ...[
                const SizedBox(height: 8),
                _fullButton(
                  label: 'Mark as Entered in Error',
                  icon: Icons.report_outlined,
                  onPressed: _markEnteredInError,
                  outlined: true,
                  color: AppColors.danger,
                ),
                const SizedBox(height: 4),
                const Text(
                  'Saved inputs and results cannot be edited. If a value was '
                  'entered incorrectly, mark this assessment as entered in '
                  'error and create a new assessment.',
                  style:
                      TextStyle(color: AppColors.textSecondary, fontSize: 12),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
