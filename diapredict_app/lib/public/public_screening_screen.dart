import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/patient_labels.dart'; // dobToText, formatDob (same as Add Patient)
import '../utils/user_labels.dart'; // pendingColor (amber)
import 'calculate_age.dart';
import 'screening_rules.dart';

// Public self-check. No login, no database, no internet.
// Answers stay in memory and are gone when the screen is closed.
//
// The form has 4 steps, one page each. Only the current step is built,
// so the Form checks only the fields of that step.
class PublicScreeningScreen extends StatefulWidget {
  const PublicScreeningScreen({super.key});

  @override
  State<PublicScreeningScreen> createState() => _PublicScreeningScreenState();
}

class _PublicScreeningScreenState extends State<PublicScreeningScreen> {
  static const int _stepCount = 4;
  static const List<String> _titles = [
    'About you',
    'Health history',
    'Symptoms',
    'Risk factors',
  ];

  final _formKey = GlobalKey<FormState>();
  final _scroll = ScrollController();
  final _dobFieldKey = GlobalKey<FormFieldState<String>>();

  // Answers. They live here, so going back and forth keeps them.
  final _name = TextEditingController();
  final _dobText = TextEditingController(); // shows dd/mm/yyyy
  final _height = TextEditingController();
  final _weight = TextEditingController();
  final _waist = TextEditingController();
  DateTime? _dob;
  Sex? _sex;
  final Map<String, bool> _answers = {};

  int _step = 0; // 0 = step 1 ... 3 = step 4

  @override
  void dispose() {
    _scroll.dispose();
    _name.dispose();
    _dobText.dispose();
    _height.dispose();
    _weight.dispose();
    _waist.dispose();
    super.dispose();
  }

  // ---------- Helpers ----------

  // Women-only questions are shown only when "Female" is selected.
  List<Question> _visible(List<Question> questions) {
    return questions.where((q) => !q.womenOnly || _sex == Sex.female).toList();
  }

  String? _checkNumber(String? text, double min, double max,
      {bool optional = false}) {
    final value = (text ?? '').trim();
    if (value.isEmpty) return optional ? null : 'Required';
    final number = double.tryParse(value);
    if (number == null || number < min || number > max) {
      return 'Enter ${min.toInt()} to ${max.toInt()}';
    }
    return null;
  }

  // Today's date without the time, so the picker limits are whole days.
  DateTime _today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  // Calendar picker: no future dates, nothing more than 120 years ago.
  Future<void> _pickDob() async {
    final today = _today();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dob ?? DateTime(today.year - 40),
      firstDate: DateTime(today.year - 120, today.month, today.day),
      lastDate: today,
      helpText: 'Date of Birth',
    );
    if (picked == null) return;
    setState(() {
      _dob = picked;
      _dobText.text = formatDob(dobToText(picked));
    });
    // check the field again, so an old "please select" error disappears
    _dobFieldKey.currentState?.validate();
  }

  // ---------- Moving between steps ----------

  void _goToStep(int step) {
    setState(() => _step = step);
    // each new step starts at the top of the page
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  // "Next": check only this step. If something is missing, stay here and
  // scroll to the first missing item (its error is shown under it).
  void _next() {
    final invalid = _formKey.currentState!.validateGranularly();
    if (invalid.isNotEmpty) {
      Scrollable.ensureVisible(
        invalid.first.context,
        alignment: 0.1,
        duration: const Duration(milliseconds: 300),
      );
      return;
    }
    if (_step < _stepCount - 1) {
      _goToStep(_step + 1);
    } else {
      _showResult();
    }
  }

  void _back() => _goToStep(_step - 1);

  void _showResult() {
    final today = _today();
    final age = calculateAge(_dob!, today);
    final height = double.parse(_height.text.trim());
    final weight = double.parse(_weight.text.trim());
    final waist = double.tryParse(_waist.text.trim());

    final result = checkScreening(
      age: age,
      sex: _sex!,
      heightCm: height,
      weightKg: weight,
      waistCm: waist,
      answers: _answers,
    );

    // _visible() leaves out women-only questions for men
    final questions = [
      ..._visible(historyQuestions),
      ..._visible(symptomQuestions),
      ..._visible(riskFactorQuestions),
    ];

    // Summary for the clinic. It is only kept in memory, never saved.
    final summary = ScreeningSummary(
      name: _name.text.trim(),
      dob: _dob!,
      age: age,
      screeningDate: today,
      sex: _sex!,
      heightCm: height,
      weightKg: weight,
      waistCm: waist,
      yesAnswers: questions
          .where((q) => _answers[q.id] == true)
          .map((q) => q.text)
          .toList(),
    );

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            PublicScreeningResultScreen(result: result, summary: summary),
      ),
    );
  }

  // ---------- Small building blocks ----------

  // White card with an optional title.
  Widget _whiteCard({String? title, required List<Widget> children}) {
    return Card(
      color: AppColors.surface,
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (title != null) ...[
              Text(title, style: AppText.sectionTitle),
              const SizedBox(height: 16),
            ],
            ...children,
          ],
        ),
      ),
    );
  }

  // Number box. The rounded border comes from the app theme.
  Widget _numberField(TextEditingController controller, String label,
      IconData icon, String? Function(String?) validator,
      {String? helper}) {
    return TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        helperText: helper,
        helperMaxLines: 3,
        errorMaxLines: 2,
      ),
      validator: validator,
    );
  }

  // A row of equal-width choice buttons (Female/Male or Yes/No).
  // It is a FormField, so the Form can show "please choose" under it
  // just like a text box.
  Widget _choiceField<T>({
    required Key key,
    required T? value,
    required Map<String, T> options, // button label -> value
    required String errorText,
    required ValueChanged<T> onChanged,
  }) {
    return FormField<T>(
      key: key,
      initialValue: value,
      // after a tap the error disappears straight away
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: (v) => v == null ? errorText : null,
      builder: (field) {
        final buttons = <Widget>[];
        options.forEach((label, optionValue) {
          if (buttons.isNotEmpty) buttons.add(const SizedBox(width: 12));
          buttons.add(Expanded(
            child: _ChoiceButton(
              label: label,
              selected: field.value == optionValue,
              onTap: () {
                field.didChange(optionValue);
                onChanged(optionValue);
              },
            ),
          ));
        });
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: buttons),
            if (field.hasError)
              Padding(
                padding: const EdgeInsets.only(top: 6, left: 4),
                child: Text(
                  field.errorText!,
                  style: const TextStyle(color: AppColors.danger, fontSize: 13),
                ),
              ),
          ],
        );
      },
    );
  }

  // One question with Yes/No buttons under it.
  Widget _questionItem(Question q) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(q.text, style: AppText.fieldValue),
          const SizedBox(height: 10),
          _choiceField<bool>(
            key: ValueKey(q.id), // keeps each question's state separate
            value: _answers[q.id],
            options: const {'Yes': true, 'No': false},
            errorText: 'Please answer this question',
            onChanged: (v) => setState(() => _answers[q.id] = v),
          ),
        ],
      ),
    );
  }

  // "Step 1 of 4", the title and a progress bar.
  Widget _stepHeader() {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Step ${_step + 1} of $_stepCount', style: AppText.fieldLabel),
          const SizedBox(height: 4),
          Text(_titles[_step],
              style: Theme.of(context).textTheme.titleLarge),
          if (_step == 2) ...[
            const SizedBox(height: 4),
            const Text('Answer based on how you feel recently',
                style: AppText.helper),
          ],
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (_step + 1) / _stepCount,
              minHeight: 6,
              color: AppColors.primary,
              backgroundColor: AppColors.surfaceLight,
            ),
          ),
        ],
      ),
    );
  }

  // Green info card, shown on step 1 only.
  Widget _infoCard() {
    return Card(
      color: const Color(0xFFD7EDDF), // light green
      margin: const EdgeInsets.only(bottom: 16),
      child: const Padding(
        padding: EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info_outline, color: AppColors.primary),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Find out whether a diabetes blood test is recommended for '
                    'you. This is not a diagnosis. Your answers are not saved.',
                    style: TextStyle(height: 1.35, color: AppColors.textPrimary),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'If you are pregnant, please ask your antenatal clinic '
                    'instead.',
                    style: AppText.helper,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- The 4 steps ----------

  // Step 1: personal details and body measurements
  Widget _aboutYouStep() {
    final height = _numberField(_height, 'Height (cm)', Icons.height,
        (t) => _checkNumber(t, 100, 250));
    final weight = _numberField(_weight, 'Weight (kg)',
        Icons.monitor_weight_outlined, (t) => _checkNumber(t, 20, 300));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _infoCard(),
        _whiteCard(title: 'Personal details', children: [
          // full name (required, spaces trimmed)
          TextFormField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Full name',
              prefixIcon: Icon(Icons.person_outline),
            ),
            validator: (text) {
              if ((text ?? '').trim().isEmpty) {
                return 'Please enter your full name';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          // date of birth (picked from a calendar, like Add Patient)
          TextFormField(
            key: _dobFieldKey,
            controller: _dobText,
            readOnly: true,
            onTap: _pickDob,
            decoration: InputDecoration(
              labelText: 'Date of Birth',
              prefixIcon: const Icon(Icons.cake_outlined),
              suffixIcon: const Icon(Icons.calendar_month_outlined),
              helperText: _dob == null
                  ? null
                  : 'Age: ${calculateAge(_dob!, _today())} years (calculated)',
            ),
            validator: (_) {
              if (_dob == null) return 'Please select your date of birth';
              return null;
            },
          ),
          const SizedBox(height: 16),
          const Text('Sex', style: AppText.fieldLabel),
          const SizedBox(height: 8),
          _choiceField<Sex>(
            key: const ValueKey('sex'),
            value: _sex,
            options: const {'Female': Sex.female, 'Male': Sex.male},
            errorText: 'Please select your sex',
            onChanged: (v) => setState(() => _sex = v),
          ),
        ]),
        _whiteCard(title: 'Body measurements', children: [
          // Height and weight side by side only if there is room.
          // On a small phone or with large text they are stacked.
          LayoutBuilder(builder: (context, constraints) {
            final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;
            final sideBySide = constraints.maxWidth >= 320 * textScale;
            if (sideBySide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: height),
                  const SizedBox(width: 12),
                  Expanded(child: weight),
                ],
              );
            }
            return Column(
              children: [height, const SizedBox(height: 16), weight],
            );
          }),
          const SizedBox(height: 16),
          _numberField(_waist, 'Waist (cm), optional', Icons.straighten,
              (t) => _checkNumber(t, 40, 200, optional: true),
              helper: 'Measure around your waist, if you have a tape'),
        ]),
      ],
    );
  }

  // Steps 2-4: one white card with thin dividers between questions
  Widget _questionsStep(List<Question> questions) {
    final items = <Widget>[];
    for (final q in _visible(questions)) {
      if (items.isNotEmpty) items.add(const Divider(height: 1));
      items.add(_questionItem(q));
    }
    return Card(
      color: AppColors.surface,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: items,
        ),
      ),
    );
  }

  Widget _currentStep() {
    switch (_step) {
      case 0:
        return _aboutYouStep();
      case 1:
        return _questionsStep(historyQuestions);
      case 2:
        return _questionsStep(symptomQuestions);
      default:
        return _questionsStep(riskFactorQuestions);
    }
  }

  // Fixed bottom bar: Back (not on step 1) and Next / See my result.
  Widget _bottomBar() {
    final isLast = _step == _stepCount - 1;
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Row(
            children: [
              if (_step > 0) ...[
                Expanded(
                  child: OutlinedButton(
                    onPressed: _back,
                    style: OutlinedButton.styleFrom(
                      backgroundColor: AppColors.surface,
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                    ),
                    child: const Text('Back', textAlign: TextAlign.center),
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: FilledButton(
                  onPressed: _next,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                  ),
                  child: Text(isLast ? 'See my result' : 'Next',
                      textAlign: TextAlign.center),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Phone back button: go to the previous step.
    // On step 1 it is allowed to leave the self-check.
    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Diabetes Self-Check')),
        bottomNavigationBar: _bottomBar(),
        body: SafeArea(
          child: Form(
            key: _formKey,
            // Not a ListView: a ListView can skip validating off-screen fields.
            child: SingleChildScrollView(
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _stepHeader(),
                  _currentStep(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// One equal-width choice button. Colours are set here on purpose, so they
// do not change with the phone's dark mode.
//   selected:     solid green, white text, check icon
//   not selected: white, dark text, green outline
class _ChoiceButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ChoiceButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        backgroundColor: selected ? AppColors.primary : AppColors.surface,
        foregroundColor: selected ? Colors.white : AppColors.textPrimary,
        side: const BorderSide(color: AppColors.primary, width: 1.5),
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (selected) ...[
            const Icon(Icons.check, size: 20, color: Colors.white),
            const SizedBox(width: 6),
          ],
          Flexible(child: Text(label, textAlign: TextAlign.center)),
        ],
      ),
    );
  }
}

// What the user entered, shown on the result screen for the clinic.
// Plain object in memory only: nothing here is saved, logged or sent.
class ScreeningSummary {
  final String name;
  final DateTime dob;
  final int age;
  final DateTime screeningDate;
  final Sex sex;
  final double heightCm;
  final double weightKg;
  final double? waistCm; // null when not entered
  final List<String> yesAnswers; // text of questions answered "Yes"

  const ScreeningSummary({
    required this.name,
    required this.dob,
    required this.age,
    required this.screeningDate,
    required this.sex,
    required this.heightCm,
    required this.weightKg,
    required this.waistCm,
    required this.yesAnswers,
  });
}

class PublicScreeningResultScreen extends StatelessWidget {
  final ScreeningResult result;
  final ScreeningSummary summary;

  const PublicScreeningResultScreen(
      {super.key, required this.result, required this.summary});

  // Colour shows meaning, but there is always an icon and a title too:
  // red = see a clinic now, amber = test recommended, grey = information only.
  // Never green, so no result looks like "all clear".
  Color _levelColor(ScreeningLevel level) {
    switch (level) {
      case ScreeningLevel.hasSymptoms:
        return AppColors.danger;
      case ScreeningLevel.meetsCriteria:
      case ScreeningLevel.ageOnly:
        return pendingColor;
      case ScreeningLevel.noCriteria:
      case ScreeningLevel.underAge:
      case ScreeningLevel.alreadyDiagnosed:
        return AppColors.textSecondary; // neutral grey
    }
  }

  IconData _levelIcon(ScreeningLevel level) {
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

  // 170.0 -> '170', 65.5 -> '65.5'
  String _number(double value) {
    return value == value.roundToDouble()
        ? value.toInt().toString()
        : value.toString();
  }

  // 1. Result card: icon, title and advice
  Widget _resultCard(BuildContext context) {
    final color = _levelColor(result.level);
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Color.alphaBlend(
            color.withValues(alpha: 0.12), AppColors.surface),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(_levelIcon(result.level), color: color, size: 30),
              const SizedBox(width: 12),
              Expanded(
                child: Text(result.title,
                    style: textTheme.titleLarge
                        ?.copyWith(color: AppColors.textPrimary)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(result.advice,
              style: textTheme.bodyLarge
                  ?.copyWith(height: 1.4, color: AppColors.textPrimary)),
        ],
      ),
    );
  }

  // 2. Why you got this result
  Widget _reasonsCard() {
    return Card(
      color: AppColors.surface,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Why you got this result', style: AppText.sectionTitle),
            const SizedBox(height: 8),
            ...result.reasons.map((r) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text('• $r',
                      style: const TextStyle(color: AppColors.textPrimary)),
                )),
          ],
        ),
      ),
    );
  }

  // One "label: value" line in the summary card.
  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 2, child: Text(label, style: AppText.helper)),
          const SizedBox(width: 8),
          Expanded(flex: 3, child: Text(value, style: AppText.fieldValue)),
        ],
      ),
    );
  }

  // 3. Summary to show your clinic
  Widget _summaryCard() {
    final s = summary;
    return Card(
      color: AppColors.surface,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Summary to show your clinic',
                style: AppText.sectionTitle),
            const SizedBox(height: 12),
            _row('Full name', s.name),
            _row('Date of birth', formatDob(dobToText(s.dob))),
            _row('Age', '${s.age} years'),
            _row('Date of screening', formatDob(dobToText(s.screeningDate))),
            _row('Sex', s.sex == Sex.female ? 'Female' : 'Male'),
            _row('Height', '${_number(s.heightCm)} cm'),
            _row('Weight', '${_number(s.weightKg)} kg'),
            _row('BMI', calculateBmi(s.heightCm, s.weightKg).toStringAsFixed(1)),
            if (s.waistCm != null) _row('Waist', '${_number(s.waistCm!)} cm'),
            const SizedBox(height: 8),
            const Text('Answered Yes', style: AppText.helper),
            const SizedBox(height: 4),
            if (s.yesAnswers.isEmpty)
              const Text('None', style: TextStyle(color: AppColors.textPrimary))
            else
              ...s.yesAnswers.map((q) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text('• $q',
                        style: const TextStyle(color: AppColors.textPrimary)),
                  )),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Your Result')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _resultCard(context),
              if (result.reasons.isNotEmpty) ...[
                const SizedBox(height: 12),
                _reasonsCard(),
              ],
              const SizedBox(height: 12),
              _summaryCard(),
              const SizedBox(height: 8),
              // 4. not-saved note
              const Text(
                'This summary is not saved. Take a screenshot if you want to '
                'show it at a clinic.',
                style: AppText.helper,
              ),
              const SizedBox(height: 16),
              // 5. not a diagnosis + source
              const Text(
                'This is not a diagnosis. Diabetes can only be confirmed by '
                'laboratory tests. The questions are adapted from the '
                'Malaysian CPG for Type 2 Diabetes, 6th edition (2020).',
                style: AppText.helper,
              ),
              const SizedBox(height: 24),
              // 6. buttons
              OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: OutlinedButton.styleFrom(
                  backgroundColor: AppColors.surface,
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary),
                ),
                child: const Text('Back to my answers'),
              ),
              const SizedBox(height: 12),
              // Finish: close the result and the form, back to the login
              // screen. The form is closed, so all answers are cleared.
              FilledButton(
                onPressed: () =>
                    Navigator.of(context).popUntil((route) => route.isFirst),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Finish'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
