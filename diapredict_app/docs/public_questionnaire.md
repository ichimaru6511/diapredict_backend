# DiaPredict – Public Self-Check: Bilingual Questionnaire and CPG Mapping

Status: APPROVED BY MIRA for implementation, 23 December 2026. Not yet reviewed by a doctor (see "Pending professional verification").

Source: Malaysian CPG, Management of Type 2 Diabetes Mellitus, 6th edition (2020), Section 2.2 and Table 2-1 (printed pages 22–23). The mapping was checked against the PDF.

Women see 18 questions and men see 15. (W) = shown to women only.
Default language: Bahasa Melayu (BM), with an English (EN) option.
Standard answers: Ya / Tidak / Tidak pasti (Yes / No / Not sure).

## Step 1. Tentang anda / About you

| BM | EN | Required | CPG |
|---|---|---|---|
| Nama penuh | Full name | Yes | Not a CPG item |
| Tarikh lahir | Date of birth | Yes | Age 30, Table 2-1 note |
| Jantina: Perempuan / Lelaki | Sex: Female / Male | Yes | Waist limits; women-only items |
| Tinggi (cm) | Height (cm) | Yes | BMI ≥23, Table 2-1 B |
| Berat (kg) | Weight (kg) | Yes | BMI ≥23, Table 2-1 B |
| Lilitan pinggang (cm). Helper: "Pilihan. Ukur keliling pinggang, jika ada pita pengukur." | Waist (cm). Helper: "Optional. Measure around your waist, if you have a tape." | No | ≥80 cm women, ≥90 cm men, Table 2-1 B |

## Step 2. Sejarah kesihatan / Health history

| No. | id | BM | EN | Help text (BM / EN) | Answers | CPG |
|---|---|---|---|---|---|---|
| Q1, women | diagnosed | Selain semasa mengandung, pernahkah doktor memberitahu anda menghidap diabetes (kencing manis)? | Apart from during pregnancy, has a doctor ever told you that you have diabetes? | – | Standard | Not a criterion; separates people already diagnosed |
| Q1, men | diagnosed | Pernahkah doktor memberitahu anda menghidap diabetes (kencing manis)? | Has a doctor ever told you that you have diabetes? | – | Standard | As above |
| Q2 | prediabetes | Pernahkah doktor atau jururawat memberitahu anda mempunyai pradiabetes (gula darah lebih tinggi daripada normal, tetapi belum diabetes)? | Has a doctor or nurse ever told you that you have prediabetes (blood sugar above normal, but not yet diabetes)? | – | Standard | Table 2-1 C |
| Q3 (W) | gdm | Pernahkah doktor atau jururawat memberitahu anda menghidap diabetes semasa mengandung? | Has a doctor or nurse ever told you that you had diabetes while pregnant? | Juga dipanggil diabetes gestasi (GDM). / Also called gestational diabetes (GDM). | Standard + Tidak pernah mengandung / Never been pregnant | Table 2-1 A |

## Step 3. Simptom / Symptoms

Subtitle: Jawab berdasarkan keadaan anda kebelakangan ini. / Answer based on how you feel recently.
All use standard answers and map to CPG Section 2.2.

| No. | id | BM | EN | Help text (BM / EN) | CPG term |
|---|---|---|---|---|---|
| Q4 | frequent_urination | Adakah anda kencing lebih kerap daripada biasa? | Do you urinate (pee) more often than usual? | Air kencing jauh lebih banyak daripada biasa juga dikira. / Passing much more urine than usual also counts. | Polyuria |
| Q5 | night_urination | Adakah anda kerap terjaga pada waktu malam untuk kencing? | Do you often wake up at night to urinate? | – | Nocturia |
| Q6 | thirst | Adakah anda berasa jauh lebih dahaga daripada biasa? | Do you feel much thirstier than usual? | – | Polydipsia |
| Q7 | hunger | Adakah anda berasa jauh lebih lapar daripada biasa? | Do you feel much hungrier than usual? | – | Polyphagia |
| Q8 | weight_loss | Adakah berat badan anda turun tanpa anda cuba menurunkannya? | Have you lost weight without trying to? | Contohnya, tanpa berdiet atau lebih bersenam. / For example, without dieting or exercising more. | Weight loss |
| Q9 | fatigue | Adakah anda berasa letih luar biasa? | Do you feel unusually tired? | Rasa sangat tidak bertenaga juga dikira. / Having very little energy also counts. | Fatigue, lethargy |
| Q10 | genital_itch | Adakah anda mengalami gatal atau pedih di bahagian kemaluan? | Do you have itching or soreness around your private parts? | – | Pruritus vulvae, balanitis |

## Step 4. Faktor risiko / Risk factors

All map to Table 2-1 B. They count only together with a raised BMI or waist measurement.

| No. | id | BM | EN | Help text (BM / EN) | Answers | CPG term |
|---|---|---|---|---|---|---|
| Q11 | family | Adakah ibu bapa, adik-beradik atau anak anda menghidap diabetes jenis 2? | Do any of your parents, brothers, sisters or children have type 2 diabetes? | Ahli keluarga sedarah sahaja, termasuk yang telah meninggal dunia. Jika diabetes jenis 1 sahaja, jawab Tidak. / Blood relatives only, including those who have died. If it is only type 1 diabetes, answer No. | Ya, jenis 2 / Ya, jenis diabetes tidak diketahui / Tidak / Tidak pasti (Yes, type 2 / Yes, diabetes type unknown / No / Not sure) | First-degree relatives with T2DM |
| Q12 | hypertension | Pernahkah doktor atau jururawat memberitahu anda mempunyai darah tinggi? | Has a doctor or nurse ever told you that you have high blood pressure? | Jawab Ya jika anda makan ubat darah tinggi, walaupun kini terkawal. / Answer Yes if you take medicine for it, even if it is now controlled. | Standard | Hypertension (≥140/90 or on therapy) |
| Q13 | cvd | Pernahkah anda mengalami mana-mana ini: serangan jantung, penyakit jantung lain, atau strok (angin ahmar)? | Have you ever had any of these: heart attack, other heart disease, or stroke? | – | Standard | History of CVD |
| Q14 | inactive | Adakah anda kurang melakukan aktiviti fizikal pada kebanyakan hari? | Do you do very little physical activity on most days? | Contohnya, banyak duduk serta jarang berjalan atau bersenam. / For example, you sit most of the day and rarely walk or exercise. | Standard | Physical inactivity and sedentary lifestyle |
| Q15 | skin_patches | Adakah anda mempunyai tompok kulit gelap dan tebal, contohnya di leher atau ketiak? | Do you have patches of dark, thick skin, such as on your neck or armpits? | – | Standard | Acanthosis nigricans |
| Q16 (W) | pcos | Pernahkah doktor memberitahu anda menghidap PCOS? | Has a doctor ever told you that you have PCOS? | Sindrom ovari polisistik, masalah hormon yang boleh menyebabkan haid tidak teratur. / Polycystic ovary syndrome, a hormone condition that can cause irregular periods. | Standard | PCOS |
| Q17 | medicines | Adakah anda kerap mengambil mana-mana ubat ini untuk jangka panjang? | Do you regularly take any of these medicines, long term? | Medicine list below, always shown | Standard | Long-term treatment list |
| Q18 (W) | big_baby | Pernahkah anda melahirkan bayi seberat 4 kg atau lebih? | Have you ever given birth to a baby weighing 4 kg or more? | – | Standard + Tidak pernah bersalin / Never given birth | Delivered a baby ≥4 kg |

### Q17 medicine list

| BM | EN | Examples | CPG class |
|---|---|---|---|
| Ubat kolesterol (statin) | Cholesterol medicine (statins) | simvastatin, atorvastatin | Statins |
| Ubat darah tinggi atau jantung tertentu | Certain blood pressure or heart medicines | hydrochlorothiazide, atenolol, bisoprolol | Thiazide diuretics; beta blockers |
| Steroid | Steroids | prednisolone, dexamethasone | Corticosteroids |
| Ubat kesihatan mental tertentu | Certain mental health medicines | olanzapine, quetiapine | Atypical antipsychotics |
| Ubat HIV | HIV medicine | – | Anti-retroviral therapy |

Always shown under the list:
- BM: Bukan semua ubat bagi penyakit ini dikira. Pilih Tidak pasti jika ubat anda tiada dalam senarai. Jangan berhenti mengambil ubat kerana soalan ini.
- EN: Not all medicines for these conditions count. Choose Not sure if you cannot find yours. Do not stop any medicine because of this question.

One answer covers the whole list. The user is not asked which medicine, so a screenshot does not reveal HIV or mental health treatment. The example names are not from the CPG.

## Handling of answers

| Answer | Handling |
|---|---|
| Yes | May meet a criterion |
| Yes, diabetes type unknown (Q11) | Counted as family history, with its own report label. Working assumption, pending verification |
| No | Does not meet the criterion |
| Not sure | Never treated as No. Listed as uncertain, and checked with the rule below |
| Never been pregnant / Never given birth | Question does not apply; not listed as uncertain |
| Question left empty | The user cannot continue |
| Waist left empty | BMI alone is used, and checked with the rule below |

**Incomplete-result rule.** The app runs the same screening rule twice:
1. with the confirmed answers only;
2. with every "Not sure" counted as Yes and an empty waist counted as above the limit.

If the two results differ, the uncertain information could change the recommendation, so the app shows the incomplete-result message. The displayed result always comes from run 1.

How an incomplete result is shown (the level itself does not change):

- Level "no criteria" and incomplete: the result card (same neutral colour) and the report use their own wording, and the separate incomplete note is not shown, so the message is not repeated. The "Not sure or missing" list stays.

| Part | BM | EN |
|---|---|---|
| Heading | Keputusan saringan belum lengkap | Screening result is incomplete |
| Message | Ada maklumat yang tiada atau tidak pasti yang boleh mengubah keputusan ini. | Some information is missing or uncertain and could change this result. |
| Next step | Tanya klinik sama ada anda perlu disaring. Keputusan ini tidak menolak kemungkinan diabetes. | Ask a clinic whether you should be screened. This result does not rule out diabetes. |

- Any other level and incomplete: the normal heading, with this note below it: "Keputusan ini mungkin tidak lengkap kerana ada maklumat yang tiada atau tidak pasti. Beritahu klinik tentang perkara ini." / "This result may be incomplete because some information is missing or uncertain. Tell the clinic about these items."

## People who already have diabetes, or are under 18

- Q1 = Yes: after step 2 the app goes straight to the "already diagnosed" result. No screening result and no report.
- Q1 = Not sure: the self-check continues, and the result is shown as possibly incomplete.
- Diabetes only during pregnancy: No to Q1 and Yes to Q3. This meets Table 2-1 A.
- Under 18: after step 1 the app goes straight to the "for adults" result.

## Report labels

| id | BM | EN |
|---|---|---|
| frequent_urination | Kerap kencing (poliuria) | Frequent urination (polyuria) |
| night_urination | Kencing waktu malam (nokturia) | Night-time urination (nocturia) |
| thirst | Dahaga berlebihan (polidipsia) | Excessive thirst (polydipsia) |
| hunger | Lapar berlebihan (polifagia) | Increased hunger (polyphagia) |
| weight_loss | Berat badan turun tanpa sebab yang diketahui | Unexplained weight loss |
| fatigue | Keletihan | Fatigue |
| genital_itch | Gatal atau pedih kemaluan (mungkin pruritus vulva/balanitis) | Genital itching or soreness (possible pruritus vulvae/balanitis) |
| diagnosed (only if Not sure) | Diagnosis diabetes terdahulu | Previous diabetes diagnosis |
| prediabetes | Sejarah pradiabetes | Previous prediabetes |
| gdm | Diabetes gestasi (GDM) | Gestational diabetes (GDM) |
| family, type 2 | Saudara darjah pertama menghidap diabetes jenis 2 | First-degree relative with type 2 diabetes |
| family, type unknown | Saudara darjah pertama menghidap diabetes (jenis tidak diketahui) | First-degree relative with diabetes (type unknown) |
| family, Not sure | Sejarah diabetes dalam keluarga | Family history of diabetes |
| hypertension | Hipertensi (darah tinggi) | Hypertension (high blood pressure) |
| cvd | Penyakit kardiovaskular (jantung atau strok) | Cardiovascular disease (heart disease or stroke) |
| inactive | Kurang aktiviti fizikal | Physical inactivity |
| skin_patches | Tompok kulit gelap dan tebal (mungkin acanthosis nigricans) | Dark, thick skin patches (possible acanthosis nigricans) |
| pcos | PCOS | PCOS |
| medicines | Ubat jangka panjang yang berkait dengan risiko diabetes | Long-term medicine associated with diabetes risk |
| big_baby | Pernah melahirkan bayi ≥4 kg | Baby ≥4 kg |
| high BMI | BMI tinggi | Elevated BMI |
| high waist | Lilitan pinggang tinggi | Elevated waist measurement |
| waist empty | Lilitan pinggang tidak diukur | Waist not measured |

## CPG criteria not included

| CPG item | Reason |
|---|---|
| HDL-C <0.9 or TG >2.8 mmol/L (Table 2-1 B) | Needs a laboratory result |
| Born to a mother with GDM (Table 2-1 B) | Many users would not know |
| Cushing's syndrome, acromegaly, phaeochromocytoma (Table 2-1 B) | Rare and need specialist diagnosis |
| Measured blood pressure ≥140/90 (Table 2-1 B) | Replaced by self-reported hypertension |
| Adolescent criteria (Table 2-2) | Module is for adults only |
| Capillary glucose and diagnostic tests (Sections 2.3 and 2.4) | Done at a clinic |
| Screening during pregnancy | Outside this module; the user is directed to an antenatal clinic |

Thesis wording: "The public module implements selected screening criteria adapted from Section 2.2 and Table 2-1 of the Malaysian CPG (2020). It does not cover the full guideline and has not been clinically validated."

## Pending professional verification
1. Age: 30 and above, or above 30.
2. Whether one non-specific symptom, such as tiredness, is enough to advise a blood test.
3. Q11: whether a relative with an unknown type of diabetes should count. The CPG says T2DM.
4. Q14: Table 2-1 gives no numeric limit for physical inactivity.
5. Q17: the CPG does not state the form of steroid (tablet, inhaler or cream), and the medicine examples need checking.
6. All Bahasa Melayu wording, help texts and report labels.
