import 'package:supabase_flutter/supabase_flutter.dart';

/// Turns a sign-in or sign-up failure into one plain sentence for the person.
String authErrorMessage(Object error) {
  if (error is AuthRetryableFetchException) {
    return _offline;
  }
  if (error is AuthException) {
    final message = error.message.toLowerCase();
    if (message.contains('invalid login credentials')) {
      return 'Email or password is wrong.';
    }
    if (message.contains('already registered') ||
        message.contains('already been registered')) {
      return 'That email already has an account. Log in instead.';
    }
    if (message.contains('password')) {
      return 'Use at least 8 characters for your password.';
    }
    if (message.contains('email') && message.contains('invalid')) {
      return 'Enter a valid email address.';
    }
    if (message.contains('rate limit')) {
      return 'Too many attempts. Wait a minute and try again.';
    }
    return 'Something went wrong. Try again.';
  }
  return _offline;
}

const _offline =
    "Couldn't reach the server. Check your connection and try again.";
