// Helpers for patient details.
// Date of birth is stored as text 'yyyy-mm-dd' (e.g. '1990-05-14') so it is
// not affected by time zones. Age is always calculated, never typed in.

DateTime? parseDob(dynamic value) {
  if (value == null) return null;
  return DateTime.tryParse(value.toString());
}

// DateTime -> '1990-05-14' (stored in Firestore)
String dobToText(DateTime d) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${d.year}-${two(d.month)}-${two(d.day)}';
}

// '1990-05-14' -> '14/05/1990' (shown on screen)
String formatDob(dynamic value) {
  final d = parseDob(value);
  if (d == null) return '-';
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(d.day)}/${two(d.month)}/${d.year}';
}

// age in full years on today's date
int ageFromDob(DateTime dob) {
  final now = DateTime.now();
  int age = now.year - dob.year;
  final hadBirthday = now.month > dob.month ||
      (now.month == dob.month && now.day >= dob.day);
  if (!hadBirthday) age--;
  return age;
}

// age shown for a patient. Older records (before date of birth was added)
// only have a stored age, which is shown until the DOB is entered.
String patientAge(Map<String, dynamic> data) {
  final dob = parseDob(data['tarikh_lahir']);
  if (dob != null) return '${ageFromDob(dob)}';
  if (data['age'] != null) return '${data['age']}';
  return '-';
}

// Patient ID number from 'P0012' -> 12 (0 if not in this format)
int patientIdNumber(dynamic id) {
  final text = (id ?? '').toString().toUpperCase();
  if (!text.startsWith('P')) return 0;
  return int.tryParse(text.substring(1)) ?? 0;
}

// 12 -> 'P0012'
String patientIdText(int number) => 'P${number.toString().padLeft(4, '0')}';
