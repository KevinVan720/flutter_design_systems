// At a keyboard: Tab brings the control it goes to into view, wherever the
// page has been scrolled, and the command palette's field stays where it
// opened as its list gets shorter.
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';
import 'package:ui_core/ui_core.dart' show rawFocusInView;
import 'package:ui_core_test/ui_core_test.dart';

Widget _app(Widget home) =>
    FrostedApp(debugShowCheckedModeBanner: false, home: home);

Widget _button(String label, VoidCallback onPressed) =>
    FrostedButton(onPressed: onPressed, child: Text(label));

// Parts with a Tab order of their own, which hand on the app's way of bringing
// a control into view.
List<Widget> _parts() => [
  FrostedRadioGroup<String>(
    labelText: 'Delivery',
    value: 'standard',
    onChanged: (_) {},
    options: const [
      FrostedRadio('standard', Text('Standard')),
      FrostedRadio('express', Text('Express')),
    ],
  ),
  FrostedFilterChipGroup(
    options: const [
      FrostedFilterOption('all', Text('All')),
      FrostedFilterOption('in', Text('Money in')),
    ],
    value: 'all',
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
            FrostedNavigationRail(
              items: const [
                FrostedNavItem(SizedBox(), Text('Home')),
                FrostedNavItem(SizedBox(), Text('Saved')),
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
                () => FrostedCommand.show(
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
