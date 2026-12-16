import 'package:cairn/app.dart';
import 'package:cairn/core/widgets/cairn_tab_bar.dart';
import 'package:cairn/features/auth/data/app_user.dart';
import 'package:cairn/features/auth/state/auth_providers.dart';
import 'package:cairn/features/rooms/data/room.dart';
import 'package:cairn/features/rooms/state/room_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _user = AppUser(id: 'u1', email: 'ana@example.com', displayName: 'Ana');
const _room = Room(id: 'r1', name: 'Study group', inviteCode: 'AB12CD34');

Widget _app({AppUser? user, Room? room}) {
  return ProviderScope(
    overrides: [
      authUserProvider.overrideWith((ref) => Stream.value(user)),
      currentRoomProvider.overrideWith((ref) async => room),
    ],
    child: const CairnApp(),
  );
}

Future<void> _openTab(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(of: find.byType(CairnTabBar), matching: find.text(label)),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('signed in with a room: opens Today and switches tabs', (
    tester,
  ) async {
    await tester.pumpWidget(_app(user: _user, room: _room));
    await tester.pumpAndSettle();

    expect(
      find.text('Your plan for the day will appear here.'),
      findsOneWidget,
    );
    expect(find.text('Earlier days will appear here.'), findsNothing);

    await _openTab(tester, 'History');

    expect(find.text('Earlier days will appear here.'), findsOneWidget);
    expect(find.text('Your plan for the day will appear here.'), findsNothing);
  });

  testWidgets('settings shows the account and the invite code', (tester) async {
    await tester.pumpWidget(_app(user: _user, room: _room));
    await tester.pumpAndSettle();

    await _openTab(tester, 'Settings');

    expect(find.text('Ana'), findsOneWidget);
    expect(find.text('ana@example.com'), findsOneWidget);
    expect(find.text('Study group'), findsOneWidget);
    expect(find.text('AB12CD34'), findsOneWidget);
  });

  testWidgets('signed out: shows the log in screen', (tester) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    expect(
      find.text('Use the email and password you signed up with.'),
      findsOneWidget,
    );
    expect(find.text('Create an account'), findsOneWidget);
    expect(find.byType(CairnTabBar), findsNothing);
  });

  testWidgets('signed in without a room: asks to create or join one', (
    tester,
  ) async {
    await tester.pumpWidget(_app(user: _user));
    await tester.pumpAndSettle();

    expect(find.text('Create room'), findsOneWidget);
    expect(find.text('Join room'), findsOneWidget);
    expect(find.byType(CairnTabBar), findsNothing);
  });
}
