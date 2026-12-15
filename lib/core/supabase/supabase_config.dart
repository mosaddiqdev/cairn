import 'package:supabase_flutter/supabase_flutter.dart';

/// Supabase settings, passed at build time with --dart-define.
/// SUPABASE_ANON_KEY holds the public client key (the sb_publishable_ key).
abstract final class SupabaseConfig {
  static const url = String.fromEnvironment('SUPABASE_URL');
  static const publishableKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  static bool get isConfigured => url.isNotEmpty && publishableKey.isNotEmpty;

  static Future<void> initialize() async {
    await Supabase.initialize(url: url, publishableKey: publishableKey);
  }
}
