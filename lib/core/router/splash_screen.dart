import 'package:material_ui/material_ui.dart';

import '../../features/rooms/state/room_providers.dart';
import '../theme/cairn_colors.dart';
import '../theme/cairn_tokens.dart';
import '../widgets/cairn_button.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Shown while the app finds out who is signed in and which room they are in.
class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final room = ref.watch(currentRoomProvider);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: Center(
        child: room.hasError
            ? Padding(
                padding: const EdgeInsets.all(CairnSpace.lg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "Couldn't load your room. Check your connection and try again.",
                      textAlign: TextAlign.center,
                      style: textTheme.bodyMedium,
                    ),
                    const SizedBox(height: CairnSpace.lg),
                    CairnButton(
                      label: 'Try again',
                      expand: false,
                      onPressed: () => ref.invalidate(currentRoomProvider),
                    ),
                  ],
                ),
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Cairn', style: textTheme.headlineMedium),
                  const SizedBox(height: CairnSpace.lg),
                  const SizedBox.square(
                    dimension: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: CairnColors.textMuted,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
