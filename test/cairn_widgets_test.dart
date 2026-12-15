import 'package:cairn/core/models/task_status.dart';
import 'package:cairn/core/theme/cairn_theme.dart';
import 'package:cairn/core/widgets/cairn_button.dart';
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
}
