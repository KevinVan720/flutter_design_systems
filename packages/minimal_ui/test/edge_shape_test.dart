// What a control draws at its edge has the control's own corners: the line of the
// keyboard, an error's, the colour under a pointer and under a finger. Also where a
// style gives it another shape.
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';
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

List<Widget> _parts(MinimalStyle? style) => [
  MinimalButton(style: style, onPressed: () {}, child: const Text('Save')),
  MinimalTextField(labelText: 'Title', style: style, onChanged: (_) {}),
  MinimalTextField(
    labelText: 'Date',
    errorText: 'No such day',
    style: style,
    onChanged: (_) {},
  ),
  MinimalSearchField(hintText: 'Find', style: style, onChanged: (_) {}),
  MinimalCheckbox(
    semanticLabel: 'Post',
    value: true,
    style: style,
    onChanged: (_) {},
  ),
  MinimalSwitch(
    label: const Text('Loud'),
    value: true,
    style: style,
    onChanged: (_) {},
  ),
  MinimalSelect<String>(
    labelText: 'Paper',
    value: 'A4',
    options: const [MinimalSelectOption('A4', 'A4')],
    style: style,
    onChanged: (_) {},
  ),
  MinimalChip(
    const Text('Saved'),
    selected: true,
    style: style,
    onPressed: () {},
  ),
  MinimalSplitButton(
    'Send',
    menuLabel: 'Send options',
    actions: [MinimalMenuItem('Later', onPressed: () {})],
    style: style,
    onPressed: () {},
  ),
  MinimalSegmentedButton<String>(
    semanticLabel: 'Period',
    segments: const [
      MinimalButtonSegment('Week', Text('Week')),
      MinimalButtonSegment('Month', Text('Month')),
    ],
    value: 'Week',
    onChanged: (_) {},
    style: style,
  ),
  SizedBox(
    width: 260,
    height: 150,
    child: MinimalBoard<String>(
      columns: const [
        RawBoardColumn(id: 'todo', label: 'To do', items: ['Write', 'Call']),
      ],
      labelOf: (item) => item,
      onMove: (_) {},
      itemBuilder: (context, item) => Text(item),
      style: style,
    ),
  ),
  MinimalCard(onPressed: () {}, style: style, child: const Text('This week')),
];

Future<void> _check(WidgetTester tester, Widget page) async {
  tester.view
    ..physicalSize = const Size(700, 1200)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MinimalApp(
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
                : MinimalStyle(shape: WidgetStatePropertyAll(shape)),
          ),
        ),
      ),
    );
  }
}
