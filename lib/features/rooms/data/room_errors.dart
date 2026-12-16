import 'package:supabase_flutter/supabase_flutter.dart';

/// Turns a create or join failure into one plain sentence for the person.
String roomErrorMessage(Object error) {
  if (error is PostgrestException) {
    if (error.message.contains('invalid invite code')) {
      return "That code doesn't match a room. Check it and try again.";
    }
    return 'Something went wrong. Try again.';
  }
  return "Couldn't reach the server. Check your connection and try again.";
}
