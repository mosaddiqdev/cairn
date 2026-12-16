import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/cairn_colors.dart';
import '../../../core/theme/cairn_tokens.dart';
import '../../../core/theme/cairn_type.dart';
import '../../../core/widgets/cairn_button.dart';
import '../../../core/widgets/screen_title.dart';
import '../../auth/state/auth_providers.dart';
import '../../rooms/state/room_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authUserProvider).value;
    final room = ref.watch(currentRoomProvider).value;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          CairnSpace.lg,
          CairnSpace.xl,
          CairnSpace.lg,
          CairnSpace.lg,
        ),
        children: [
          const ScreenTitle('Settings'),
          const SizedBox(height: CairnSpace.xl),
          _Section(
            title: 'Account',
            rows: [
              _InfoRow(label: 'Name', value: user?.displayName ?? ''),
              _InfoRow(label: 'Email', value: user?.email ?? ''),
            ],
          ),
          if (room != null) ...[
            const SizedBox(height: CairnSpace.xl),
            _Section(
              title: 'Room',
              rows: [
                _InfoRow(label: 'Name', value: room.name),
                _InviteCodeRow(code: room.inviteCode),
              ],
            ),
          ],
          const SizedBox(height: CairnSpace.xl),
          CairnButton(
            label: 'Log out',
            variant: CairnButtonVariant.secondary,
            onPressed: () => ref.read(authRepositoryProvider).signOut(),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.rows});

  final String title;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: CairnSpace.sm),
        const Divider(),
        for (final row in rows) ...[row, const Divider()],
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: CairnSpace.md),
      child: Row(
        children: [
          Text(
            label,
            style: textTheme.bodyMedium?.copyWith(color: CairnColors.textMuted),
          ),
          const SizedBox(width: CairnSpace.lg),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}

class _InviteCodeRow extends StatefulWidget {
  const _InviteCodeRow({required this.code});

  final String code;

  @override
  State<_InviteCodeRow> createState() => _InviteCodeRowState();
}

class _InviteCodeRowState extends State<_InviteCodeRow> {
  bool _copied = false;

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.code));
    if (!mounted) {
      return;
    }
    setState(() => _copied = true);
    await Future<void>.delayed(const Duration(seconds: 2));
    if (mounted) {
      setState(() => _copied = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          'Invite code',
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: CairnColors.textMuted),
        ),
        const Spacer(),
        Text(
          widget.code,
          style: CairnType.sans(
            16,
            weight: FontWeight.w600,
            letterSpacing: 1.5,
          ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
        ),
        const SizedBox(width: CairnSpace.sm),
        CairnButton(
          label: _copied ? 'Copied' : 'Copy',
          variant: CairnButtonVariant.ghost,
          expand: false,
          onPressed: _copy,
        ),
      ],
    );
  }
}
