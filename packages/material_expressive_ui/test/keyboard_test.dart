// At a keyboard: Tab brings the control it goes to into view, wherever the
// page has been scrolled.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:ui_core/ui_core.dart' show rawFocusInView;
import 'package:ui_core_test/ui_core_test.dart';

Widget _app(Widget home) =>
    ExpressiveApp(debugShowCheckedModeBanner: false, home: home);

Widget _button(String label, VoidCallback onPressed) =>
    ExpressiveFilledButton(onPressed: onPressed, child: Text(label));

// Parts with a Tab order of their own, which hand on the app's way of bringing
// a control into view.
List<Widget> _parts() => [
  ExpressiveRadioGroup<String>(
    value: 'monthly',
    onChanged: (_) {},
    options: const [
      ExpressiveRadioOption(value: 'monthly', label: Text('Monthly')),
      ExpressiveRadioOption(value: 'yearly', label: Text('Yearly')),
    ],
  ),
  ExpressiveSegmentedButton<int>(
    segments: const [
      ExpressiveButtonSegment(0, Text('Day')),
      ExpressiveButtonSegment(1, Text('Week')),
    ],
    value: 0,
    onChanged: (_) {},
  ),
];

void main() {
  testWidgets('Tab brings a control scrolled out of sight into view', (
    tester,
  ) async {
    final page = SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 1; i <= 15; i++) _button('Row $i', () {}),
          ..._parts(),
          for (var i = 16; i <= 30; i++) _button('Row $i', () {}),
        ],
      ),
    );
    await tester.pumpWidget(
      _app(
        Row(
          children: [
            ExpressiveNavigationRail(
              destinations: const [
                ExpressiveNavItem(SizedBox(), Text('Home')),
                ExpressiveNavItem(SizedBox(), Text('Saved')),
              ],
              selectedIndex: 0,
              onDestinationSelected: (_) {},
            ),
            // A group of its own, as a shell gives its page: Tab goes from the
            // rail to the page's first control.
            Expanded(
              child: FocusTraversalGroup(
                policy: ReadingOrderTraversalPolicy(
                  requestFocusCallback: rawFocusInView,
                ),
                child: page,
              ),
            ),
          ],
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
