import 'package:supabase_flutter/supabase_flutter.dart';

/// The signed-in person, as the UI sees them. Screens never touch Supabase types.
final class AppUser {
  const AppUser({
    required this.id,
    required this.email,
    required this.displayName,
  });

  factory AppUser.fromSupabase(User user) {
    return AppUser(
      id: user.id,
      email: user.email ?? '',
      displayName: (user.userMetadata?['display_name'] as String?) ?? 'Friend',
    );
  }

  final String id;
  final String email;
  final String displayName;
}
