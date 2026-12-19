import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../../../core/theme/cairn_colors.dart';
import '../../../core/theme/cairn_tokens.dart';
import '../../../core/theme/cairn_type.dart';
import '../../../core/utils/day.dart';
import '../../../core/widgets/cairn_button.dart';
import '../../../core/widgets/screen_title.dart';
import '../../../core/widgets/task_row.dart';
import '../../review/data/review.dart';
import '../../tasks/data/day_tally.dart';
import '../state/history_providers.dart';

/// The shade of a calendar day: more of the day finished, more accent.
Color _levelColor(int level) {
  return switch (level) {
    0 => CairnColors.surface,
    1 => CairnColors.accent.withValues(alpha: 0.22),
    2 => CairnColors.accent.withValues(alpha: 0.45),
    3 => CairnColors.accent.withValues(alpha: 0.72),
    _ => CairnColors.accent,
  };
}

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(monthTallyProvider);
    ref.invalidate(dayViewProvider);
    ref.invalidate(dayReviewProvider);
    await ref
        .read(monthTallyProvider.future)
        .then<void>((_) {}, onError: (Object _) {});
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider);
    final state = ref.watch(historyControllerProvider);
    final tally =
        ref.watch(monthTallyProvider).value ?? const <int, DayTally>{};
    final controller = ref.read(historyControllerProvider.notifier);
    final month = state.month;
    final isCurrentMonth =
        month.year == today.year && month.month == today.month;
    final blanks = leadingBlanks(month);
    final title = month.year == today.year
        ? monthName(month)
        : '${monthName(month)} ${month.year}';

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () => _refresh(ref),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            CairnSpace.xl - 4,
            CairnSpace.xl,
            CairnSpace.xl - 4,
            CairnSpace.xl,
          ),
          children: [
            const ScreenTitle('History'),
            const SizedBox(height: CairnSpace.xl),
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  tooltip: 'Previous month',
                  color: CairnColors.textMuted,
                  icon: const Icon(PhosphorIconsRegular.caretLeft),
                  onPressed: () => controller.shiftMonth(-1),
                ),
                IconButton(
                  tooltip: 'Next month',
                  color: CairnColors.textMuted,
                  icon: const Icon(PhosphorIconsRegular.caretRight),
                  onPressed: isCurrentMonth
                      ? null
                      : () => controller.shiftMonth(1),
                ),
              ],
            ),
            const SizedBox(height: CairnSpace.sm),
            Row(
              spacing: 6,
              children: [
                for (final letter in const ['M', 'T', 'W', 'T', 'F', 'S', 'S'])
                  Expanded(
                    child: Center(
                      child: Text(
                        letter,
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 6,
                crossAxisSpacing: 6,
                mainAxisExtent: 44,
              ),
              itemCount: blanks + daysInMonth(month),
              itemBuilder: (context, index) {
                if (index < blanks) {
                  return const SizedBox.shrink();
                }
                final day = index - blanks + 1;
                final date = DateTime(month.year, month.month, day);
                final dayTally = tally[day];
                return _DayCell(
                  day: day,
                  level: dayTally?.level ?? 0,
                  isFuture: date.isAfter(today),
                  isToday: date == today,
                  selected: date == state.day,
                  semanticLabel:
                      '${dayAndMonth(date)}, ${dayTally == null ? 'no tasks' : '${dayTally.done} of ${dayTally.total} done'}',
                  onTap: () => controller.selectDay(date),
                );
              },
            ),
            const SizedBox(height: CairnSpace.md),
            const _Legend(),
            const SizedBox(height: CairnSpace.xl),
            const _DayDetails(),
          ],
        ),
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.level,
    required this.isFuture,
    required this.isToday,
    required this.selected,
    required this.semanticLabel,
    required this.onTap,
  });

  final int day;
  final int level;
  final bool isFuture;
  final bool isToday;
  final bool selected;
  final String semanticLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final onShade = level >= 3 && !isFuture;
    final textColor = isFuture
        ? CairnColors.textMuted
        : onShade
        ? CairnColors.canvas
        : CairnColors.text;

    return Semantics(
      button: !isFuture,
      selected: selected,
      label: semanticLabel,
      child: ExcludeSemantics(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: Material(
                color: isFuture ? Colors.transparent : _levelColor(level),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(CairnRadius.container),
                  side: isFuture
                      ? const BorderSide(color: CairnColors.borderSubtle)
                      : BorderSide.none,
                ),
                child: InkWell(
                  onTap: isFuture ? null : onTap,
                  borderRadius: BorderRadius.circular(CairnRadius.container),
                  child: Center(
                    child: Text(
                      '$day',
                      style: CairnType.sans(
                        14,
                        weight: isToday ? FontWeight.w600 : FontWeight.w500,
                        color: textColor,
                        height: 1,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (selected)
              Positioned(
                left: -3,
                top: -3,
                right: -3,
                bottom: -3,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(13),
                      border: Border.all(color: CairnColors.text, width: 1.5),
                    ),
                  ),
                ),
              ),
            if (isToday)
              Positioned(
                left: 0,
                right: 0,
                bottom: 5,
                child: Center(
                  child: Container(
                    width: 4,
                    height: 4,
                    decoration: BoxDecoration(
                      color: onShade ? CairnColors.canvas : CairnColors.text,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodySmall;
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      spacing: 6,
      children: [
        Text('Less', style: style),
        for (final level in const [0, 2, 3, 4])
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              color: _levelColor(level),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        Text('More', style: style),
      ],
    );
  }
}

/// The selected day: who finished what, your review note, and your tasks.
class _DayDetails extends ConsumerWidget {
  const _DayDetails();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final day = ref.watch(historyControllerProvider.select((s) => s.day));
    final view = ref.watch(dayViewProvider);
    final review = ref.watch(dayReviewProvider).value;
    final textTheme = Theme.of(context).textTheme;

    return view.when(
      skipLoadingOnReload: true,
      loading: () => const Padding(
        padding: EdgeInsets.all(CairnSpace.lg),
        child: Center(
          child: SizedBox.square(
            dimension: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: CairnColors.textMuted,
            ),
          ),
        ),
      ),
      error: (_, _) => Text(
        "Couldn't load this day. Pull down to try again.",
        style: textTheme.bodyMedium,
      ),
      data: (data) {
        if (data == null) {
          return const SizedBox.shrink();
        }
        final mine = [...data.done, ...data.upNext];
        final friendLines = [
          for (final friend in data.friends)
            if (friend.tasks.isNotEmpty)
              '${friend.name} finished ${friend.done} of ${friend.tasks.length}.',
        ];
        final mineLine = data.total == 0
            ? 'You planned nothing.'
            : 'You finished ${data.done.length} of ${data.total}.';
        final summary = data.total == 0 && friendLines.isEmpty
            ? 'Nothing was planned this day.'
            : [mineLine, ...friendLines].join(' ');
        final mood = review?.mood;
        final note = review?.note ?? '';

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${weekdayName(day)} ${day.day}',
                    style: textTheme.titleLarge,
                  ),
                ),
                if (mood != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: CairnColors.raised,
                      border: Border.all(color: CairnColors.border),
                      borderRadius: BorderRadius.circular(CairnRadius.control),
                    ),
                    child: Text(
                      moodLabels[mood - 1],
                      style: CairnType.sans(
                        12,
                        weight: FontWeight.w500,
                        height: 1.3,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: CairnSpace.sm),
            Text(summary, style: textTheme.bodyLarge),
            if (note.isNotEmpty) ...[
              const SizedBox(height: CairnSpace.xl - 4),
              Text(note, style: CairnType.serif(24, height: 1.25)),
            ],
            if (mine.isNotEmpty) ...[
              const SizedBox(height: CairnSpace.xl),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Your tasks', style: textTheme.titleMedium),
                  Text(
                    '${mine.length}',
                    style: textTheme.bodyMedium?.copyWith(
                      color: CairnColors.textMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              for (var i = 0; i < mine.length; i++) ...[
                if (i > 0) const Divider(indent: 34),
                TaskRow(title: mine[i].title, status: mine[i].status),
              ],
            ],
          ],
        );
      },
    );
  }
}
