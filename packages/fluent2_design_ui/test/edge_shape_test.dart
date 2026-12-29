// What is drawn at a part's edge has the part's own corners: the ring of the focus, the line of an error, the shade under a mouse or a finger.
// Also where a style gives it a shape that isn't the design system's.
import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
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

List<Widget> _parts(Fluent2Style? style) => [
  Fluent2Button(style: style, onPressed: () {}, child: const Text('Save')),
  Fluent2FormField(
    labelText: 'Title',
    child: Fluent2TextField(style: style, onChanged: (_) {}),
  ),
  Fluent2FormField(
    labelText: 'Date',
    validationMessage: 'No such day',
    child: Fluent2TextField(style: style, onChanged: (_) {}),
  ),
  Fluent2Checkbox(
    label: const Text('Post'),
    value: true,
    style: style,
    onChanged: (_) {},
  ),
  Fluent2Switch(
    label: const Text('Loud'),
    value: true,
    style: style,
    onChanged: (_) {},
  ),
  Fluent2Select<String>(
    semanticLabel: 'Paper',
    value: 'A4',
    options: const [Fluent2Option('A4', 'A4')],
    style: style,
    onChanged: (_) {},
  ),
  Fluent2InteractionTag(
    const Text('Saved'),
    selected: true,
    style: style,
    onPressed: () {},
  ),
  Fluent2SplitButton(
    menuLabel: 'Send options',
    actions: [Fluent2SplitAction('Later', onPressed: () {})],
    style: style,
    onPressed: () {},
    child: const Text('Send'),
  ),
  Fluent2SegmentedButton<String>(
    semanticLabel: 'Period',
    segments: const [
      Fluent2ButtonSegment('Week', 'Week'),
      Fluent2ButtonSegment('Month', 'Month'),
    ],
    value: 'Week',
    style: style,
    onChanged: (_) {},
  ),
  SizedBox(
    width: 260,
    height: 150,
    child: Fluent2Board<String>(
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
        Fluent2App(
          home: Padding(
            padding: const EdgeInsets.all(40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 28,
              children: _parts(
                shape == null
                    ? null
                    : Fluent2Style(shape: WidgetStatePropertyAll(shape)),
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
