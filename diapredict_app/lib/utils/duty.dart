// Doctors on duty.
// The date a doctor marked "On duty today" is kept in pengguna.tarikh_bertugas,
// e.g. '2026-10-23'. Because the date is stored, a doctor is automatically
// "off duty" the next day.
// Nurses cannot read the pengguna table, so they read the view v_doktor
// (id_pengguna, nama, tarikh_bertugas of approved doctors only).

const String doctorsView = 'v_doktor';

// today's date in Malaysia time (UTC+8) as text, e.g. '2026-10-23'.
// The database uses the same Malaysia date (function tarikh_hari_ini), so the
// app and the database always agree even if the phone/emulator is set to
// another time zone.
String todayKey() {
  final now = DateTime.now().toUtc().add(const Duration(hours: 8));
  final month = now.month.toString().padLeft(2, '0');
  final day = now.day.toString().padLeft(2, '0');
  return '${now.year}-$month-$day';
}
