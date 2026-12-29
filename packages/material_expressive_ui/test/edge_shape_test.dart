// What is drawn at a part's edge has the part's own corners: the ring of the focus, the line of an error, the shade under a mouse or a finger.
// Also where a style gives it a shape that isn't the design system's.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

const _shapes = <String, OutlinedBorder?>{
  'its own': null,
  'square': RoundedRectangleBorder(),
  'full': StadiumBorder(),
  'round, 20': RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(20)),
  ),
  'cut, 10': BeveledRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(10)),
  ),
};

List<Widget> _parts(ExpressiveComponentThemeData? style) => [
  ExpressiveFilledButton(
    style: style,
    onPressed: () {},
    child: const Text('Save'),
  ),
  ExpressiveTextField(labelText: 'Title', style: style, onChanged: (_) {}),
  ExpressiveTextField(
    labelText: 'Date',
    errorText: 'No such day',
    style: style,
    onChanged: (_) {},
  ),
  // No checkbox: its ring is Material's, a circle round the box.
  ExpressiveSwitch(
    semanticLabel: 'Loud',
    value: true,
    style: style,
    onChanged: (_) {},
  ),
  ExpressiveSelect<String>(
    labelText: 'Paper',
    value: 'A4',
    options: const [ExpressiveSelectOption('A4', 'A4')],
    style: style,
    onChanged: (_) {},
  ),
  ExpressiveChip.filter(
    const Text('Saved'),
    selected: true,
    style: style,
    onPressed: () {},
  ),
  ExpressiveSplitButton(
    const Text('Send'),
    menuLabel: 'Send options',
    menu: (context, close) => const SizedBox(),
    style: style,
    onPressed: () {},
  ),
  ExpressiveSegmentedButton<String>(
    segments: const [
      ExpressiveButtonSegment('Week', Text('Week')),
      ExpressiveButtonSegment('Month', Text('Month')),
    ],
    value: 'Week',
    style: style,
    onChanged: (_) {},
  ),
  SizedBox(
    width: 260,
    height: 150,
    child: ExpressiveBoard<String>(
      columns: const [
        RawBoardColumn(id: 'todo', label: 'To do', items: ['Write', 'Call']),
      ],
      labelOf: (item) => item,
      onMove: (_) {},
      itemBuilder: (context, item) => Text(item),
      style: style,
    ),
  ),
];

void main() {
  for (final MapEntry(key: name, value: shape) in _shapes.entries) {
    testWidgets('the shape $name', (tester) async {
      tester.view
        ..physicalSize = const Size(700, 1100)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ExpressiveApp(
          home: Padding(
            padding: const EdgeInsets.all(40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 28,
              children: _parts(
                shape == null
                    ? null
                    : ExpressiveComponentThemeData(
                        shape: WidgetStatePropertyAll(shape),
                      ),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(
        await tester.runDesignCheck(const DesignEdgeShapeCheck()),
        hasNoDesignProblems,
      );
    });
  }
}
