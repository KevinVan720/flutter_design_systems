// At a keyboard: Tab brings the control it goes to into view, wherever the
// page has been scrolled.
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

Widget _app(Widget home) =>
    RetroDesktopApp(debugShowCheckedModeBanner: false, home: home);

Widget _button(String label, VoidCallback onPressed) =>
    RetroDesktopButton(Text(label), onPressed: onPressed);

// Parts with a Tab order of their own, which hand on the app's way of bringing
// a control into view.
List<Widget> _parts() => [
  RetroDesktopRadioGroup(
    labelText: 'Appearance',
    value: 'day',
    options: const [
      RetroDesktopRadio('day', 'Day'),
      RetroDesktopRadio('night', 'Night'),
    ],
    onChanged: (_) {},
  ),
  RetroDesktopSegmentedButton(
    label: const Text('View'),
    value: 'list',
    segments: const [
      RetroDesktopButtonSegment('list', 'List'),
      RetroDesktopButtonSegment('grid', 'Grid'),
    ],
    onChanged: (_) {},
  ),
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
