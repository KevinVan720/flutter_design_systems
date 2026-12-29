// What is drawn at a part's edge has the part's own corners: the groove and the light round it, the line of an error, the shade under a mouse or a finger.
// Also where a style gives it a shape that isn't the design system's.
import 'package:flutter_test/flutter_test.dart';
import 'package:appliance_ui/appliance_ui.dart';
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

List<Widget> _parts(ApplianceStyle? style) => [
  ApplianceButton(style: style, onPressed: () {}, child: const Text('Save')),
  ApplianceTextField(labelText: 'Title', style: style, onChanged: (_) {}),
  ApplianceTextField(
    labelText: 'Date',
    errorText: 'No such day',
    style: style,
    onChanged: (_) {},
  ),
  ApplianceCheckbox(
    semanticLabel: 'Post',
    value: true,
    style: style,
    onChanged: (_) {},
  ),
  ApplianceSwitch(
    semanticLabel: 'Loud',
    value: true,
    style: style,
    onChanged: (_) {},
  ),
  ApplianceSelect<String>(
    labelText: 'Paper',
    value: 'A4',
    items: const [ApplianceSelectItem(value: 'A4', label: Text('A4'))],
    style: style,
    onChanged: (_) {},
  ),
  ApplianceChip(
    const Text('Saved'),
    selected: true,
    style: style,
    onSelected: (_) {},
  ),
  ApplianceSplitButton(
    label: const Text('Send'),
    menuLabel: 'Send options',
    actions: [RawSplitAction(label: 'Later', onPressed: () {})],
    style: style,
    onPressed: () {},
  ),
  ApplianceSegmentedButton<String>(
    semanticLabel: 'Period',
    segments: const [
      ApplianceSegment(value: 'Week', label: Text('Week')),
      ApplianceSegment(value: 'Month', label: Text('Month')),
    ],
    value: 'Week',
    onChanged: (_) {},
    style: style,
  ),
  SizedBox(
    width: 260,
    height: 150,
    child: ApplianceBoard<String>(
      columns: const [
        RawBoardColumn(id: 'todo', label: 'To do', items: ['Write', 'Call']),
      ],
      labelOf: (item) => item,
      onMove: (_) {},
      itemBuilder: (context, item) => Text(item),
      style: style,
    ),
  ),
  AppliancePanel(
    style: style,
    child: ApplianceButton(
      style: style,
      onPressed: () {},
      child: const Text('Pin'),
    ),
  ),
];

void main() {
  for (final MapEntry(key: name, value: shape) in _shapes.entries) {
    testWidgets('the shape $name', (tester) async {
      tester.view
        ..physicalSize = const Size(700, 1300)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ApplianceApp(
          home: Padding(
            padding: const EdgeInsets.all(40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 28,
              children: _parts(
                shape == null
                    ? null
                    : ApplianceStyle(shape: WidgetStatePropertyAll(shape)),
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
