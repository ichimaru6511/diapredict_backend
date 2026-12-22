import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/user_labels.dart'; // pendingColor (amber)
import 'screening_labels.dart';
import 'screening_report_screen.dart';
import 'screening_rules.dart';
import 'screening_summary.dart';

// Screening result page. The back arrow returns to the answers (kept).
// Colours are set explicitly so they stay readable in dark mode.
class ScreeningResultScreen extends StatelessWidget {
  final ScreeningResult result;
  final ScreeningSummary summary;

  const ScreeningResultScreen(
      {super.key, required this.result, required this.summary});

  // For these two levels the self-check does not apply,
  // so only the card, Next Step and Exit are shown.
  bool get _notApplicable =>
      result.level == ScreeningLevel.alreadyDiagnosed ||
      result.level == ScreeningLevel.underAge;

  // Exit: back to the login screen. The form is closed,
  // so all answers are cleared from memory.
  void _exit(BuildContext context) {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  void _openReport(BuildContext context) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => ScreeningReportScreen(result: result, summary: summary),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Screening Result')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _RecommendationCard(result: result),
              if (!_notApplicable) ...[
                const SizedBox(height: 20),
                _HealthProfile(summary: summary),
                const SizedBox(height: 20),
                _ChipSection(
                  title: 'Reported Symptoms',
                  labels: summary.symptoms,
                  emptyText: noneReported,
                ),
                const SizedBox(height: 16),
                _ChipSection(
                  title: 'Identified Risk Factors',
                  labels: summary.riskFactors,
                  emptyText: noneIdentified,
                ),
              ],
              const SizedBox(height: 20),
              const Text('Next Step', style: AppText.sectionTitle),
              const SizedBox(height: 6),
              Text(nextSteps[result.level]!, style: _bodyText),
              if (result.level == ScreeningLevel.hasSymptoms) ...[
                const SizedBox(height: 12),
                const _UrgentLine(),
              ],
              const SizedBox(height: 24),
              if (!_notApplicable)
                FilledButton(
                  onPressed: () => _openReport(context),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('View Screening Report',
                      textAlign: TextAlign.center),
                ),
              const SizedBox(height: 4),
              TextButton(
                onPressed: () => _exit(context),
                style: TextButton.styleFrom(foregroundColor: AppColors.primary),
                child: const Text('Exit Self-Check'),
              ),
              if (!_notApplicable) ...[
                const SizedBox(height: 8),
                const Text(notDiagnosisText,
                    textAlign: TextAlign.center, style: _smallMuted),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

const TextStyle _bodyText =
    TextStyle(fontSize: 15, height: 1.4, color: AppColors.textPrimary);
const TextStyle _smallMuted =
    TextStyle(fontSize: 13, color: AppColors.textSecondary);

// 1. The only coloured card: icon, title and one short message.
//    Soft amber = a blood test is advised, neutral grey = information.
//    Never green, so no result looks like "all clear".
class _RecommendationCard extends StatelessWidget {
  final ScreeningResult result;

  const _RecommendationCard({required this.result});

  bool get _isAmber =>
      result.level == ScreeningLevel.hasSymptoms ||
      result.level == ScreeningLevel.meetsCriteria ||
      result.level == ScreeningLevel.ageOnly;

  IconData get _icon {
    switch (result.level) {
      case ScreeningLevel.hasSymptoms:
        return Icons.error_outline;
      case ScreeningLevel.meetsCriteria:
      case ScreeningLevel.ageOnly:
        return Icons.warning_amber_rounded;
      case ScreeningLevel.alreadyDiagnosed:
        return Icons.medical_services_outlined;
      case ScreeningLevel.noCriteria:
      case ScreeningLevel.underAge:
        return Icons.info_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    final border = _isAmber ? pendingColor : const Color(0xFFC7D0CA);
    final background = _isAmber
        ? Color.alphaBlend(pendingColor.withValues(alpha: 0.16), Colors.white)
        : const Color(0xFFF0F3F1);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border, width: 1.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(_icon, size: 24, color: AppColors.textPrimary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(result.title,
                    style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary)),
                const SizedBox(height: 4),
                Text(resultMessages[result.level]!, style: _bodyText),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// 2. Health profile: Age | Sex | BMI in one row with thin dividers.
class _HealthProfile extends StatelessWidget {
  final ScreeningSummary summary;

  const _HealthProfile({required this.summary});

  @override
  Widget build(BuildContext context) {
    const divider = VerticalDivider(width: 1, color: AppColors.border);
    return IntrinsicHeight(
      child: Row(
        children: [
          Expanded(
              child: _ProfileValue(
                  value: '${summary.age}', unit: ' years', label: 'Age')),
          divider,
          Expanded(
              child: _ProfileValue(
                  value: summary.sex == Sex.female ? 'Female' : 'Male',
                  label: 'Sex')),
          divider,
          Expanded(
              child: _ProfileValue(
                  value: summary.bmi.toStringAsFixed(1),
                  unit: ' kg/m²',
                  label: 'BMI')),
        ],
      ),
    );
  }
}

// One part of the profile: big value, smaller unit, muted label below.
class _ProfileValue extends StatelessWidget {
  final String value;
  final String unit;
  final String label;

  const _ProfileValue({required this.value, this.unit = '', required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      child: Column(
        children: [
          // scaleDown keeps the value on one line on small screens
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text.rich(
              TextSpan(children: [
                TextSpan(
                    text: value,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w700)),
                TextSpan(text: unit, style: const TextStyle(fontSize: 13)),
              ]),
              style: const TextStyle(color: AppColors.textPrimary),
              maxLines: 1,
            ),
          ),
          const SizedBox(height: 2),
          Text(label, style: _smallMuted, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

// 3 and 4. A title with short labels as chips, or a "none" text.
class _ChipSection extends StatelessWidget {
  final String title;
  final List<String> labels;
  final String emptyText;

  const _ChipSection(
      {required this.title, required this.labels, required this.emptyText});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppText.sectionTitle),
        const SizedBox(height: 8),
        if (labels.isEmpty)
          Text(emptyText, style: _bodyText)
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: labels.map((l) => _LabelChip(label: l)).toList(),
          ),
      ],
    );
  }
}

// A simple chip. Long text wraps instead of overflowing.
class _LabelChip extends StatelessWidget {
  final String label;

  const _LabelChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFC7D8CD)),
      ),
      child: Text(label,
          style: const TextStyle(fontSize: 14, color: AppColors.textPrimary)),
    );
  }
}

// 6. hasSymptoms only: small red icon and line.
class _UrgentLine extends StatelessWidget {
  const _UrgentLine();

  @override
  Widget build(BuildContext context) {
    return const Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.local_hospital_outlined, size: 20, color: AppColors.danger),
        SizedBox(width: 8),
        Expanded(
          child: Text(veryUnwellText,
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.danger)),
        ),
      ],
    );
  }
}
