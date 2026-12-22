import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../theme/app_theme.dart';
import '../utils/auth_errors.dart';
import '../services/supa.dart';

// Reset password in two steps, all inside the app:
//   1. enter email -> a 6-digit code is emailed (Supabase "Reset Password" email)
//   2. enter the code and a new password -> password is changed
class ResetPasswordScreen extends StatefulWidget {
  final String initialEmail;

  const ResetPasswordScreen({super.key, this.initialEmail = ''});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _email =
      TextEditingController(text: widget.initialEmail);
  final _code = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  bool _codeSent = false;
  bool _loading = false;
  bool _hidePassword = true;

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _sendCode() async {
    // (when sending a new code, the email was already checked)
    if (!_codeSent && !_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await sb.auth.resetPasswordForEmail(_email.text.trim().toLowerCase());
      if (!mounted) return;
      setState(() => _codeSent = true);
      _showMessage('A reset code was sent to ${_email.text.trim()}.');
    } on AuthException catch (e) {
      _showMessage(authErrorMessage(e));
    } catch (e) {
      _showMessage('Could not send the code (${errorText(e)}).');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _changePassword() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      // the code signs the user in for a moment so the password can be changed
      await sb.auth.verifyOTP(
        email: _email.text.trim().toLowerCase(),
        token: _code.text.trim(),
        type: OtpType.recovery,
      );
      await sb.auth.updateUser(UserAttributes(password: _password.text));
      // sign out again: the user logs in with the new password
      await sb.auth.signOut();
      if (!mounted) return;
      _showMessage('Password changed. Please log in with your new password.');
      Navigator.pop(context);
    } on AuthException catch (e) {
      _showMessage(authErrorMessage(e));
    } catch (e) {
      _showMessage('Could not change the password (${errorText(e)}).');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reset Password')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _codeSent
                      ? 'Enter the code from your email and choose a new password.'
                      : 'Enter your account email. We will send you a code '
                          'to reset your password.',
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _email,
                  enabled: !_codeSent,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.email_outlined),
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Please enter your email';
                    }
                    if (!v.contains('@')) return 'Please enter a valid email';
                    return null;
                  },
                ),
                if (_codeSent) ...[
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _code,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Reset code',
                      prefixIcon: Icon(Icons.pin_outlined),
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => (v == null || v.trim().length < 6)
                        ? 'Enter the code from the email'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _password,
                    obscureText: _hidePassword,
                    decoration: InputDecoration(
                      labelText: 'New password',
                      prefixIcon: const Icon(Icons.lock_outline),
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        icon: Icon(_hidePassword
                            ? Icons.visibility_off
                            : Icons.visibility),
                        onPressed: () =>
                            setState(() => _hidePassword = !_hidePassword),
                      ),
                    ),
                    validator: (v) => (v == null || v.length < 6)
                        ? 'Password must be at least 6 characters'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _confirm,
                    obscureText: _hidePassword,
                    decoration: const InputDecoration(
                      labelText: 'Confirm new password',
                      prefixIcon: Icon(Icons.lock_outline),
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => v != _password.text
                        ? 'Passwords do not match'
                        : null,
                  ),
                ],
                const SizedBox(height: 24),
                SizedBox(
                  height: 50,
                  child: FilledButton(
                    onPressed: _loading
                        ? null
                        : (_codeSent ? _changePassword : _sendCode),
                    child: _loading
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(_codeSent ? 'Change Password' : 'Send Code'),
                  ),
                ),
                if (_codeSent)
                  TextButton(
                    onPressed: _loading ? null : _sendCode,
                    child: const Text('Send a new code'),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
