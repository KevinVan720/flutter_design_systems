// What is drawn at a part's edge has the part's own corners: the ring of the focus, the line of an error, the shade under a mouse or a finger.
// Also where a style gives it a shape that isn't the design system's.
import 'package:flutter_test/flutter_test.dart';
import 'package:carbon_ui/carbon_ui.dart';
import 'package:ui_core/ui_core.dart';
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

List<Widget> _parts(CarbonStyle? style) => [
  CarbonButton.primary(
    style: style,
    onPressed: () {},
    child: const Text('Save'),
  ),
  CarbonTextField(labelText: 'Title', style: style, onChanged: (_) {}),
  CarbonTextField(
    labelText: 'Date',
    errorText: 'No such day',
    style: style,
    onChanged: (_) {},
  ),
  CarbonCheckbox(
    semanticLabel: 'Post',
    value: true,
    style: style,
    onChanged: (_) {},
  ),
  CarbonSwitch(
    semanticLabel: 'Loud',
    value: true,
    style: style,
    onChanged: (_) {},
  ),
  CarbonSelect<String>(
    labelText: 'Paper',
    value: 'A4',
    items: const [CarbonSelectItem(value: 'A4', label: 'A4')],
    style: style,
    onChanged: (_) {},
  ),
  CarbonChip(
    label: const Text('Saved'),
    selected: true,
    style: style,
    onSelected: (_) {},
  ),
  CarbonSplitButton(
    label: const Text('Send'),
    menuLabel: 'Send options',
    actions: [RawSplitAction(label: 'Later', onPressed: () {})],
    style: style,
    onPressed: () {},
  ),
  CarbonSegmentedButton<String>(
    semanticLabel: 'Period',
    segments: const [
      CarbonSegment(value: 'Week', label: 'Week'),
      CarbonSegment(value: 'Month', label: 'Month'),
    ],
    selected: const {'Week'},
    onSelectionChanged: (_) {},
    style: style,
  ),
  SizedBox(
    width: 260,
    height: 150,
    child: CarbonBoard<String>(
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
        CarbonApp(
          home: Padding(
            padding: const EdgeInsets.all(40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 28,
              children: _parts(
                shape == null
                    ? null
                    : CarbonStyle(shape: WidgetStatePropertyAll(shape)),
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
