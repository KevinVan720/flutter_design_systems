// What a control draws at its edge has the control's own corners: the line of the
// keyboard, an error's, the colour under a pointer and under a finger. Also where a
// style gives it another shape.
import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/streamline_ui.dart';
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

List<Widget> _parts(StreamlineStyle? style) => [
  StreamlineButton(style: style, onPressed: () {}, child: const Text('Save')),
  StreamlineTextField(label: 'Title', style: style, onChanged: (_) {}),
  StreamlineTextField(
    label: 'Date',
    errorText: 'No such day',
    style: style,
    onChanged: (_) {},
  ),
  StreamlineSearchField(hintText: 'Find', style: style, onChanged: (_) {}),
  StreamlineCheckbox(
    semanticLabel: 'Post',
    value: true,
    style: style,
    onChanged: (_) {},
  ),
  StreamlineSwitch(
    semanticLabel: 'Loud',
    value: true,
    style: style,
    onChanged: (_) {},
  ),
  StreamlineSelect<String>(
    label: 'Paper',
    value: 'A4',
    items: const [StreamlineSelectItem(value: 'A4', label: 'A4')],
    style: style,
    onChanged: (_) {},
  ),
  StreamlineChip(
    label: 'Saved',
    selected: true,
    style: style,
    onSelected: (_) {},
  ),
  StreamlineSplitButton(
    label: 'Send',
    menuLabel: 'Send options',
    actions: [RawSplitAction(label: 'Later', onPressed: () {})],
    style: style,
    onPressed: () {},
  ),
  StreamlineSegmentedButton<String>(
    semanticLabel: 'Period',
    options: const [
      StreamlineToggleOption(value: 'Week', label: 'Week'),
      StreamlineToggleOption(value: 'Month', label: 'Month'),
    ],
    value: 'Week',
    onChanged: (_) {},
    style: style,
  ),
  SizedBox(
    width: 260,
    height: 150,
    child: StreamlineBoard<String>(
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

Future<void> _check(WidgetTester tester, Widget page) async {
  tester.view
    ..physicalSize = const Size(700, 1200)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    StreamlineApp(
      debugShowCheckedModeBanner: false,
      home: SingleChildScrollView(
        padding: const EdgeInsets.all(40),
        child: page,
      ),
    ),
  );
  await tester.pump(const Duration(seconds: 1));
  expect(
    await tester.runDesignCheck(const DesignEdgeShapeCheck()),
    hasNoDesignProblems,
  );
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 6));
}

void main() {
  for (final MapEntry(key: name, value: shape) in _shapes.entries) {
    testWidgets(
      'the shape $name',
      (tester) => _check(
        tester,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 28,
          children: _parts(
            shape == null
                ? null
                : StreamlineStyle(shape: WidgetStatePropertyAll(shape)),
          ),
        ),
      ),
    );
  }
}
