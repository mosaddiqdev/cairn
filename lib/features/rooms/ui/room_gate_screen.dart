import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/cairn_tokens.dart';
import '../../../core/widgets/cairn_button.dart';
import '../../../core/widgets/cairn_text_field.dart';
import '../../../core/widgets/form_error.dart';
import '../../../core/widgets/form_screen.dart';
import '../../auth/state/auth_providers.dart';
import '../data/room_errors.dart';
import '../state/room_providers.dart';

/// Shown to people who are not in a room yet: create one, or join with a code.
class RoomGateScreen extends ConsumerStatefulWidget {
  const RoomGateScreen({super.key});

  @override
  ConsumerState<RoomGateScreen> createState() => _RoomGateScreenState();
}

class _RoomGateScreenState extends ConsumerState<RoomGateScreen> {
  final _roomName = TextEditingController();
  final _code = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _roomName.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    final name = _roomName.text.trim();
    if (name.isEmpty || name.length > 60) {
      setState(() => _error = 'Give the room a name up to 60 characters.');
      return;
    }
    await _run(() => ref.read(roomRepositoryProvider).createRoom(name));
  }

  Future<void> _join() async {
    final code = _code.text.trim();
    if (code.length != 8) {
      setState(() => _error = 'Invite codes have 8 characters.');
      return;
    }
    await _run(() => ref.read(roomRepositoryProvider).joinRoom(code));
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_loading) {
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await action();
      ref.invalidate(currentRoomProvider);
    } on Exception catch (error) {
      if (mounted) {
        setState(() => _error = roomErrorMessage(error));
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return FormScreen(
      title: 'Your room',
      message:
          'A room is where you and your friends share your days. Create one, or join a friend\'s with their code.',
      children: [
        Text('Create a room', style: textTheme.titleMedium),
        const SizedBox(height: CairnSpace.md),
        CairnTextField(
          label: 'Room name',
          hint: 'Study group',
          controller: _roomName,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _create(),
        ),
        const SizedBox(height: CairnSpace.md),
        CairnButton(
          label: 'Create room',
          loading: _loading,
          onPressed: _create,
        ),
        const SizedBox(height: CairnSpace.xl),
        const Divider(),
        const SizedBox(height: CairnSpace.xl),
        Text('Join with a code', style: textTheme.titleMedium),
        const SizedBox(height: CairnSpace.md),
        CairnTextField(
          label: 'Invite code',
          hint: '8 characters',
          controller: _code,
          textCapitalization: TextCapitalization.characters,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _join(),
        ),
        const SizedBox(height: CairnSpace.md),
        CairnButton(
          label: 'Join room',
          variant: CairnButtonVariant.secondary,
          onPressed: _loading ? null : _join,
        ),
        const SizedBox(height: CairnSpace.lg),
        FormError(_error),
        CairnButton(
          label: 'Log out',
          variant: CairnButtonVariant.ghost,
          onPressed: _loading
              ? null
              : () => ref.read(authRepositoryProvider).signOut(),
        ),
      ],
    );
  }
}
