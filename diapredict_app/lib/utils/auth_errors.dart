import 'package:supabase_flutter/supabase_flutter.dart';

// Converts Supabase login errors into messages that pengguna can understand.
String authErrorMessage(AuthException e) {
  final code = e.code ?? '';
  final text = e.message.toLowerCase();
  if (code == 'invalid_credentials' || text.contains('invalid login')) {
    return 'Incorrect email or password.';
  }
  if (code == 'user_already_exists' ||
      code == 'email_exists' ||
      text.contains('already registered')) {
    return 'An account already exists for this email.';
  }
  if (code == 'email_address_invalid' || text.contains('invalid format')) {
    return 'The email address is not valid.';
  }
  if (code == 'weak_password' || text.contains('password should be')) {
    return 'Password must be at least 6 characters.';
  }
  if (code == 'otp_expired' || text.contains('expired') ||
      text.contains('invalid otp') || text.contains('token has expired')) {
    return 'The code is wrong or has expired. Please request a new one.';
  }
  if (code == 'over_email_send_rate_limit' ||
      code == 'over_request_rate_limit' ||
      text.contains('rate limit')) {
    return 'Too many attempts. Please try again later.';
  }
  if (code == 'user_banned') {
    return 'This account has been disabled.';
  }
  if (text.contains('socket') || text.contains('network') ||
      text.contains('failed host lookup')) {
    return 'No internet connection. Please try again.';
  }
  return 'Something went wrong (${e.message}). Please try again.';
}
