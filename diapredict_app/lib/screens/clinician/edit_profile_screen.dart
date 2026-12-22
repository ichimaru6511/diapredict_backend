import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../theme/app_theme.dart';
import '../../utils/user_labels.dart';
import '../../services/supa.dart';

// Edit Profile for Doctors and Nurses.
// Editable: name, workplace, department, no_telefon.
// Read-only (shown greyed out): email, role, registration type/number, status.
class EditProfileScreen extends StatefulWidget {
  final Map<String, dynamic> data; // current users/{uid} document
  const EditProfileScreen({super.key, required this.data});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _workplace;
  late final TextEditingController _department;
  late final TextEditingController _phone;
  bool _saving = false;

  String _text(String key) => (widget.data[key] ?? '').toString();

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: _text('nama'));
    _workplace = TextEditingController(text: _text('tempat_kerja'));
    _department = TextEditingController(text: _text('jabatan'));
    _phone = TextEditingController(text: _text('no_telefon'));
  }

  @override
  void dispose() {
    _name.dispose();
    _workplace.dispose();
    _department.dispose();
    _phone.dispose();
    super.dispose();
  }

  String? _validateName(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Full name is required' : null;

  // optional; if filled: digits, spaces, + or - only, 9 to 15 digits
  String? _validatePhone(String? v) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return null;
    if (!RegExp(r'^\+?[0-9 \-]+$').hasMatch(t)) {
      return 'Use digits only (e.g. 012-3456789)';
    }
    final digits = t.replaceAll(RegExp(r'[^0-9]'), '').length;
    if (digits < 9 || digits > 15) return 'Enter a valid phone number';
    return null;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final name = _name.text.trim();
    try {
      // users may change only these four fields. The database function also
      // updates the name nurses see in the doctor list and writes
      // 'profile_updated' to the activity log.
      await sb.rpc('kemaskini_profil_saya', params: {
        'p_nama': name,
        'p_tempat_kerja': _workplace.text.trim(),
        'p_jabatan': _department.text.trim(),
        'p_no_telefon': _phone.text.trim(),
      });
      // keep the name in the login account up to date as well
      await sb.auth.updateUser(UserAttributes(data: {'nama': name}));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated.')),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not update profile (${errorText(e)}).')),
      );
    }
  }


  Widget _sectionTitle(String text, {String? helper}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(text, style: AppText.sectionTitle),
          if (helper != null) ...[
            const SizedBox(height: 4),
            Text(helper, style: AppText.helper),
          ],
        ],
      ),
    );
  }

  // greyed-out, locked field (cannot be edited)
  Widget _readOnly(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        initialValue: value.isEmpty ? '-' : value,
        enabled: false,
        style: const TextStyle(fontSize: 16, color: AppColors.textSecondary),
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: const Color(0xFFF0F2F1),
          suffixIcon: const Icon(Icons.lock_outline,
              size: 20, color: AppColors.textSecondary),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final role = widget.data['peranan'] as String?;

    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            // ---------- editable ----------
            _sectionTitle('Editable Information'),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Full Name *',
                prefixIcon: Icon(Icons.person_outline),
              ),
              validator: _validateName,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _workplace,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Workplace / Hospital',
                prefixIcon: Icon(Icons.local_hospital_outlined),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _department,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Department / Unit',
                hintText: 'e.g. Medical Outpatient Clinic',
                prefixIcon: Icon(Icons.apartment_outlined),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Phone Number',
                hintText: 'e.g. 012-3456789',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
              validator: _validatePhone,
            ),

            // ---------- read-only ----------
            _sectionTitle('Account Information',
                helper: 'These details cannot be edited. '
                    'Contact the administrator if they are incorrect.'),
            _readOnly('Email', _text('emel')),
            _readOnly('Role', roleLabel(role)),
            _readOnly('Professional Registration Type',
                registrationTypeLabel(registrationTypeOf(role))),
            _readOnly(registrationLabel(role), _text('no_pendaftaran')),
            _readOnly('Account Status', statusLabel(_text('status'))),

            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.save_outlined),
              label: const Text('Save Changes'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: _saving ? null : () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
          ],
        ),
      ),
    );
  }
}
