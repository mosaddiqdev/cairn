import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/cairn_colors.dart';
import '../../../core/theme/cairn_tokens.dart';
import '../../../core/theme/cairn_type.dart';
import '../../../core/widgets/avatar.dart';
import '../../../core/widgets/cairn_button.dart';
import '../../../core/widgets/screen_title.dart';
import '../../auth/data/app_user.dart';
import '../../auth/state/auth_providers.dart';
import '../../rooms/data/room.dart';
import '../../rooms/state/room_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authUserProvider).value;
    final room = ref.watch(currentRoomProvider).value;
    final members = ref.watch(roomMembersProvider).value ?? const {};

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          CairnSpace.xl - 4,
          CairnSpace.xl,
          CairnSpace.xl - 4,
          CairnSpace.xl,
        ),
        children: [
          const ScreenTitle('Settings'),
          const SizedBox(height: CairnSpace.xl),
          if (room != null) ...[
            _InviteCard(room: room),
            const SizedBox(height: CairnSpace.xl),
          ],
          if (user != null) _People(user: user, members: members),
          const SizedBox(height: CairnSpace.xl),
          Center(
            child: CairnButton(
              label: 'Log out',
              variant: CairnButtonVariant.destructive,
              expand: false,
              onPressed: () => ref.read(authRepositoryProvider).signOut(),
            ),
          ),
        ],
      ),
    );
  }
}

/// The room's name and invite code: the thing you share, so it leads the screen.
class _InviteCard extends StatefulWidget {
  const _InviteCard({required this.room});

  final Room room;

  @override
  State<_InviteCard> createState() => _InviteCardState();
}

class _InviteCardState extends State<_InviteCard> {
  bool _copied = false;

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.room.inviteCode));
    if (!mounted) {
      return;
    }
    setState(() => _copied = true);
    await Future<void>.delayed(const Duration(seconds: 2));
    if (mounted) {
      setState(() => _copied = false);
    }
  }

  /// "AB12CD34" is shown as "AB12 CD34" so it is easy to read out loud.
  String get _spaced {
    final code = widget.room.inviteCode;
    return code.length == 8
        ? '${code.substring(0, 4)} ${code.substring(4)}'
        : code;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(CairnSpace.xl - 4),
      decoration: BoxDecoration(
        color: CairnColors.raised,
        border: Border.all(color: CairnColors.border),
        borderRadius: BorderRadius.circular(CairnRadius.container),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.room.name, style: CairnType.serif(28)),
          const SizedBox(height: 4),
          Text(
            'Share this code so friends can join.',
            style: textTheme.bodyMedium?.copyWith(color: CairnColors.textMuted),
          ),
          const SizedBox(height: CairnSpace.md),
          Text(
            _spaced,
            style: CairnType.sans(
              30,
              weight: FontWeight.w600,
              letterSpacing: 3,
              height: 1.1,
            ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
          ),
          const SizedBox(height: CairnSpace.xl - 4),
          CairnButton(
            label: _copied ? 'Copied' : 'Copy invite code',
            onPressed: _copy,
          ),
        ],
      ),
    );
  }
}

class _People extends StatelessWidget {
  const _People({required this.user, required this.members});

  final AppUser user;
  final Map<String, String> members;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final others = [
      for (final entry in members.entries)
        if (entry.key != user.id) entry.value,
    ]..sort();
    final count = others.length + 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('People', style: textTheme.titleMedium),
            Text(
              '$count',
              style: textTheme.bodyMedium?.copyWith(
                color: CairnColors.textMuted,
              ),
            ),
          ],
        ),
        const SizedBox(height: CairnSpace.sm),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: CairnSpace.lg),
          decoration: BoxDecoration(
            color: CairnColors.surface,
            borderRadius: BorderRadius.circular(CairnRadius.container),
          ),
          child: Column(
            children: [
              _PersonRow(
                name: user.displayName,
                detail: user.email,
                trailing: 'You',
              ),
              for (final name in others) ...[
                const Divider(),
                _PersonRow(name: name),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _PersonRow extends StatelessWidget {
  const _PersonRow({required this.name, this.detail, this.trailing});

  final String name;
  final String? detail;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final sub = detail;
    final end = trailing;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 60),
      child: Row(
        children: [
          Avatar(name),
          const SizedBox(width: CairnSpace.md + 2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(name, style: textTheme.bodyLarge),
                if (sub != null)
                  Text(
                    sub,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyMedium?.copyWith(
                      color: CairnColors.textMuted,
                    ),
                  ),
              ],
            ),
          ),
          if (end != null)
            Text(
              end,
              style: textTheme.bodyMedium?.copyWith(
                color: CairnColors.textMuted,
              ),
            ),
        ],
      ),
    );
  }
}
