// Age in full years on the date "today".
// "today" is passed in (not read from the clock) so the function can be tested.
int calculateAge(DateTime dob, DateTime today) {
  int age = today.year - dob.year;

  // If the birthday has not happened yet this year, take one year off.
  final hadBirthday = today.month > dob.month ||
      (today.month == dob.month && today.day >= dob.day);
  if (!hadBirthday) age--;

  return age;
}
