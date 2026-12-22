// All displayed text of the public self-check, in Bahasa Melayu (BM)
// and English (EN) side by side. Plain Dart, no packages.
//
// Questions, help texts, answers and report labels are copied exactly
// from docs/public_questionnaire.md.

import 'screening_answers.dart';
import 'screening_rules.dart';

enum Lang { bm, en }

// One text in both languages.
class Tx {
  final String bm;
  final String en;

  const Tx(this.bm, this.en);

  String of(Lang lang) => lang == Lang.bm ? bm : en;
}

class Txt {
  // ---------- Form ----------
  static const appTitle = Tx(
    'Saringan Kendiri Diabetes',
    'Diabetes Self-Check',
  );
  static const intro = Tx(
    'Ketahui sama ada ujian darah diabetes disarankan untuk anda. '
        'Ini bukan diagnosis. Jawapan anda tidak disimpan.',
    'Find out whether a diabetes blood test is recommended for you. '
        'This is not a diagnosis. Your answers are not saved.',
  );
  static const pregnantNote = Tx(
    'Jika anda mengandung, sila tanya klinik antenatal anda.',
    'If you are pregnant, please ask your antenatal clinic instead.',
  );
  static Tx stepOf(int n) => Tx('Langkah $n daripada 4', 'Step $n of 4');

  static const stepTitles = [
    Tx('Tentang anda', 'About you'),
    Tx('Sejarah kesihatan', 'Health history'),
    Tx('Simptom', 'Symptoms'),
    Tx('Faktor risiko', 'Risk factors'),
  ];
  static const symptomsSubtitle = Tx(
    'Jawab berdasarkan keadaan anda kebelakangan ini.',
    'Answer based on how you feel recently.',
  );

  static const personalDetails = Tx('Maklumat peribadi', 'Personal details');
  static const bodyMeasurements = Tx('Ukuran badan', 'Body measurements');
  static const fullName = Tx('Nama penuh', 'Full name');
  static const dateOfBirth = Tx('Tarikh lahir', 'Date of birth');
  static Tx ageCalculated(int n) =>
      Tx('Umur: $n tahun (dikira automatik)', 'Age: $n years (calculated)');
  static const sex = Tx('Jantina', 'Sex');
  static const female = Tx('Perempuan', 'Female');
  static const male = Tx('Lelaki', 'Male');
  static const heightCm = Tx('Tinggi (cm)', 'Height (cm)');
  static const weightKg = Tx('Berat (kg)', 'Weight (kg)');
  static const waistLabel = Tx('Lilitan pinggang (cm)', 'Waist (cm)');
  static const waistHelp = Tx(
    'Pilihan. Ukur keliling pinggang, jika ada pita pengukur.',
    'Optional. Measure around your waist, if you have a tape.',
  );

  static const back = Tx('Kembali', 'Back');
  static const next = Tx('Seterusnya', 'Next');
  static const seeResult = Tx('Lihat keputusan', 'See my result');

  // ---------- Errors ----------
  static const nameRequired = Tx(
    'Sila masukkan nama penuh',
    'Please enter your full name',
  );
  static const dobRequired = Tx(
    'Sila pilih tarikh lahir',
    'Please select your date of birth',
  );
  static const sexRequired = Tx('Sila pilih jantina', 'Please select your sex');
  static Tx enterRange(int a, int b) =>
      Tx('Masukkan nilai antara $a hingga $b', 'Enter a value from $a to $b');
  static const chooseAnswer = Tx(
    'Sila pilih satu jawapan',
    'Please choose an answer',
  );

  // ---------- Date picker ----------
  static const pickerHelp = Tx('Pilih tarikh lahir', 'Select date of birth');
  static const pickerCancel = Tx('Batal', 'Cancel');
  static const pickerConfirm = Tx('Pilih', 'OK');

  // ---------- Answers ----------
  static const yes = Tx('Ya', 'Yes');
  static const no = Tx('Tidak', 'No');
  static const notSure = Tx('Tidak pasti', 'Not sure');
  static const familyYesType2 = Tx('Ya, jenis 2', 'Yes, type 2');
  static const familyYesUnknown = Tx(
    'Ya, jenis diabetes tidak diketahui',
    'Yes, diabetes type unknown',
  );
  static const neverPregnant = Tx(
    'Tidak pernah mengandung',
    'Never been pregnant',
  );
  static const neverGivenBirth = Tx(
    'Tidak pernah bersalin',
    'Never given birth',
  );

  // ---------- Questions (by id) ----------
  static const diagnosedWomen = Tx(
    'Selain semasa mengandung, pernahkah doktor memberitahu anda menghidap '
        'diabetes (kencing manis)?',
    'Apart from during pregnancy, has a doctor ever told you that you have '
        'diabetes?',
  );
  static const diagnosedMen = Tx(
    'Pernahkah doktor memberitahu anda menghidap diabetes (kencing manis)?',
    'Has a doctor ever told you that you have diabetes?',
  );

  // Q2-Q18 (Q1 is above, because it has two versions)
  static const questions = <String, Tx>{
    'prediabetes': Tx(
      'Pernahkah doktor atau jururawat memberitahu anda mempunyai pradiabetes '
          '(gula darah lebih tinggi daripada normal, tetapi belum diabetes)?',
      'Has a doctor or nurse ever told you that you have prediabetes '
          '(blood sugar above normal, but not yet diabetes)?',
    ),
    'gdm': Tx(
      'Pernahkah doktor atau jururawat memberitahu anda menghidap diabetes '
          'semasa mengandung?',
      'Has a doctor or nurse ever told you that you had diabetes while '
          'pregnant?',
    ),
    'frequent_urination': Tx(
      'Adakah anda kencing lebih kerap daripada biasa?',
      'Do you urinate (pee) more often than usual?',
    ),
    'night_urination': Tx(
      'Adakah anda kerap terjaga pada waktu malam untuk kencing?',
      'Do you often wake up at night to urinate?',
    ),
    'thirst': Tx(
      'Adakah anda berasa jauh lebih dahaga daripada biasa?',
      'Do you feel much thirstier than usual?',
    ),
    'hunger': Tx(
      'Adakah anda berasa jauh lebih lapar daripada biasa?',
      'Do you feel much hungrier than usual?',
    ),
    'weight_loss': Tx(
      'Adakah berat badan anda turun tanpa anda cuba menurunkannya?',
      'Have you lost weight without trying to?',
    ),
    'fatigue': Tx(
      'Adakah anda berasa letih luar biasa?',
      'Do you feel unusually tired?',
    ),
    'genital_itch': Tx(
      'Adakah anda mengalami gatal atau pedih di bahagian kemaluan?',
      'Do you have itching or soreness around your private parts?',
    ),
    'family': Tx(
      'Adakah ibu bapa, adik-beradik atau anak anda menghidap diabetes jenis 2?',
      'Do any of your parents, brothers, sisters or children have type 2 '
          'diabetes?',
    ),
    'hypertension': Tx(
      'Pernahkah doktor atau jururawat memberitahu anda mempunyai darah tinggi?',
      'Has a doctor or nurse ever told you that you have high blood pressure?',
    ),
    'cvd': Tx(
      'Pernahkah anda mengalami mana-mana ini: serangan jantung, penyakit '
          'jantung lain, atau strok (angin ahmar)?',
      'Have you ever had any of these: heart attack, other heart disease, '
          'or stroke?',
    ),
    'inactive': Tx(
      'Adakah anda kurang melakukan aktiviti fizikal pada kebanyakan hari?',
      'Do you do very little physical activity on most days?',
    ),
    'skin_patches': Tx(
      'Adakah anda mempunyai tompok kulit gelap dan tebal, contohnya di leher '
          'atau ketiak?',
      'Do you have patches of dark, thick skin, such as on your neck or '
          'armpits?',
    ),
    'pcos': Tx(
      'Pernahkah doktor memberitahu anda menghidap PCOS?',
      'Has a doctor ever told you that you have PCOS?',
    ),
    'medicines': Tx(
      'Adakah anda kerap mengambil mana-mana ubat ini untuk jangka panjang?',
      'Do you regularly take any of these medicines, long term?',
    ),
    'big_baby': Tx(
      'Pernahkah anda melahirkan bayi seberat 4 kg atau lebih?',
      'Have you ever given birth to a baby weighing 4 kg or more?',
    ),
  };

  // Help text under a question ("–" in the document = no help text).
  static const help = <String, Tx>{
    'gdm': Tx(
      'Juga dipanggil diabetes gestasi (GDM).',
      'Also called gestational diabetes (GDM).',
    ),
    'frequent_urination': Tx(
      'Air kencing jauh lebih banyak daripada biasa juga dikira.',
      'Passing much more urine than usual also counts.',
    ),
    'weight_loss': Tx(
      'Contohnya, tanpa berdiet atau lebih bersenam.',
      'For example, without dieting or exercising more.',
    ),
    'fatigue': Tx(
      'Rasa sangat tidak bertenaga juga dikira.',
      'Having very little energy also counts.',
    ),
    'family': Tx(
      'Ahli keluarga sedarah sahaja, termasuk yang telah meninggal dunia. '
          'Jika diabetes jenis 1 sahaja, jawab Tidak.',
      'Blood relatives only, including those who have died. '
          'If it is only type 1 diabetes, answer No.',
    ),
    'hypertension': Tx(
      'Jawab Ya jika anda makan ubat darah tinggi, walaupun kini terkawal.',
      'Answer Yes if you take medicine for it, even if it is now controlled.',
    ),
    'inactive': Tx(
      'Contohnya, banyak duduk serta jarang berjalan atau bersenam.',
      'For example, you sit most of the day and rarely walk or exercise.',
    ),
    'pcos': Tx(
      'Sindrom ovari polisistik, masalah hormon yang boleh menyebabkan haid '
          'tidak teratur.',
      'Polycystic ovary syndrome, a hormone condition that can cause '
          'irregular periods.',
    ),
  };

  // Q17 medicine list: (name, examples). Examples are not translated.
  static const medicines = <(Tx, String)>[
    (
      Tx('Ubat kolesterol (statin)', 'Cholesterol medicine (statins)'),
      'simvastatin, atorvastatin',
    ),
    (
      Tx(
        'Ubat darah tinggi atau jantung tertentu',
        'Certain blood pressure or heart medicines',
      ),
      'hydrochlorothiazide, atenolol, bisoprolol',
    ),
    (Tx('Steroid', 'Steroids'), 'prednisolone, dexamethasone'),
    (
      Tx('Ubat kesihatan mental tertentu', 'Certain mental health medicines'),
      'olanzapine, quetiapine',
    ),
    (Tx('Ubat HIV', 'HIV medicine'), ''),
  ];
  static const medicinesNote = Tx(
    'Bukan semua ubat bagi penyakit ini dikira. Pilih Tidak pasti jika ubat '
        'anda tiada dalam senarai. Jangan berhenti mengambil ubat kerana '
        'soalan ini.',
    'Not all medicines for these conditions count. Choose Not sure if you '
        'cannot find yours. Do not stop any medicine because of this question.',
  );

  // ---------- Result page ----------
  static const resultTitle = Tx('Keputusan Saringan', 'Screening Result');
  static const age = Tx('Umur', 'Age');
  static const bmi = Tx('BMI', 'BMI');
  static const yearsUnit = Tx(' tahun', ' years');
  static const reportedSymptoms = Tx('Simptom Dilaporkan', 'Reported Symptoms');
  static const identifiedRiskFactors = Tx(
    'Faktor Risiko Dikenal Pasti',
    'Identified Risk Factors',
  );
  static const notSureOrMissing = Tx(
    'Tidak pasti atau tiada maklumat',
    'Not sure or missing',
  );
  static const noneReported = Tx('Tiada dilaporkan', 'None reported');
  static const noneIdentified = Tx('Tiada dikenal pasti', 'None identified');
  static const nextStep = Tx('Langkah Seterusnya', 'Next Step');
  static const veryUnwell = Tx(
    'Jika anda berasa sangat tidak sihat, dapatkan rawatan segera.',
    'If you feel very unwell, get medical care straight away.',
  );
  static const viewReport = Tx(
    'Lihat Laporan Saringan',
    'View Screening Report',
  );
  static const exit = Tx('Keluar', 'Exit Self-Check');
  static const notDiagnosis = Tx(
    'Ini bukan diagnosis.',
    'This is not a diagnosis.',
  );

  static const levelTitles = <ScreeningLevel, Tx>{
    ScreeningLevel.hasSymptoms: Tx(
      'Sila ke klinik untuk ujian darah',
      'Please visit a clinic for a blood test',
    ),
    ScreeningLevel.meetsCriteria: Tx(
      'Saringan diabetes disarankan',
      'Diabetes screening is recommended',
    ),
    ScreeningLevel.ageOnly: Tx(
      'Saringan rutin disarankan pada umur anda',
      'Routine screening is recommended at your age',
    ),
    ScreeningLevel.noCriteria: Tx(
      'Tiada kriteria saringan dipenuhi hari ini',
      'No screening criteria met today',
    ),
    ScreeningLevel.alreadyDiagnosed: Tx(
      'Sila teruskan rawatan susulan di klinik',
      'Please continue your clinic follow-up',
    ),
    ScreeningLevel.underAge: Tx(
      'Saringan kendiri ini untuk orang dewasa',
      'This self-check is for adults',
    ),
  };

  static const levelMessages = <ScreeningLevel, Tx>{
    ScreeningLevel.hasSymptoms: Tx(
      'Anda melaporkan simptom yang perlu diperiksa. Simptom ini mungkin '
          'ada punca lain.',
      'You reported symptoms that should be checked. They can have other '
          'causes.',
    ),
    ScreeningLevel.meetsCriteria: Tx(
      'Jawapan anda menepati kriteria garis panduan untuk saringan.',
      'Your answers match the guideline criteria for screening.',
    ),
    ScreeningLevel.ageOnly: Tx(
      'Saringan disarankan mulai umur 30 tahun.',
      'Screening is advised from age 30.',
    ),
    ScreeningLevel.noCriteria: Tx(
      'Ini tidak menolak kemungkinan diabetes.',
      'This does not rule out diabetes.',
    ),
    ScreeningLevel.alreadyDiagnosed: Tx(
      'Saringan kendiri ini untuk orang yang belum disahkan menghidap '
          'diabetes.',
      'This self-check is for people who have not been diagnosed with '
          'diabetes.',
    ),
    ScreeningLevel.underAge: Tx(
      'Kriteria saringan berbeza bagi mereka di bawah 18 tahun.',
      'Different screening criteria apply to people under 18.',
    ),
  };

  static const levelNextSteps = <ScreeningLevel, Tx>{
    ScreeningLevel.hasSymptoms: Tx(
      'Minta ujian darah diabetes di klinik.',
      'Ask a clinic for a diabetes blood test.',
    ),
    ScreeningLevel.meetsCriteria: Tx(
      'Minta ujian darah diabetes di klinik. Jika keputusannya normal, '
          'ulang setiap tahun.',
      'Ask a clinic for a diabetes blood test. If the result is normal, '
          'repeat it every year.',
    ),
    ScreeningLevel.ageOnly: Tx(
      'Minta ujian darah diabetes di klinik. Jika keputusannya normal, '
          'ulang setiap tahun.',
      'Ask a clinic for a diabetes blood test. If the result is normal, '
          'repeat it every year.',
    ),
    ScreeningLevel.noCriteria: Tx(
      'Pergi ke klinik jika anda mengalami simptom. Semak semula jika '
          'kesihatan anda berubah.',
      'Visit a clinic if you develop symptoms. Check again if your health '
          'changes.',
    ),
    ScreeningLevel.alreadyDiagnosed: Tx(
      'Teruskan temu janji klinik dan pelan rawatan anda.',
      'Keep to your clinic appointments and treatment plan.',
    ),
    ScreeningLevel.underAge: Tx(
      'Berbincanglah dengan doktor atau klinik, terutamanya jika anda '
          'berasa tidak sihat.',
      'Talk to a doctor or clinic, especially if you feel unwell.',
    ),
  };

  // "No criteria" with missing or uncertain answers: its own heading,
  // message and next step (instead of the separate incomplete note).
  static const incompleteTitle = Tx(
    'Keputusan saringan belum lengkap',
    'Screening result is incomplete',
  );
  static const incompleteResultMessage = Tx(
    'Ada maklumat yang tiada atau tidak pasti yang boleh mengubah '
        'keputusan ini.',
    'Some information is missing or uncertain and could change this result.',
  );
  static const incompleteNextStep = Tx(
    'Tanya klinik sama ada anda perlu disaring. Keputusan ini tidak menolak '
        'kemungkinan diabetes.',
    'Ask a clinic whether you should be screened. This result does not rule '
        'out diabetes.',
  );
  // The note shown under the card for the other levels.
  static const incompleteOther = Tx(
    'Keputusan ini mungkin tidak lengkap kerana ada maklumat yang tiada atau '
        'tidak pasti. Beritahu klinik tentang perkara ini.',
    'This result may be incomplete because some information is missing or '
        'uncertain. Tell the clinic about these items.',
  );

  // ---------- Report page ----------
  static const reportTitle = Tx('Laporan Saringan', 'Screening Report');
  static const reportHeading = Tx(
    'Laporan Saringan Kendiri Diabetes',
    'Diabetes Self-Screening Report',
  );
  static const screeningDate = Tx('Tarikh saringan', 'Screening date');
  static const name = Tx('Nama', 'Name');
  static const height = Tx('Tinggi', 'Height');
  static const weight = Tx('Berat', 'Weight');
  static const waist = Tx('Lilitan pinggang', 'Waist');
  static const notProvided = Tx('Tidak diberikan', 'Not provided');
  static const screeningRecommendation = Tx(
    'Saranan Saringan',
    'Screening Recommendation',
  );
  static const disclaimer = Tx(
    'Berdasarkan maklumat yang dilaporkan sendiri. Ini bukan diagnosis. '
        'Ujian makmal diperlukan untuk mengesahkan diabetes. Diadaptasi '
        'daripada CPG Diabetes Jenis 2 Malaysia, edisi ke-6 (2020).',
    'Based on self-reported information. This is not a diagnosis. '
        'Laboratory tests are needed to confirm diabetes. Adapted from the '
        'Malaysian CPG for Type 2 Diabetes, 6th edition (2020).',
  );
  static const notSaved = Tx(
    'Tidak disimpan atau dihantar. Ambil tangkapan skrin jika mahu berkongsi.',
    'Not saved or sent. Take a screenshot if you wish to share it.',
  );

  // ---------- Report labels (by id) ----------
  static const reportLabels = <String, Tx>{
    'frequent_urination': Tx(
      'Kerap kencing (poliuria)',
      'Frequent urination (polyuria)',
    ),
    'night_urination': Tx(
      'Kencing waktu malam (nokturia)',
      'Night-time urination (nocturia)',
    ),
    'thirst': Tx(
      'Dahaga berlebihan (polidipsia)',
      'Excessive thirst (polydipsia)',
    ),
    'hunger': Tx(
      'Lapar berlebihan (polifagia)',
      'Increased hunger (polyphagia)',
    ),
    'weight_loss': Tx(
      'Berat badan turun tanpa sebab yang diketahui',
      'Unexplained weight loss',
    ),
    'fatigue': Tx('Keletihan', 'Fatigue'),
    'genital_itch': Tx(
      'Gatal atau pedih kemaluan (mungkin pruritus vulva/balanitis)',
      'Genital itching or soreness (possible pruritus vulvae/balanitis)',
    ),
    'diagnosed': Tx(
      'Diagnosis diabetes terdahulu',
      'Previous diabetes diagnosis',
    ),
    'prediabetes': Tx('Sejarah pradiabetes', 'Previous prediabetes'),
    'gdm': Tx('Diabetes gestasi (GDM)', 'Gestational diabetes (GDM)'),
    'hypertension': Tx(
      'Hipertensi (darah tinggi)',
      'Hypertension (high blood pressure)',
    ),
    'cvd': Tx(
      'Penyakit kardiovaskular (jantung atau strok)',
      'Cardiovascular disease (heart disease or stroke)',
    ),
    'inactive': Tx('Kurang aktiviti fizikal', 'Physical inactivity'),
    'skin_patches': Tx(
      'Tompok kulit gelap dan tebal (mungkin acanthosis nigricans)',
      'Dark, thick skin patches (possible acanthosis nigricans)',
    ),
    'pcos': Tx('PCOS', 'PCOS'),
    'medicines': Tx(
      'Ubat jangka panjang yang berkait dengan risiko diabetes',
      'Long-term medicine associated with diabetes risk',
    ),
    'big_baby': Tx('Pernah melahirkan bayi ≥4 kg', 'Baby ≥4 kg'),
  };
  static const familyType2 = Tx(
    'Saudara darjah pertama menghidap diabetes jenis 2',
    'First-degree relative with type 2 diabetes',
  );
  static const familyTypeUnknown = Tx(
    'Saudara darjah pertama menghidap diabetes (jenis tidak diketahui)',
    'First-degree relative with diabetes (type unknown)',
  );
  static const familyNotSure = Tx(
    'Sejarah diabetes dalam keluarga',
    'Family history of diabetes',
  );
  static const elevatedBmi = Tx('BMI tinggi', 'Elevated BMI');
  static const elevatedWaist = Tx(
    'Lilitan pinggang tinggi',
    'Elevated waist measurement',
  );
  static const waistNotMeasured = Tx(
    'Lilitan pinggang tidak diukur',
    'Waist not measured',
  );

  // Every fixed text, so a test can check that none is empty.
  static List<Tx> get all => [
    appTitle,
    intro,
    pregnantNote,
    ...stepTitles,
    symptomsSubtitle,
    personalDetails,
    bodyMeasurements,
    fullName,
    dateOfBirth,
    sex,
    female,
    male,
    heightCm,
    weightKg,
    waistLabel,
    waistHelp,
    back,
    next,
    seeResult,
    nameRequired,
    dobRequired,
    sexRequired,
    chooseAnswer,
    pickerHelp,
    pickerCancel,
    pickerConfirm,
    yes,
    no,
    notSure,
    familyYesType2,
    familyYesUnknown,
    neverPregnant,
    neverGivenBirth,
    diagnosedWomen,
    diagnosedMen,
    ...questions.values,
    ...help.values,
    ...medicines.map((m) => m.$1),
    medicinesNote,
    resultTitle,
    age,
    bmi,
    yearsUnit,
    reportedSymptoms,
    identifiedRiskFactors,
    notSureOrMissing,
    noneReported,
    noneIdentified,
    nextStep,
    veryUnwell,
    viewReport,
    exit,
    notDiagnosis,
    ...levelTitles.values,
    ...levelMessages.values,
    ...levelNextSteps.values,
    incompleteTitle,
    incompleteResultMessage,
    incompleteNextStep,
    incompleteOther,
    reportTitle,
    reportHeading,
    screeningDate,
    name,
    height,
    weight,
    waist,
    notProvided,
    screeningRecommendation,
    disclaimer,
    notSaved,
    ...reportLabels.values,
    familyType2,
    familyTypeUnknown,
    familyNotSure,
    elevatedBmi,
    elevatedWaist,
    waistNotMeasured,
    stepOf(1),
    ageCalculated(30),
    enterRange(1, 2),
  ];
}

// ---------- Small lookups ----------

// Question text. Q1 has a different wording for women and men.
Tx questionText(String id, Sex sex) {
  if (id == diagnosedId) {
    return sex == Sex.female ? Txt.diagnosedWomen : Txt.diagnosedMen;
  }
  return Txt.questions[id]!;
}

// Text on an answer button.
Tx answerText(String id, Answer answer) {
  switch (answer) {
    case Answer.yes:
      return id == familyId ? Txt.familyYesType2 : Txt.yes;
    case Answer.yesTypeUnknown:
      return Txt.familyYesUnknown;
    case Answer.no:
      return Txt.no;
    case Answer.notSure:
      return Txt.notSure;
    case Answer.notApplicable:
      return id == gdmId ? Txt.neverPregnant : Txt.neverGivenBirth;
  }
}

// Report label for a question. Q11 (family) has one label per answer.
Tx reportLabel(String id, Answer answer) {
  if (id == familyId) {
    if (answer == Answer.yesTypeUnknown) return Txt.familyTypeUnknown;
    if (answer == Answer.notSure) return Txt.familyNotSure;
    return Txt.familyType2;
  }
  return Txt.reportLabels[id]!;
}

// Chip text on the result page: the label without the part in brackets,
// except "(type unknown)", which is kept.
String chipText(Tx label, Lang lang) {
  final text = label.of(lang);
  if (identical(label, Txt.familyTypeUnknown)) return text;
  return text.replaceFirst(RegExp(r'\s*\([^)]*\)$'), '');
}

// Texts for the result card and report. Only "no criteria" with missing
// or uncertain answers is worded differently; the level stays the same.
bool showsIncompleteResult(ScreeningLevel level, bool isIncomplete) =>
    level == ScreeningLevel.noCriteria && isIncomplete;

Tx levelTitle(ScreeningLevel level, bool isIncomplete) =>
    showsIncompleteResult(level, isIncomplete)
    ? Txt.incompleteTitle
    : Txt.levelTitles[level]!;

Tx levelMessage(ScreeningLevel level, bool isIncomplete) =>
    showsIncompleteResult(level, isIncomplete)
    ? Txt.incompleteResultMessage
    : Txt.levelMessages[level]!;

Tx levelNextStep(ScreeningLevel level, bool isIncomplete) =>
    showsIncompleteResult(level, isIncomplete)
    ? Txt.incompleteNextStep
    : Txt.levelNextSteps[level]!;

// The separate incomplete note: only for the other levels, so the
// "incomplete" message is never shown twice.
bool showsIncompleteNote(ScreeningLevel level, bool isIncomplete) =>
    isIncomplete && !showsIncompleteResult(level, isIncomplete);
