import 'package:cairn/app.dart';
import 'package:cairn/core/models/task_status.dart';
import 'package:cairn/core/widgets/cairn_tab_bar.dart';
import 'package:cairn/features/auth/data/app_user.dart';
import 'package:cairn/features/auth/state/auth_providers.dart';
import 'package:cairn/features/review/state/review_providers.dart';
import 'package:cairn/features/rooms/data/room.dart';
import 'package:cairn/features/rooms/state/room_providers.dart';
import 'package:cairn/features/tasks/data/task.dart';
import 'package:cairn/features/tasks/state/task_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fake_review_repository.dart';
import 'support/fake_task_repository.dart';

const _user = AppUser(id: 'u1', email: 'ana@example.com', displayName: 'Ana');
const _room = Room(id: 'r1', name: 'Study group', inviteCode: 'AB12CD34');

List<Task> _seed() => [
  const Task(
    id: 't1',
    userId: 'u1',
    title: 'Revise flashcards',
    status: TaskStatus.pending,
    position: 0,
  ),
  const Task(
    id: 't2',
    userId: 'u1',
    title: 'Read chapter 4',
    status: TaskStatus.done,
    position: 1,
  ),
  const Task(
    id: 't3',
    userId: 'u2',
    title: 'Calculus worksheet',
    status: TaskStatus.pending,
    position: 0,
  ),
];

Widget _app({
  AppUser? user,
  Room? room,
  FakeTaskRepository? tasks,
  FakeReviewRepository? reviews,
}) {
  return ProviderScope(
    overrides: [
      authUserProvider.overrideWith((ref) => Stream.value(user)),
      currentRoomProvider.overrideWith((ref) async => room),
      roomMembersProvider.overrideWith(
        (ref) async => {'u1': 'Ana', 'u2': 'Ben'},
      ),
      taskRepositoryProvider.overrideWithValue(
        tasks ?? FakeTaskRepository(_seed()),
      ),
      reviewRepositoryProvider.overrideWithValue(
        reviews ?? FakeReviewRepository(),
      ),
    ],
    child: const CairnApp(),
  );
}

/// A phone-sized screen, so nothing is below the fold.
void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> _openTab(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(of: find.byType(CairnTabBar), matching: find.text(label)),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Today shows my tasks and a summary of my friend', (
    tester,
  ) async {
    _phone(tester);
    await tester.pumpWidget(_app(user: _user, room: _room));
    await tester.pumpAndSettle();

    expect(find.text('Up next'), findsOneWidget);
    expect(find.text('Revise flashcards'), findsOneWidget);
    expect(find.text('Done'), findsOneWidget);
    expect(find.text('Read chapter 4'), findsOneWidget);
    expect(find.text('Ben'), findsWidgets);
    expect(find.text('Next: Calculus worksheet'), findsOneWidget);
  });

  testWidgets('tapping a task marks it done', (tester) async {
    _phone(tester);
    final repository = FakeTaskRepository(_seed());
    await tester.pumpWidget(_app(user: _user, room: _room, tasks: repository));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Revise flashcards'));
    await tester.pumpAndSettle();

    expect(repository.statuses['t1'], TaskStatus.done);
    expect(find.text('Up next'), findsNothing);
  });

  testWidgets('adding a task puts it in Up next', (tester) async {
    _phone(tester);
    final repository = FakeTaskRepository(_seed());
    await tester.pumpWidget(_app(user: _user, room: _room, tasks: repository));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('add-task')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Write the lab summary');
    await tester.tap(find.widgetWithText(FilledButton, 'Add task'));
    await tester.pumpAndSettle();

    expect(find.text('Write the lab summary'), findsOneWidget);
    expect(find.text('What will you do?'), findsNothing);
    expect(repository.tasks.length, 4);
  });

  testWidgets('a review saves the mood and note and marks the rest missed', (
    tester,
  ) async {
    _phone(tester);
    final tasks = FakeTaskRepository(_seed());
    final reviews = FakeReviewRepository();
    await tester.pumpWidget(
      _app(user: _user, room: _room, tasks: tasks, reviews: reviews),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Review your day'));
    await tester.tap(find.text('Review your day'));
    await tester.pumpAndSettle();

    expect(find.text('You finished 1 of 2 tasks.'), findsOneWidget);
    expect(find.text('Not finished'), findsOneWidget);

    await tester.tap(find.text('Good'));
    await tester.enterText(find.byType(TextField), 'Too many tabs open.');
    await tester.tap(find.widgetWithText(FilledButton, 'Save review'));
    await tester.pumpAndSettle();

    expect(reviews.saves, 1);
    expect(reviews.savedMood, 4);
    expect(reviews.savedNote, 'Too many tabs open.');
    expect(tasks.markedPendingMissed, isTrue);
    expect(find.text('Up next'), findsOneWidget);
    expect(find.text('Edit your review'), findsOneWidget);
  });

  testWidgets('switches between tabs', (tester) async {
    _phone(tester);
    await tester.pumpWidget(_app(user: _user, room: _room));
    await tester.pumpAndSettle();

    await _openTab(tester, 'History');

    expect(find.text('Earlier days will appear here.'), findsOneWidget);
    expect(find.text('Revise flashcards'), findsNothing);
  });

  testWidgets('settings leads with the invite code and lists people', (
    tester,
  ) async {
    _phone(tester);
    await tester.pumpWidget(_app(user: _user, room: _room));
    await tester.pumpAndSettle();

    await _openTab(tester, 'Settings');

    expect(find.text('Study group'), findsOneWidget);
    expect(find.text('AB12 CD34'), findsOneWidget);
    expect(find.text('Copy invite code'), findsOneWidget);
    expect(find.text('Ana'), findsOneWidget);
    expect(find.text('ana@example.com'), findsOneWidget);
    expect(find.text('You'), findsOneWidget);
    expect(find.text('Ben'), findsOneWidget);
  });

  testWidgets('signed out: the welcome screen leads to sign up', (
    tester,
  ) async {
    _phone(tester);
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    expect(find.text('Get started'), findsOneWidget);
    expect(find.text('I already have an account'), findsOneWidget);
    expect(find.byType(CairnTabBar), findsNothing);

    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();

    expect(
      find.text('Your name is what your friends will see.'),
      findsOneWidget,
    );
  });

  testWidgets('signed out: the welcome screen leads to log in', (tester) async {
    _phone(tester);
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    await tester.tap(find.text('I already have an account'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back.'), findsOneWidget);
    expect(find.text('New here? Create an account'), findsOneWidget);
  });

  testWidgets('signed in without a room: asks to create or join one', (
    tester,
  ) async {
    _phone(tester);
    await tester.pumpWidget(_app(user: _user));
    await tester.pumpAndSettle();

    expect(find.text('Create room'), findsOneWidget);
    expect(find.text('Join room'), findsOneWidget);
    expect(find.byType(CairnTabBar), findsNothing);
  });
}
