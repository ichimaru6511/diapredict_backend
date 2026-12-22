import 'package:diapredict_app/public/calculate_age.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Born 15 June 1990. Each test uses a fixed "today", so results never change.
  final dob = DateTime(1990, 6, 15);

  test('birthday today: the new age counts', () {
    expect(calculateAge(dob, DateTime(2026, 6, 15)), 36);
  });

  test('birthday tomorrow: still one year younger', () {
    expect(calculateAge(dob, DateTime(2026, 6, 14)), 35);
  });

  test('birthday yesterday: the new age counts', () {
    expect(calculateAge(dob, DateTime(2026, 6, 16)), 36);
  });

  group('born on 29 February 2000', () {
    final leapDob = DateTime(2000, 2, 29);

    test('28 Feb in a normal year: birthday not reached yet', () {
      expect(calculateAge(leapDob, DateTime(2023, 2, 28)), 22);
    });

    test('1 Mar in a normal year: birthday has passed', () {
      expect(calculateAge(leapDob, DateTime(2023, 3, 1)), 23);
    });

    test('29 Feb in a leap year: birthday today', () {
      expect(calculateAge(leapDob, DateTime(2024, 2, 29)), 24);
    });
  });
}
