import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/supabase/config_missing_app.dart';
import 'core/supabase/supabase_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (!SupabaseConfig.isConfigured) {
    runApp(const ConfigMissingApp());
    return;
  }

  await SupabaseConfig.initialize();
  runApp(const ProviderScope(child: CairnApp()));
}
