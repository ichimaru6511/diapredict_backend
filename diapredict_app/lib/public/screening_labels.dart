// Short labels and result page text for the public self-check.
// Text only, no logic. Labels are matched by question id.

import 'screening_rules.dart';

// ---------- Short labels (used instead of the full questions) ----------

const Map<String, String> symptomLabels = {
  'frequent_urination': 'Frequent urination',
  'night_urination': 'Night-time urination',
  'thirst': 'Excessive thirst',
  'hunger': 'Increased hunger',
  'weight_loss': 'Unexplained weight loss',
  'fatigue': 'Unusual tiredness',
  'genital_itch': 'Genital itching or soreness',
};

const Map<String, String> riskFactorLabels = {
  'prediabetes': 'Previous prediabetes',
  'gdm': 'Diabetes in pregnancy',
  'family': 'Family history of diabetes',
  'hypertension': 'High blood pressure',
  'cvd': 'Heart disease or stroke',
  'inactive': 'Physical inactivity',
  'insulin_resistance': 'Dark skin patches or PCOS',
  'medicines': 'Long-term medicine use',
  'big_baby': 'Baby of 4 kg or more',
};

const String elevatedBmiLabel = 'Elevated BMI';
const String elevatedWaistLabel = 'Elevated waist measurement';

// ---------- Result page text ----------

// One short message in the recommendation card.
const Map<ScreeningLevel, String> resultMessages = {
  ScreeningLevel.hasSymptoms:
      'You reported symptoms that should be checked. They can have other causes.',
  ScreeningLevel.meetsCriteria:
      'Your answers match the guideline criteria for screening.',
  ScreeningLevel.ageOnly: 'Screening is advised from age 30.',
  ScreeningLevel.noCriteria: 'This does not rule out diabetes.',
  ScreeningLevel.alreadyDiagnosed:
      'This self-check is for people who have not been diagnosed with diabetes.',
  ScreeningLevel.underAge:
      'Different screening criteria apply to people under 18.',
};

// "Next Step" text, also used in the report.
const Map<ScreeningLevel, String> nextSteps = {
  ScreeningLevel.hasSymptoms: 'Ask a clinic for a diabetes blood test.',
  ScreeningLevel.meetsCriteria: 'Ask a clinic for a diabetes blood test. '
      'If the result is normal, repeat it every year.',
  ScreeningLevel.ageOnly: 'Ask a clinic for a diabetes blood test. '
      'If the result is normal, repeat it every year.',
  ScreeningLevel.noCriteria: 'Visit a clinic if you develop symptoms. '
      'Check again if your health changes.',
  ScreeningLevel.alreadyDiagnosed:
      'Keep to your clinic appointments and treatment plan.',
  ScreeningLevel.underAge:
      'Talk to a doctor or clinic, especially if you feel unwell.',
};

const String veryUnwellText =
    'If you feel very unwell, get medical care straight away.';
const String notDiagnosisText = 'This is not a diagnosis.';
const String noneReported = 'None reported';
const String noneIdentified = 'None identified';
