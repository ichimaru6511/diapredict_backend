import 'package:flutter/material.dart';
import '../services/supa.dart';

import '../theme/app_theme.dart';

// Helpers to show user roles, statuses and dates in a readable way.

const Color pendingColor = Color(0xFFF5B942); // amber

String roleLabel(String? role) {
  switch (role) {
    case 'doktor':
      return 'Doctor';
    case 'jururawat':
      return 'Nurse';
    case 'pentadbir':
      return 'Administrator';
    default:
      return '-';
  }
}

String statusLabel(String? status) {
  switch (status) {
    case 'menunggu':
      return 'Pending';
    case 'diluluskan':
      return 'Approved';
    case 'ditolak':
      return 'Rejected';
    case 'dinyahaktif':
      return 'Deactivated';
    default:
      return status ?? '-';
  }
}

Color statusColor(String? status) {
  switch (status) {
    case 'menunggu':
      return pendingColor;
    case 'diluluskan':
      return AppColors.accentGreen;
    case 'ditolak':
      return AppColors.danger;
    default:
      return AppColors.textSecondary;
  }
}

// label for the registration number, based on the role
String registrationLabel(String? role) {
  if (role == 'doktor') return 'MMC Registration Number';
  if (role == 'jururawat') return 'Nursing Registration Number';
  return 'Registration Number';
}

// registration body of each role (doctors: MMC, nurses: LJM)
String registrationTypeOf(String? role) =>
    role == 'doktor' ? 'MMC' : (role == 'jururawat' ? 'LJM' : '');

// full name of the professional registration body
String registrationTypeLabel(String? type) {
  switch (type) {
    case 'MMC':
      return 'Malaysian Medical Council (MMC)';
    case 'LJM':
      return 'Nursing Board Malaysia';
    default:
      return (type == null || type.isEmpty) ? '-' : type;
  }
}

// database timestamp -> "dd/mm/yyyy"
String formatDate(dynamic value) {
  final d = toDateTime(value);
  if (d != null) {
    final day = d.day.toString().padLeft(2, '0');
    final month = d.month.toString().padLeft(2, '0');
    return '$day/$month/${d.year}';
  }
  return '-';
}
