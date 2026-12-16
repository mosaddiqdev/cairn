import 'package:cairn/features/auth/data/auth_errors.dart';
import 'package:cairn/features/rooms/data/room_errors.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  group('authErrorMessage', () {
    test('explains wrong credentials', () {
      expect(
        authErrorMessage(AuthException('Invalid login credentials')),
        'Email or password is wrong.',
      );
    });

    test('explains an email that is already taken', () {
      expect(
        authErrorMessage(AuthException('User already registered')),
        'That email already has an account. Log in instead.',
      );
    });

    test('does not show raw server text for unknown errors', () {
      expect(
        authErrorMessage(AuthException('Database error saving new user')),
        'Something went wrong. Try again.',
      );
    });

    test('treats anything else as a connection problem', () {
      expect(
        authErrorMessage(StateError('socket closed')),
        "Couldn't reach the server. Check your connection and try again.",
      );
    });
  });

  group('roomErrorMessage', () {
    test('explains a code that matches no room', () {
      expect(
        roomErrorMessage(PostgrestException(message: 'invalid invite code')),
        "That code doesn't match a room. Check it and try again.",
      );
    });

    test('does not show raw database text for other errors', () {
      expect(
        roomErrorMessage(PostgrestException(message: 'permission denied')),
        'Something went wrong. Try again.',
      );
    });
  });
}
