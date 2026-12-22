import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/patient_labels.dart'; // dobToText, formatDob (dd/mm/yyyy)
import 'language_switch.dart';
import 'public_strings.dart';
import 'screening_result_screen.dart'; // IncompleteNote
import 'screening_rules.dart';
import 'screening_summary.dart';

// Screening report: one white sheet, like a short document.
// Nothing is saved or sent; the user can take a screenshot.
// The report uses the full labels (with the part in brackets).
class ScreeningReportScreen extends StatelessWidget {
  final ScreeningSummary summary;

  const ScreeningReportScreen({super.key, required this.summary});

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

    // redraw in the new language when the switch is used
    return ValueListenableBuilder<Lang>(
      valueListenable: publicLang,
      builder: (context, lang, _) {
        final uncertain = s.uncertain;
        final incomplete = s.outcome.isIncomplete;
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: PublicAppBarTitle(Txt.reportTitle.of(lang)),
            actions: const [LanguageSwitch()],
          ),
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
                        _ReportHeader(
                          heading: Txt.reportHeading.of(lang),
                          date:
                              '${Txt.screeningDate.of(lang)}: '
                              '${_date(s.screeningDate)}',
                        ),
                        divider,
                        _SectionTitle(Txt.personalDetails.of(lang)),
                        if (s.name.isNotEmpty)
                          _ReportRow(Txt.name.of(lang), s.name),
                        _ReportRow(
                          Txt.dateOfBirth.of(lang),
                          '${_date(s.dob)} '
                          '(${s.age}${Txt.yearsUnit.of(lang)})',
                        ),
                        _ReportRow(
                          Txt.sex.of(lang),
                          (s.sex == Sex.female ? Txt.female : Txt.male).of(
                            lang,
                          ),
                        ),
                        divider,
                        _SectionTitle(Txt.bodyMeasurements.of(lang)),
                        _ReportRow(
                          Txt.height.of(lang),
                          '${_number(s.heightCm)} cm',
                        ),
                        _ReportRow(
                          Txt.weight.of(lang),
                          '${_number(s.weightKg)} kg',
                        ),
                        _ReportRow(
                          Txt.bmi.of(lang),
                          '${s.bmi.toStringAsFixed(1)} kg/m²',
                        ),
                        _ReportRow(
                          Txt.waist.of(lang),
                          s.waistCm == null
                              ? Txt.notProvided.of(lang)
                              : '${_number(s.waistCm!)} cm',
                        ),
                        divider,
                        _SectionTitle(Txt.reportedSymptoms.of(lang)),
                        _BulletList(
                          items: s.symptoms,
                          emptyText: Txt.noneReported.of(lang),
                          lang: lang,
                        ),
                        divider,
                        _SectionTitle(Txt.identifiedRiskFactors.of(lang)),
                        _BulletList(
                          items: s.riskFactors,
                          emptyText: Txt.noneIdentified.of(lang),
                          lang: lang,
                        ),
                        // only when something is uncertain
                        if (uncertain.isNotEmpty) ...[
                          divider,
                          _SectionTitle(Txt.notSureOrMissing.of(lang)),
                          _BulletList(
                            items: uncertain,
                            emptyText: '',
                            lang: lang,
                          ),
                        ],
                        divider,
                        _SectionTitle(Txt.screeningRecommendation.of(lang)),
                        Text(
                          levelTitle(s.level, incomplete).of(lang),
                          style: _body.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          levelNextStep(s.level, incomplete).of(lang),
                          style: _body,
                        ),
                        if (showsIncompleteNote(s.level, incomplete)) ...[
                          const SizedBox(height: 8),
                          IncompleteNote(text: Txt.incompleteOther.of(lang)),
                        ],
                        divider,
                        Text(Txt.disclaimer.of(lang), style: _small),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    Txt.notSaved.of(lang),
                    textAlign: TextAlign.center,
                    style: _small,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// body text 14, small text 12 (the smallest sizes allowed)
const TextStyle _body = TextStyle(
  fontSize: 14,
  height: 1.35,
  color: AppColors.textPrimary,
);
const TextStyle _small = TextStyle(
  fontSize: 12,
  height: 1.35,
  color: AppColors.textSecondary,
);

// Header: app name, report title, screening date.
class _ReportHeader extends StatelessWidget {
  final String heading;
  final String date;

  const _ReportHeader({required this.heading, required this.date});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'DiaPredict',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          heading,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 2),
        Text(date, style: _small),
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
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: AppColors.primaryDark,
        ),
      ),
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
            child: Text(
              label,
              style: _body.copyWith(color: AppColors.textSecondary),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(flex: 3, child: Text(value, style: _body)),
        ],
      ),
    );
  }
}

// Bullet list, or a "none" text when empty.
// Full labels, so "(type unknown)" and the medical terms are kept.
class _BulletList extends StatelessWidget {
  final List<Tx> items;
  final String emptyText;
  final Lang lang;

  const _BulletList({
    required this.items,
    required this.emptyText,
    required this.lang,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return Text(emptyText, style: _body);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [for (final i in items) Text('• ${i.of(lang)}', style: _body)],
    );
  }
}
