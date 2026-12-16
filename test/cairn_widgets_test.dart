import 'package:cairn/core/models/task_status.dart';
import 'package:cairn/core/theme/cairn_theme.dart';
import 'package:cairn/core/widgets/cairn_button.dart';
import 'package:cairn/core/widgets/cairn_tab_bar.dart';
import 'package:cairn/core/widgets/status_icon.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _host(Widget child) {
  return MaterialApp(
    theme: cairnTheme,
    home: Scaffold(body: Center(child: child)),
  );
}

void main() {
  testWidgets('CairnButton calls onPressed when tapped', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _host(CairnButton(label: 'Save', onPressed: () => taps++)),
    );

    await tester.tap(find.text('Save'));
    await tester.pump();

    expect(taps, 1);
  });

  testWidgets('CairnButton ignores taps while loading', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _host(CairnButton(label: 'Save', loading: true, onPressed: () => taps++)),
    );

    await tester.tap(find.byType(FilledButton));
    await tester.pump();

    expect(taps, 0);
    expect(find.text('Save'), findsNothing);
  });

  testWidgets('StatusIcon exposes the status to screen readers', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(_host(const StatusIcon(TaskStatus.done)));

    expect(find.bySemanticsLabel('Done'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('CairnTabBar reports the tapped tab', (tester) async {
    var selected = -1;
    await tester.pumpWidget(
      MaterialApp(
        theme: cairnTheme,
        home: Scaffold(
          bottomNavigationBar: CairnTabBar(
            tabs: const [
              CairnTab(
                label: 'One',
                icon: Icons.circle_outlined,
                activeIcon: Icons.circle,
              ),
              CairnTab(
                label: 'Two',
                icon: Icons.square_outlined,
                activeIcon: Icons.square,
              ),
            ],
            currentIndex: 0,
            onSelected: (index) => selected = index,
          ),
        ),
      ),
    );

    await tester.tap(find.text('Two'));
    await tester.pump();

    expect(selected, 1);
  });
}
