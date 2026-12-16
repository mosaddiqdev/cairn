import 'package:cairn/app.dart';
import 'package:cairn/core/widgets/cairn_tab_bar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('opens on Today and switches tabs', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: CairnApp()));
    await tester.pumpAndSettle();

    expect(
      find.text('Your plan for the day will appear here.'),
      findsOneWidget,
    );
    expect(find.text('Earlier days will appear here.'), findsNothing);

    await tester.tap(
      find.descendant(
        of: find.byType(CairnTabBar),
        matching: find.text('History'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Earlier days will appear here.'), findsOneWidget);
    expect(find.text('Your plan for the day will appear here.'), findsNothing);
  });
}
