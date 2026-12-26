// At a keyboard: Tab brings the control it goes to into view, wherever the
// page has been scrolled, and the command palette's field stays where it
// opened as its list gets shorter.
import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/streamline_ui.dart';
import 'package:ui_core/ui_core.dart'
    show RawDataColumn, RawDataTableController;
import 'package:ui_core_test/ui_core_test.dart';

Widget _app(Widget home) =>
    StreamlineApp(debugShowCheckedModeBanner: false, home: home);

Widget _button(String label, VoidCallback onPressed) =>
    StreamlineButton(onPressed: onPressed, child: Text(label));

// Parts with a Tab order of their own, which hand on the app's way of bringing
// a control into view.
List<Widget> _parts() => [
  StreamlineRadioGroup<String>(
    legendText: 'Fare',
    options: const ['Economy', 'First'],
    labelOf: (v) => v,
    groupValue: 'First',
    onChanged: (_) {},
  ),
  StreamlineSegmentedButton<String>(
    options: const [
      StreamlineToggleOption(value: 'economy', label: 'Economy'),
      StreamlineToggleOption(value: 'first', label: 'First'),
    ],
    value: 'first',
    onChanged: (_) {},
  ),
  StreamlineDataTable<String>(
    controller: _table(),
    cellBuilder: (context, row, column) => Text(row),
  ),
  StreamlineColorPicker(value: const Color(0xFFB3261E), onChanged: (_) {}),
];

RawDataTableController<String> _table() {
  final table = RawDataTableController<String>(
    rows: const ['Kettle', 'Toaster'],
    columns: [RawDataColumn(id: 'name', label: 'Name', sortKey: (row) => row)],
  );
  addTearDown(table.dispose);
  return table;
}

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
        StreamlineScaffold(
          destinations: const [
            StreamlineDestination(icon: SizedBox(), label: 'Home'),
            StreamlineDestination(icon: SizedBox(), label: 'Saved'),
          ],
          selectedIndex: 0,
          onDestinationSelected: (_) {},
          body: StreamlineSplitView(first: page, second: const SizedBox()),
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
                () => showStreamlineCommandPalette(
                  context,
                  commands: [
                    for (var i = 0; i < 12; i++)
                      StreamlineCommand(label: 'Command $i', onPressed: () {}),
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
