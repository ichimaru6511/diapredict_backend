import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/patient_labels.dart'; // dobToText, formatDob (dd/mm/yyyy)
import 'screening_labels.dart';
import 'screening_rules.dart';
import 'screening_summary.dart';

// Screening report: one white sheet, like a short document.
// Nothing is saved or sent; the user can take a screenshot.
class ScreeningReportScreen extends StatelessWidget {
  final ScreeningResult result;
  final ScreeningSummary summary;

  const ScreeningReportScreen(
      {super.key, required this.result, required this.summary});

  static const String _disclaimer =
      'Based on self-reported information. This is not a diagnosis. '
      'Laboratory tests are needed to confirm diabetes. Adapted from the '
      'Malaysian CPG for Type 2 Diabetes, 6th edition (2020).';

  // 170.0 -> '170', 65.5 -> '65.5'
  String _number(double value) {
    return value == value.roundToDouble()
        ? value.toInt().toString()
        : value.toString();
  }

  String _date(DateTime d) => formatDob(dobToText(d));

  @override
  Widget build(BuildContext context) {
    final s = summary;
    const divider = Divider(height: 14, color: AppColors.border);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Screening Report')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // the white sheet
              Container(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _ReportHeader(date: _date(s.screeningDate)),
                    divider,
                    const _SectionTitle('Personal Details'),
                    if (s.name.isNotEmpty) _ReportRow('Name', s.name),
                    _ReportRow('Date of birth',
                        '${_date(s.dob)} (${s.age} years)'),
                    _ReportRow('Sex', s.sex == Sex.female ? 'Female' : 'Male'),
                    divider,
                    const _SectionTitle('Measurements'),
                    _ReportRow('Height', '${_number(s.heightCm)} cm'),
                    _ReportRow('Weight', '${_number(s.weightKg)} kg'),
                    _ReportRow('BMI', '${s.bmi.toStringAsFixed(1)} kg/m²'),
                    if (s.waistCm != null)
                      _ReportRow('Waist', '${_number(s.waistCm!)} cm'),
                    divider,
                    const _SectionTitle('Reported Symptoms'),
                    _BulletList(items: s.symptoms, emptyText: noneReported),
                    divider,
                    const _SectionTitle('Identified Risk Factors'),
                    _BulletList(
                        items: s.riskFactors, emptyText: noneIdentified),
                    divider,
                    const _SectionTitle('Screening Recommendation'),
                    Text(result.title,
                        style: _body.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(nextSteps[result.level]!, style: _body),
                    divider,
                    const Text(_disclaimer, style: _small),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Not saved or sent. Take a screenshot if you wish to share it.',
                textAlign: TextAlign.center,
                style: _small,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// body text 14, small text 12 (the smallest sizes allowed)
const TextStyle _body =
    TextStyle(fontSize: 14, height: 1.35, color: AppColors.textPrimary);
const TextStyle _small =
    TextStyle(fontSize: 12, height: 1.35, color: AppColors.textSecondary);

// Header: app name, report title, screening date.
class _ReportHeader extends StatelessWidget {
  final String date;

  const _ReportHeader({required this.date});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('DiaPredict',
            style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.primary)),
        const SizedBox(height: 2),
        const Text('Diabetes Self-Screening Report',
            style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary)),
        const SizedBox(height: 2),
        Text('Screening date: $date', style: _small),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;

  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Text(text,
          style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryDark)),
    );
  }
}

// "Label     value" on one line; long values wrap.
class _ReportRow extends StatelessWidget {
  final String label;
  final String value;

  const _ReportRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
              flex: 2,
              child: Text(label,
                  style: _body.copyWith(color: AppColors.textSecondary))),
          const SizedBox(width: 8),
          Expanded(flex: 3, child: Text(value, style: _body)),
        ],
      ),
    );
  }
}

// Bullet list, or a "none" text when empty.
class _BulletList extends StatelessWidget {
  final List<String> items;
  final String emptyText;

  const _BulletList({required this.items, required this.emptyText});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return Text(emptyText, style: _body);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: items.map((i) => Text('• $i', style: _body)).toList(),
    );
  }
}
