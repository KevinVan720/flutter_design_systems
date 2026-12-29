// What is drawn at a part's edge has the part's own corners: the ring of the focus, the line of an error, the shade under a mouse or a finger.
// Also where a style gives it a shape that isn't the design system's.
import 'package:flutter_test/flutter_test.dart';
import 'package:brutal_ui/brutal_ui.dart';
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

List<Widget> _parts(BrutalStyle? style) => [
  BrutalButton(style: style, onPressed: () {}, child: const Text('Save')),
  BrutalTextField(labelText: 'Title', style: style, onChanged: (_) {}),
  BrutalTextField(
    labelText: 'Date',
    errorText: 'No such day',
    style: style,
    onChanged: (_) {},
  ),
  BrutalCheckbox(
    semanticLabel: 'Post',
    value: true,
    style: style,
    onChanged: (_) {},
  ),
  BrutalSwitch(
    semanticLabel: 'Loud',
    value: true,
    style: style,
    onChanged: (_) {},
  ),
  BrutalSelect<String>(
    labelText: 'Paper',
    value: 'A4',
    items: const [BrutalSelectItem(value: 'A4', label: Text('A4'))],
    style: style,
    onChanged: (_) {},
  ),
  BrutalChip(
    label: const Text('Saved'),
    selected: true,
    style: style,
    onSelected: (_) {},
  ),
  BrutalSplitButton(
    menuLabel: 'Send options',
    actions: [BrutalMenuItem(label: const Text('Later'), onPressed: () {})],
    style: style,
    onPressed: () {},
    child: const Text('Send'),
  ),
  BrutalSegmentedButton<String>(
    semanticLabel: 'Period',
    segments: const [
      BrutalSegment(value: 'Week', label: Text('Week')),
      BrutalSegment(value: 'Month', label: Text('Month')),
    ],
    value: 'Week',
    onChanged: (_) {},
    style: style,
  ),
  SizedBox(
    width: 260,
    height: 150,
    child: BrutalBoard<String>(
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
        BrutalApp(
          home: Padding(
            padding: const EdgeInsets.all(40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 28,
              children: _parts(
                shape == null
                    ? null
                    : BrutalStyle(shape: WidgetStatePropertyAll(shape)),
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
