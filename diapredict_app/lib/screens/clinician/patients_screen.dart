import 'package:flutter/material.dart';
import '../../services/supa.dart';

import '../../theme/app_theme.dart';
import '../../utils/patient_labels.dart';
import '../../widgets/notification_bell.dart';
import 'patient_form_screen.dart';
import 'patient_detail_screen.dart';

class PatientsScreen extends StatefulWidget {
  final String role; // 'doktor' or 'jururawat'

  const PatientsScreen({super.key, required this.role});

  @override
  State<PatientsScreen> createState() => _PatientsScreenState();
}

class _PatientsScreenState extends State<PatientsScreen> {
  final _searchController = TextEditingController();
  String _search = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _matches(Map<String, dynamic> data) {
    if (_search.isEmpty) return true;
    final name = (data['nama'] ?? '').toString().toLowerCase();
    final mrn = (data['no_mrn'] ?? '').toString().toLowerCase();
    return name.contains(_search) || mrn.contains(_search);
  }

  // Role separation: nurses register pesakit (patient intake);
  // doctors search and view existing pesakit only.
  bool get _canAddPatient => widget.role == 'jururawat';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Patients'),
        actions: [NotificationBell(role: widget.role)],
      ),
      floatingActionButton: !_canAddPatient
          ? null
          : FloatingActionButton.extended(
              icon: const Icon(Icons.person_add_alt_1),
              label: const Text('Add Patient'),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) =>
                          PatientFormScreen(role: widget.role)),
                );
              },
            ),
      body: Column(
        children: [
          // search box
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search by name or Patient ID',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _search.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _search = '');
                        },
                      ),
              ),
              onChanged: (value) {
                setState(() => _search = value.trim().toLowerCase());
              },
            ),
          ),

          // patient list
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: sb.from('pesakit').stream(primaryKey: ['id_pesakit']),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text('Unable to load patients.'));
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs =
                    snapshot.data!.where((row) => _matches(row)).toList();

                // sort by name
                docs.sort((a, b) => (a['nama'] ?? '')
                    .toString()
                    .toLowerCase()
                    .compareTo((b['nama'] ?? '').toString().toLowerCase()));

                if (docs.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.groups_outlined,
                              size: 64, color: AppColors.textSecondary),
                          const SizedBox(height: 12),
                          Text(
                            _search.isEmpty
                                ? 'No patients yet'
                                : 'No patients match your search',
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          if (_search.isEmpty)
                            Text(
                              _canAddPatient
                                  ? 'Tap "Add Patient" to register a patient.'
                                  : 'Patients are registered by nurses.',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  color: AppColors.textSecondary),
                            ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  // extra bottom space so the button does not cover the last card
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                  itemCount: docs.length,
                  itemBuilder: (context, i) {
                    final data = docs[i];
                    return _PatientCard(
                      data: data,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                PatientDetailScreen(
                                    patientId: data['id_pesakit'] as String, role: widget.role),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _PatientCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final VoidCallback onTap;

  const _PatientCard({required this.data, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const CircleAvatar(
                backgroundColor: AppColors.surfaceLight,
                child: Icon(Icons.person_outline, color: AppColors.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      (data['nama'] ?? '-').toString(),
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 16),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'ID: ${data['no_mrn'] ?? '-'}  •  '
                      '${patientAge(data)} y  •  ${data['jantina'] ?? '-'}',
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
