// At a keyboard: Tab brings the control it goes to into view, wherever the
// page has been scrolled.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/ui_core_test.dart';

Widget _app(Widget home) =>
    Fluent2App(debugShowCheckedModeBanner: false, home: home);

Widget _button(String label, VoidCallback onPressed) =>
    Fluent2Button(onPressed: onPressed, child: Text(label));

// Parts with a Tab order of their own, which hand on the app's way of bringing
// a control into view.
List<Widget> _parts() => [
  Fluent2RadioGroup<String>(
    label: const Text('Digest'),
    value: 'daily',
    onChanged: (_) {},
    options: const [
      Fluent2Radio('daily', Text('Daily')),
      Fluent2Radio('weekly', Text('Weekly')),
    ],
  ),
  Fluent2SegmentedButton(
    semanticLabel: 'View',
    segments: const [
      Fluent2ButtonSegment('day', 'Day'),
      Fluent2ButtonSegment('week', 'Week'),
    ],
    value: 'day',
    onChanged: (_) {},
  ),
  Fluent2Calendar(value: DateTime(2026, 11, 12), onChanged: (_) {}),
];

void main() {
  testWidgets('Tab brings a control scrolled out of sight into view', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 1; i <= 15; i++) _button('Row $i', () {}),
              ..._parts(),
              for (var i = 16; i <= 30; i++) _button('Row $i', () {}),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      await tester.runDesignCheck(const DesignFocusInViewCheck()),
      hasNoDesignProblems,
    );
  });
}
