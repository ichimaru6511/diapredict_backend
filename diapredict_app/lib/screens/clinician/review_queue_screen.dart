import 'package:flutter/material.dart';
import '../../services/supa.dart';

import '../../theme/app_theme.dart';
import '../../utils/assessment_labels.dart';
import '../../widgets/label_chip.dart';
import '../../widgets/notification_bell.dart';
import 'assessment_detail_screen.dart';

// Doctor only: penilaian flagged by nurses (Pending) and those already
// reviewed (Reviewed), across all pesakit.
class ReviewQueueScreen extends StatefulWidget {
  const ReviewQueueScreen({super.key});

  @override
  State<ReviewQueueScreen> createState() => _ReviewQueueScreenState();
}

class _ReviewQueueScreenState extends State<ReviewQueueScreen> {
  String _view = 'menunggu_semakan'; // or 'disemak'
  late Stream<List<Map<String, dynamic>>> _stream;

  @override
  void initState() {
    super.initState();
    _listen();
  }

  // penilaian of every patient with the chosen review status
  void _listen() {
    // (the whole table is watched and filtered here, because a live filter
    // on a changing column would miss rows that move out of the list)
    final view = _view;
    _stream = liveView('v_penilaian', penilaianTables)
        .map((rows) =>
            rows.where((r) => r['status_semakan'] == view).toList());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Review Queue'),
        actions: const [NotificationBell(role: 'doktor')],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<String>(
                segments: const [
                  ButtonSegment(
                    value: 'menunggu_semakan',
                    label: Text('Pending'),
                    icon: Icon(Icons.flag_outlined),
                  ),
                  ButtonSegment(
                    value: 'disemak',
                    label: Text('Reviewed'),
                    icon: Icon(Icons.task_alt),
                  ),
                ],
                selected: {_view},
                showSelectedIcon: false,
                onSelectionChanged: (selection) {
                  setState(() {
                    _view = selection.first;
                    _listen();
                  });
                },
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: _stream,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  // if an index is missing, the full error (with a link to
                  // create it) is printed in the terminal
                  debugPrint('Review queue error: ${snapshot.error}');
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'Unable to load the review queue.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snapshot.data!
                    // penilaian entered in error do not need review
                    .where((d) =>
                        _view == 'disemak' || d['ralat_kemasukan'] != true)
                    .toList();

                // pending: cases referred to me first, then oldest flag first
                // reviewed: newest review first
                final me = myUid;
                docs.sort((a, b) {
                  if (_view == 'menunggu_semakan') {
                    final aMine = a['dirujuk_kepada'] == me;
                    final bMine = b['dirujuk_kepada'] == me;
                    if (aMine && !bMine) return -1;
                    if (bMine && !aMine) return 1;
                  }
                  final field =
                      _view == 'menunggu_semakan' ? 'tarikh_ditanda' : 'tarikh_disemak';
                  final ta = toDateTime(a[field]);
                  final tb = toDateTime(b[field]);
                  if (ta == null || tb == null) return 0;
                  return _view == 'menunggu_semakan'
                      ? ta.compareTo(tb)
                      : tb.compareTo(ta);
                });

                if (docs.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.inbox_outlined,
                              size: 64, color: AppColors.textSecondary),
                          const SizedBox(height: 12),
                          Text(
                            _view == 'menunggu_semakan'
                                ? 'No assessments waiting for review'
                                : 'No reviewed assessments yet',
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.w600),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  itemCount: docs.length,
                  itemBuilder: (context, i) => _QueueTile(
                    key: ValueKey(docs[i]['id_penilaian']),
                    doc: docs[i],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// One flagged/reviewed assessment, with the patient's name loaded separately
class _QueueTile extends StatefulWidget {
  final Map<String, dynamic> doc;

  const _QueueTile({super.key, required this.doc});

  @override
  State<_QueueTile> createState() => _QueueTileState();
}

class _QueueTileState extends State<_QueueTile> {
  late final String _patientId = (widget.doc['id_pesakit'] ?? '').toString();
  late final Future<Map<String, dynamic>?> _patientFuture = sb
      .from('pesakit')
      .select('nama, no_mrn')
      .eq('id_pesakit', _patientId)
      .maybeSingle();

  @override
  Widget build(BuildContext context) {
    final data = widget.doc;
    final probability = (data['kebarangkalian'] as num?)?.toDouble() ?? 0;
    final predictedClass = (data['kelas_ramalan'] ?? '-').toString();
    final reviewStatus = (data['status_semakan'] ?? 'tiada').toString();
    final nurseNotes = (data['nota_jururawat'] ?? '').toString();
    final color = predictionColor(predictedClass);
    final referredTo = (data['dirujuk_kepada'] ?? '').toString();
    final referredToName = (data['nama_doktor_dirujuk'] ?? '').toString();
    final referredToMe =
        referredTo.isNotEmpty &&
            referredTo == myUid;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AssessmentDetailScreen(
                patientId: _patientId,
                assessmentId: data['id_penilaian'] as String,
                role: 'doktor',
              ),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // patient name and MRN
              FutureBuilder<Map<String, dynamic>?>(
                future: _patientFuture,
                builder: (context, snap) {
                  final p = snap.data;
                  final name = p == null ? 'Loading...' : '${p['nama']}';
                  final mrn = p == null ? '' : 'ID: ${p['no_mrn']}';
                  return Row(
                    children: [
                      const Icon(Icons.person_outline,
                          size: 20, color: AppColors.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(name,
                            style: const TextStyle(
                                fontWeight: FontWeight.w600, fontSize: 16)),
                      ),
                      Text(mrn,
                          style: const TextStyle(
                              color: AppColors.textSecondary, fontSize: 12)),
                    ],
                  );
                },
              ),
              const SizedBox(height: 10),

              // result
              Row(
                children: [
                  Text(
                    '${probability.toStringAsFixed(1)}%',
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: color),
                  ),
                  const SizedBox(width: 10),
                  LabelChip(text: predictedClass, color: color),
                  const Spacer(),
                  LabelChip(
                    text: reviewStatusLabel(reviewStatus),
                    color: reviewStatusColor(reviewStatus),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // who flagged / reviewed and when
              Text(
                reviewStatus == 'disemak'
                    ? 'Reviewed by ${data['nama_penyemak'] ?? '-'} • '
                        '${formatDateTime(data['tarikh_disemak'])}'
                    : 'Flagged by ${data['nama_penanda'] ?? '-'} • '
                        '${formatDateTime(data['tarikh_ditanda'])}',
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 12),
              ),
              if (referredTo.isNotEmpty) ...[
                const SizedBox(height: 6),
                referredToMe
                    ? const LabelChip(
                        text: 'Referred to you', color: AppColors.accentGreen)
                    : Text('Referred to $referredToName',
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 12)),
              ],
              if (nurseNotes.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  'Nurse notes: $nurseNotes',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
