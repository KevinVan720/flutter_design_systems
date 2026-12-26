// At a keyboard: Tab brings the control it goes to into view, wherever the
// page has been scrolled, and the command palette's field stays where it
// opened as its list gets shorter.
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

Widget _app(Widget home) =>
    NeumorphicApp(debugShowCheckedModeBanner: false, home: home);

Widget _button(String label, VoidCallback onPressed) =>
    NeumorphicButton(onPressed: onPressed, child: Text(label));

// Parts with a Tab order of their own, which hand on the app's way of bringing
// a control into view.
List<Widget> _parts() => [
  NeumorphicRadioGroup<String>(
    semanticLabel: 'Time',
    options: const [
      NeumorphicRadio('day', label: Text('Day')),
      NeumorphicRadio('night', label: Text('Night')),
    ],
    value: 'day',
    onChanged: (_) {},
  ),
  NeumorphicSegmentedButton<String>(
    semanticLabel: 'Period',
    segments: const [
      NeumorphicButtonSegment('day', label: Text('Day')),
      NeumorphicButtonSegment('week', label: Text('Week')),
    ],
    value: 'day',
    onChanged: (_) {},
  ),
];

void main() {
  testWidgets('Tab brings a control scrolled out of sight into view', (
    tester,
  ) async {
    // Wide enough for the rail.
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(1440, 900);
    addTearDown(tester.view.reset);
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
        NeumorphicChromeScope(
          brand: const NeumorphicBrand(name: Text('Notes')),
          nav: const [
            NeumorphicNavItem(label: Text('Home'), icon: SizedBox()),
            NeumorphicNavItem(label: Text('Saved'), icon: SizedBox()),
          ],
          selectedIndex: 0,
          child: NeumorphicScaffold(scroll: false, body: page),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      await tester.runDesignCheck(const DesignFocusInViewCheck()),
      hasNoDesignProblems,
    );
  });

  testWidgets("the command palette's field stays where it opened", (
    tester,
  ) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(1440, 900);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _app(
        Center(
          child: Builder(
            builder: (context) => KeyedSubtree(
              key: const ValueKey('open'),
              child: _button(
                'Open',
                () => showNeumorphicCommand(
                  context,
                  commands: [
                    for (var i = 0; i < 12; i++)
                      RawCommand(label: 'Command $i', onPressed: () {}),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('open')));
    await tester.pumpAndSettle();
    expect(
      await tester.runDesignCheck(
        const DesignPaletteFieldCheck(queries: ['11', 'zzzz']),
      ),
      hasNoDesignProblems,
    );
  });
}
