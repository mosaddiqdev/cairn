import 'package:material_ui/material_ui.dart';

import '../theme/cairn_theme.dart';
import '../widgets/screen_placeholder.dart';

/// Shown when a build was made without its Supabase settings.
class ConfigMissingApp extends StatelessWidget {
  const ConfigMissingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cairn',
      debugShowCheckedModeBanner: false,
      theme: cairnTheme,
      home: const Scaffold(
        body: ScreenPlaceholder(
          title: 'Not configured',
          message: 'This build has no Supabase settings. Install the latest release.',
        ),
      ),
    );
  }
}
