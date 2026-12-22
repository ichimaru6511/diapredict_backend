import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/user_labels.dart'; // pendingColor (amber)
import 'language_switch.dart';
import 'public_strings.dart';
import 'screening_report_screen.dart';
import 'screening_rules.dart';
import 'screening_summary.dart';

// Screening result page. The back arrow returns to the answers (kept).
// Colours are set explicitly so they stay readable in dark mode.
class ScreeningResultScreen extends StatelessWidget {
  final ScreeningSummary summary;

  const ScreeningResultScreen({super.key, required this.summary});

  // For these two levels the self-check does not apply,
  // so only the card, Next Step and Exit are shown.
  bool get _notApplicable =>
      summary.level == ScreeningLevel.alreadyDiagnosed ||
      summary.level == ScreeningLevel.underAge;

  // Exit: back to the login screen. The form is closed,
  // so all answers are cleared from memory.
  void _exit(BuildContext context) {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  void _openReport(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ScreeningReportScreen(summary: summary),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // redraw in the new language when the switch is used
    return ValueListenableBuilder<Lang>(
      valueListenable: publicLang,
      builder: (context, lang, _) {
        final level = summary.level;
        final incomplete = summary.outcome.isIncomplete;
        final uncertain = summary.uncertain;
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: PublicAppBarTitle(Txt.resultTitle.of(lang)),
            actions: const [LanguageSwitch()],
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _RecommendationCard(
                    level: level,
                    isIncomplete: incomplete,
                    lang: lang,
                  ),
                  if (showsIncompleteNote(level, incomplete)) ...[
                    const SizedBox(height: 8),
                    IncompleteNote(text: Txt.incompleteOther.of(lang)),
                  ],
                  if (!_notApplicable) ...[
                    const SizedBox(height: 20),
                    _HealthProfile(summary: summary, lang: lang),
                    const SizedBox(height: 20),
                    _ChipSection(
                      title: Txt.reportedSymptoms.of(lang),
                      labels: summary.symptoms,
                      emptyText: Txt.noneReported.of(lang),
                      lang: lang,
                    ),
                    const SizedBox(height: 16),
                    _ChipSection(
                      title: Txt.identifiedRiskFactors.of(lang),
                      labels: summary.riskFactors,
                      emptyText: Txt.noneIdentified.of(lang),
                      lang: lang,
                    ),
                    // only when something is uncertain
                    if (uncertain.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      _ChipSection(
                        title: Txt.notSureOrMissing.of(lang),
                        labels: uncertain,
                        emptyText: '',
                        lang: lang,
                      ),
                    ],
                  ],
                  const SizedBox(height: 20),
                  Text(Txt.nextStep.of(lang), style: AppText.sectionTitle),
                  const SizedBox(height: 6),
                  Text(
                    levelNextStep(level, incomplete).of(lang),
                    style: _bodyText,
                  ),
                  if (level == ScreeningLevel.hasSymptoms) ...[
                    const SizedBox(height: 12),
                    _UrgentLine(text: Txt.veryUnwell.of(lang)),
                  ],
                  const SizedBox(height: 24),
                  if (!_notApplicable)
                    FilledButton(
                      onPressed: () => _openReport(context),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                      ),
                      child: Text(
                        Txt.viewReport.of(lang),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  const SizedBox(height: 4),
                  TextButton(
                    onPressed: () => _exit(context),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.primary,
                    ),
                    child: Text(Txt.exit.of(lang)),
                  ),
                  if (!_notApplicable) ...[
                    const SizedBox(height: 8),
                    Text(
                      Txt.notDiagnosis.of(lang),
                      textAlign: TextAlign.center,
                      style: _smallMuted,
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

const TextStyle _bodyText = TextStyle(
  fontSize: 15,
  height: 1.4,
  color: AppColors.textPrimary,
);
const TextStyle _smallMuted = TextStyle(
  fontSize: 13,
  color: AppColors.textSecondary,
);

// 1. The only coloured card: icon, title and one short message.
//    Soft amber = a blood test is advised, neutral grey = information.
//    Never green, so no result looks like "all clear".
class _RecommendationCard extends StatelessWidget {
  final ScreeningLevel level;
  final bool isIncomplete; // changes only the text, not the colour
  final Lang lang;

  const _RecommendationCard({
    required this.level,
    required this.isIncomplete,
    required this.lang,
  });

  bool get _isAmber =>
      level == ScreeningLevel.hasSymptoms ||
      level == ScreeningLevel.meetsCriteria ||
      level == ScreeningLevel.ageOnly;

  IconData get _icon {
    switch (level) {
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
                Text(
                  levelTitle(level, isIncomplete).of(lang),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  levelMessage(level, isIncomplete).of(lang),
                  style: _bodyText,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// "This result may be incomplete ..." with an info icon.
// Calm blue-grey, so it does not look like an error.
// Also used on the report page.
class IncompleteNote extends StatelessWidget {
  final String text;

  const IncompleteNote({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFEEF3F8),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFC9D6E3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, size: 20, color: Color(0xFF3B5B7A)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 14,
                height: 1.35,
                color: AppColors.textPrimary,
              ),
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
  final Lang lang;

  const _HealthProfile({required this.summary, required this.lang});

  @override
  Widget build(BuildContext context) {
    const divider = VerticalDivider(width: 1, color: AppColors.border);
    return IntrinsicHeight(
      child: Row(
        children: [
          Expanded(
            child: _ProfileValue(
              value: '${summary.age}',
              unit: Txt.yearsUnit.of(lang),
              label: Txt.age.of(lang),
            ),
          ),
          divider,
          Expanded(
            child: _ProfileValue(
              value: (summary.sex == Sex.female ? Txt.female : Txt.male).of(
                lang,
              ),
              label: Txt.sex.of(lang),
            ),
          ),
          divider,
          Expanded(
            child: _ProfileValue(
              value: summary.bmi.toStringAsFixed(1),
              unit: ' kg/m²',
              label: Txt.bmi.of(lang),
            ),
          ),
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

  const _ProfileValue({
    required this.value,
    this.unit = '',
    required this.label,
  });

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
              TextSpan(
                children: [
                  TextSpan(
                    text: value,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  TextSpan(text: unit, style: const TextStyle(fontSize: 13)),
                ],
              ),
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

// A title with labels as chips, or a "none" text.
// Chips use the label without the part in brackets (see chipText).
class _ChipSection extends StatelessWidget {
  final String title;
  final List<Tx> labels;
  final String emptyText;
  final Lang lang;

  const _ChipSection({
    required this.title,
    required this.labels,
    required this.emptyText,
    required this.lang,
  });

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
            children: [
              for (final l in labels) _LabelChip(label: chipText(l, lang)),
            ],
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
      child: Text(
        label,
        style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
      ),
    );
  }
}

// hasSymptoms only: small red icon and line.
class _UrgentLine extends StatelessWidget {
  final String text;

  const _UrgentLine({required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(
          Icons.local_hospital_outlined,
          size: 20,
          color: AppColors.danger,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.danger,
            ),
          ),
        ),
      ],
    );
  }
}
