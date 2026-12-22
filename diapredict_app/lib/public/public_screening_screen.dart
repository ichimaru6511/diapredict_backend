import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../theme/app_theme.dart';
import '../utils/patient_labels.dart'; // dobToText, formatDob (same as Add Patient)
import 'calculate_age.dart';
import 'language_switch.dart';
import 'public_strings.dart';
import 'screening_answers.dart';
import 'screening_result_screen.dart';
import 'screening_rules.dart';
import 'screening_summary.dart';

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

  // Allowed number ranges: (min, max). Used by the check and its message.
  static const _ranges = {
    'height': (100, 250),
    'weight': (20, 300),
    'waist': (40, 200),
  };

  final _formKey = GlobalKey<FormState>();
  final _scroll = ScrollController();
  final _dobFieldKey = GlobalKey<FormFieldState<String>>();
  // One key per question, so Next can scroll to the whole question
  // (its text is above the answer buttons).
  final Map<String, GlobalKey> _questionKeys = {};

  // Answers. They live here, so going back and forth (and switching
  // language) keeps them.
  final _name = TextEditingController();
  final _dobText = TextEditingController(); // shows dd/mm/yyyy
  final _height = TextEditingController();
  final _weight = TextEditingController();
  final _waist = TextEditingController();
  DateTime? _dob;
  Sex? _sex;
  final Map<String, Answer> _answers = {}; // by question id

  int _step = 0; // 0 = step 1 ... 3 = step 4

  // True after Next found a problem on this step. From then on every
  // field is checked again while the user types, so a fixed field loses
  // its error at once. Before Next, no errors are shown.
  bool _showErrors = false;

  // current language (the whole screen is redrawn when it changes)
  Lang get _lang => publicLang.value;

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
    return questions.where((q) => appliesTo(q, _sex ?? Sex.female)).toList();
  }

  // Today's date without the time, so the picker limits are whole days.
  DateTime _today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  // Validators return an error CODE, not text. The text is looked up in
  // the current language when the error is drawn, so an error already on
  // screen changes language too.
  String? _checkNumber(String? text, String code, {bool optional = false}) {
    final value = (text ?? '').trim();
    if (value.isEmpty) return optional ? null : code;
    final number = double.tryParse(value);
    final (min, max) = _ranges[code]!;
    if (number == null || number < min || number > max) return code;
    return null;
  }

  // Error code -> text in the current language.
  Tx _errorMessage(String code) {
    final range = _ranges[code];
    if (range != null) return Txt.enterRange(range.$1, range.$2);
    switch (code) {
      case 'name':
        return Txt.nameRequired;
      case 'dob':
        return Txt.dobRequired;
      case 'sex':
        return Txt.sexRequired;
      default:
        return Txt.chooseAnswer;
    }
  }

  Widget _errorWidget(String code) {
    return Text(
      _errorMessage(code).of(_lang),
      style: const TextStyle(color: AppColors.danger, fontSize: 13),
    );
  }

  // Calendar picker: no future dates, nothing more than 120 years ago.
  // Calendar only: typing is turned off, because typed dates would use
  // mm/dd/yyyy. It opens on the year list, the quickest way to a birth year.
  // Month and day names follow the self-check language (BM or EN). The
  // translation is applied only around this picker, not the whole app.
  Future<void> _pickDob() async {
    final today = _today();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dob ?? DateTime(today.year - 40),
      firstDate: DateTime(today.year - 120, today.month, today.day),
      lastDate: today,
      initialEntryMode: DatePickerEntryMode.calendarOnly,
      initialDatePickerMode: DatePickerMode.year,
      helpText: Txt.pickerHelp.of(_lang),
      cancelText: Txt.pickerCancel.of(_lang),
      confirmText: Txt.pickerConfirm.of(_lang),
      builder: (context, child) => Localizations.override(
        context: context,
        locale: _lang == Lang.bm
            ? const Locale('ms')
            : const Locale('en', 'GB'),
        delegates: GlobalMaterialLocalizations.delegates,
        child: child,
      ),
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

  // Under 18: after step 1 go straight to the result.
  // Q1 = Yes (already diagnosed): after step 2 go straight to the result.
  bool get _resultIsNext {
    final under18 = _dob != null && calculateAge(_dob!, _today()) < adultAge;
    final diagnosed = _answers[diagnosedId] == Answer.yes;
    return _step == _stepCount - 1 ||
        (_step == 0 && under18) ||
        (_step == 1 && diagnosed);
  }

  void _goToStep(int step) {
    setState(() {
      _step = step;
      _showErrors = false; // a new step starts without errors
    });
    // each new step starts at the top of the page
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  // "Next": check only this step. If something is missing, stay here and
  // scroll to the first missing item (its error is shown under it).
  // For a question the whole question is scrolled to the top, so its text
  // is seen first, then the buttons and the error.
  void _next() {
    final invalid = _formKey.currentState!.validateGranularly();
    if (invalid.isNotEmpty) {
      setState(() => _showErrors = true);
      final first = invalid.first;
      final key = first.widget.key;
      final question = key is ValueKey<String>
          ? _questionKeys[key.value]?.currentContext
          : null;
      Scrollable.ensureVisible(
        question ?? first.context,
        alignment: question != null ? 0 : 0.1,
        duration: const Duration(milliseconds: 300),
      );
      return;
    }
    if (_resultIsNext) {
      _showResult();
    } else {
      _goToStep(_step + 1);
    }
  }

  void _back() => _goToStep(_step - 1);

  void _showResult() {
    final today = _today();
    // Summary for the result and report pages. Only kept in memory.
    final summary = ScreeningSummary(
      name: _name.text.trim(),
      dob: _dob!,
      age: calculateAge(_dob!, today),
      screeningDate: today,
      sex: _sex!,
      heightCm: double.parse(_height.text.trim()),
      weightKg: double.parse(_weight.text.trim()),
      waistCm: double.tryParse(_waist.text.trim()),
      answers: Map.of(_answers), // a copy
    );
    // Back on the result page returns here, with all answers kept.
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ScreeningResultScreen(summary: summary),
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
  Widget _numberField(
    TextEditingController controller,
    Tx label,
    IconData icon,
    String code, {
    Tx? helper,
    bool optional = false,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: label.of(_lang),
        prefixIcon: Icon(icon),
        helperText: helper?.of(_lang),
        helperMaxLines: 3,
      ),
      validator: (t) => _checkNumber(t, code, optional: optional),
      errorBuilder: (context, code) => _errorWidget(code),
    );
  }

  // True when every label fits on one line in equal-width buttons.
  // More than 3 answers always get one full-width button per row.
  bool _fitsInRow(List<String> labels, double width, bool compact) {
    if (labels.length > 3) return false;
    final gap = compact ? _ChoiceButton.compactGap : _ChoiceButton.gap;
    final buttonWidth = (width - gap * (labels.length - 1)) / labels.length;
    final extraWidth = compact
        ? _ChoiceButton.compactExtraWidth
        : _ChoiceButton.extraWidth;
    final style = _ChoiceButton.measureStyle(context, compact);
    for (final label in labels) {
      final painter = TextPainter(
        text: TextSpan(text: label, style: style),
        textDirection: TextDirection.ltr,
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 1,
      )..layout();
      final textWidth = painter.width;
      painter.dispose();
      if (textWidth + extraWidth > buttonWidth) return false;
    }
    return true;
  }

  // Answer buttons for one question (or Female/Male). It is a FormField,
  // so the Form can show "please choose" under it like a text box.
  // Nothing is preselected. compact = the three standard answers
  // (smaller buttons without a check icon, so they fit in one row).
  Widget _choiceField<T>({
    required Key key,
    required T? value,
    required List<T> options,
    required String Function(T) label,
    required String errorCode,
    required ValueChanged<T> onChanged,
    bool compact = false,
  }) {
    return FormField<T>(
      key: key,
      initialValue: value,
      // after a tap the error disappears straight away
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: (v) => v == null ? errorCode : null,
      builder: (field) {
        Widget button(T option) => _ChoiceButton(
          label: label(option),
          selected: field.value == option,
          compact: compact,
          onTap: () {
            field.didChange(option);
            onChanged(option);
          },
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                final labels = options.map(label).toList();
                if (_fitsInRow(labels, constraints.maxWidth, compact)) {
                  // side by side, equal width
                  final gap = compact
                      ? _ChoiceButton.compactGap
                      : _ChoiceButton.gap;
                  return Row(
                    children: [
                      for (var i = 0; i < options.length; i++) ...[
                        if (i > 0) SizedBox(width: gap),
                        Expanded(child: button(options[i])),
                      ],
                    ],
                  );
                }
                // one full-width button per row
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < options.length; i++) ...[
                      if (i > 0) const SizedBox(height: 8),
                      button(options[i]),
                    ],
                  ],
                );
              },
            ),
            if (field.hasError)
              Padding(
                padding: const EdgeInsets.only(top: 6, left: 4),
                child: _errorWidget(field.errorText!),
              ),
          ],
        );
      },
    );
  }

  // Q17: the medicine list and its note, always shown.
  Widget _medicineList() {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (name, examples) in Txt.medicines)
            Text(
              examples.isEmpty
                  ? '• ${name.of(_lang)}'
                  : '• ${name.of(_lang)}: $examples',
              style: AppText.helper,
            ),
          const SizedBox(height: 6),
          Text(Txt.medicinesNote.of(_lang), style: AppText.helper),
        ],
      ),
    );
  }

  // One question: text, help text, then the answer buttons.
  Widget _questionItem(Question q) {
    final help = Txt.help[q.id];
    return Padding(
      key: _questionKeys.putIfAbsent(q.id, GlobalKey.new),
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(questionText(q.id, _sex!).of(_lang), style: AppText.fieldValue),
          if (help != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(help.of(_lang), style: AppText.helper),
            ),
          if (q.id == 'medicines') _medicineList(), // Q17
          const SizedBox(height: 10),
          _choiceField<Answer>(
            key: ValueKey(q.id), // keeps each question's state separate
            value: _answers[q.id],
            options: answerOptions(q.id),
            label: (a) => answerText(q.id, a).of(_lang),
            errorCode: 'answer',
            onChanged: (a) => setState(() => _answers[q.id] = a),
            // Ya / Tidak / Tidak pasti: compact, so they fit in one row
            compact: answerOptions(q.id).length == 3,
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
          Text(Txt.stepOf(_step + 1).of(_lang), style: AppText.fieldLabel),
          const SizedBox(height: 4),
          Text(
            Txt.stepTitles[_step].of(_lang),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          if (_step == 2) ...[
            const SizedBox(height: 4),
            Text(Txt.symptomsSubtitle.of(_lang), style: AppText.helper),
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
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.info_outline, color: AppColors.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    Txt.intro.of(_lang),
                    style: const TextStyle(
                      height: 1.35,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(Txt.pregnantNote.of(_lang), style: AppText.helper),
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
    final height = _numberField(_height, Txt.heightCm, Icons.height, 'height');
    final weight = _numberField(
      _weight,
      Txt.weightKg,
      Icons.monitor_weight_outlined,
      'weight',
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _infoCard(),
        _whiteCard(
          title: Txt.personalDetails.of(_lang),
          children: [
            // full name (required, spaces trimmed)
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: Txt.fullName.of(_lang),
                prefixIcon: const Icon(Icons.person_outline),
              ),
              validator: (text) => (text ?? '').trim().isEmpty ? 'name' : null,
              errorBuilder: (context, code) => _errorWidget(code),
            ),
            const SizedBox(height: 16),
            // date of birth (picked from a calendar, like Add Patient)
            TextFormField(
              key: _dobFieldKey,
              controller: _dobText,
              readOnly: true,
              onTap: _pickDob,
              decoration: InputDecoration(
                labelText: Txt.dateOfBirth.of(_lang),
                prefixIcon: const Icon(Icons.cake_outlined),
                suffixIcon: const Icon(Icons.calendar_month_outlined),
                helperText: _dob == null
                    ? null
                    : Txt.ageCalculated(
                        calculateAge(_dob!, _today()),
                      ).of(_lang),
              ),
              validator: (_) => _dob == null ? 'dob' : null,
              errorBuilder: (context, code) => _errorWidget(code),
            ),
            const SizedBox(height: 16),
            Text(Txt.sex.of(_lang), style: AppText.fieldLabel),
            const SizedBox(height: 8),
            _choiceField<Sex>(
              key: const ValueKey('sex'),
              value: _sex,
              options: const [Sex.female, Sex.male],
              label: (s) => (s == Sex.female ? Txt.female : Txt.male).of(_lang),
              errorCode: 'sex',
              onChanged: (v) => setState(() => _sex = v),
            ),
          ],
        ),
        _whiteCard(
          title: Txt.bodyMeasurements.of(_lang),
          children: [
            // Height and weight side by side only if there is room.
            // On a small phone or with large text they are stacked.
            LayoutBuilder(
              builder: (context, constraints) {
                final textScale =
                    MediaQuery.textScalerOf(context).scale(16) / 16;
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
              },
            ),
            const SizedBox(height: 16),
            _numberField(
              _waist,
              Txt.waistLabel,
              Icons.straighten,
              'waist',
              helper: Txt.waistHelp,
              optional: true,
            ),
          ],
        ),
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
        // 12 (not 16) at the sides, so three answers fit on a 320 px phone
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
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
              // Back takes only the width of its text, so the main
              // button has room for "Lihat keputusan" on one line.
              if (_step > 0) ...[
                OutlinedButton(
                  onPressed: _back,
                  style: OutlinedButton.styleFrom(
                    backgroundColor: AppColors.surface,
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  child: Text(Txt.back.of(_lang)),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: FilledButton(
                  onPressed: _next,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  child: Text(
                    (_resultIsNext ? Txt.seeResult : Txt.next).of(_lang),
                    textAlign: TextAlign.center,
                  ),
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
    // Redraw when the language changes. The State, controllers and
    // form fields stay the same, so nothing typed or chosen is lost.
    return ValueListenableBuilder<Lang>(
      valueListenable: publicLang,
      builder: (context, lang, _) {
        // Phone back button: go to the previous step.
        // On step 1 it is allowed to leave the self-check.
        return PopScope(
          canPop: _step == 0,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _back();
          },
          child: Scaffold(
            appBar: AppBar(
              title: PublicAppBarTitle(Txt.appTitle.of(lang)),
              actions: const [LanguageSwitch()],
            ),
            bottomNavigationBar: _bottomBar(),
            body: SafeArea(
              child: Form(
                key: _formKey,
                // after a failed Next: re-check the fields on every change
                autovalidateMode: _showErrors
                    ? AutovalidateMode.always
                    : AutovalidateMode.disabled,
                // Not a ListView: a ListView can skip validating
                // off-screen fields.
                child: SingleChildScrollView(
                  controller: _scroll,
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [_stepHeader(), _currentStep()],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// One answer button. Colours are set here on purpose, so they do not
// change with the phone's dark mode.
//   selected:     solid green, white text, check icon
//   not selected: white, dark text, green outline
// compact (the three standard answers): no check icon and less side
// padding, so all three fit in one row. Selected is then shown by the
// solid fill and bold text, and told to screen readers.
class _ChoiceButton extends StatelessWidget {
  static const double gap = 12; // space between buttons in a row
  static const double compactGap = 6;
  static const TextStyle textStyle = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
  );
  // padding + border + check icon, used to decide if a label fits
  static const double extraWidth = 48;
  // compact: padding (2 + 2) + border (1.5 + 1.5) + a little spare
  static const double compactExtraWidth = 9;

  static TextStyle compactStyle(bool selected) => TextStyle(
    fontSize: 14,
    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
  );

  // The style the button really draws with (the theme's button text
  // plus ours), so the fit check measures the same text. Bold is used
  // for compact buttons because it is the widest.
  static TextStyle measureStyle(BuildContext context, bool compact) {
    final theme = Theme.of(context);
    final base =
        theme.outlinedButtonTheme.style?.textStyle?.resolve({}) ??
        theme.textTheme.labelLarge ??
        const TextStyle();
    return base.merge(compact ? compactStyle(true) : textStyle);
  }

  final String label;
  final bool selected;
  final bool compact;
  final VoidCallback onTap;

  const _ChoiceButton({
    required this.label,
    required this.selected,
    required this.onTap,
    this.compact = false,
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
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 2 : 8,
          vertical: 10,
        ),
      ),
      child: compact
          // "selected" is part of the button for screen readers
          ? Semantics(
              selected: selected,
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: compactStyle(selected),
              ),
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (selected) ...[
                  const Icon(Icons.check, size: 20, color: Colors.white),
                  const SizedBox(width: 6),
                ],
                Flexible(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: textStyle,
                  ),
                ),
              ],
            ),
    );
  }
}
