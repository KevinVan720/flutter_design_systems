// What a control draws at its edge has the control's own corners: the line of the
// keyboard, an error's, the colour under a pointer and under a finger. Also where a
// style gives it another shape.
import 'package:flutter_test/flutter_test.dart';
import 'package:northern_lights_ui/northern_lights_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/ui_core_test.dart';

import 'every_part.dart';

// The slides of this carousel are cards, whose corners are their own. The one among
// the parts below has plain slides.
const _others = {'carousel'};

const _shapes = <String, OutlinedBorder?>{
  'square': RoundedRectangleBorder(),
  'full': StadiumBorder(),
  'round, 20': RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(20)),
  ),
  'cut, 10': BeveledRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(10)),
  ),
};

List<Widget> _parts(AuroraStyle? style) => [
  AuroraButton(style: style, onPressed: () {}, child: const Text('Save')),
  AuroraTextField(labelText: 'Title', style: style, onChanged: (_) {}),
  AuroraTextField(
    labelText: 'Date',
    errorText: 'No such day',
    style: style,
    onChanged: (_) {},
  ),
  AuroraSearchField(hintText: 'Find', style: style, onChanged: (_) {}),
  AuroraCheckbox(
    semanticLabel: 'Post',
    value: true,
    style: style,
    onChanged: (_) {},
  ),
  AuroraSwitch(
    semanticLabel: 'Loud',
    value: true,
    style: style,
    onChanged: (_) {},
  ),
  AuroraSelect<String>(
    labelText: 'Paper',
    value: 'A4',
    items: const [AuroraSelectItem(value: 'A4', label: 'A4')],
    style: style,
    onChanged: (_) {},
  ),
  AuroraChip(
    label: const Text('Saved'),
    selected: true,
    style: style,
    onSelected: (_) {},
  ),
  AuroraSplitButton(
    label: 'Send',
    menuLabel: 'Send options',
    actions: [RawSplitAction(label: 'Later', onPressed: () {})],
    style: style,
    onPressed: () {},
  ),
  AuroraSegmentedButton<String>(
    semanticLabel: 'Period',
    segments: const [
      AuroraSegment(value: 'Week', label: 'Week'),
      AuroraSegment(value: 'Month', label: 'Month'),
    ],
    value: 'Week',
    onChanged: (_) {},
    style: style,
  ),
  SizedBox(
    width: 260,
    height: 150,
    child: AuroraBoard<String>(
      columns: const [
        RawBoardColumn(id: 'todo', label: 'To do', items: ['Write', 'Call']),
      ],
      labelOf: (item) => item,
      onMove: (_) {},
      itemBuilder: (context, item) => Text(item),
      style: style,
    ),
  ),
  AuroraCarousel(
    itemCount: 3,
    height: 120,
    semanticLabel: 'Rooms',
    style: style,
    itemBuilder: (context, index) => const ColoredBox(color: Color(0xFF336699)),
  ),
];

Future<void> _check(WidgetTester tester, Widget page) async {
  tester.view
    ..physicalSize = const Size(700, 1200)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    AuroraApp(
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
  for (final MapEntry(key: name, value: part) in everyPart.entries.where(
    (part) => !_others.contains(part.key),
  )) {
    testWidgets(name, (tester) => _check(tester, part()));
  }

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
                : AuroraStyle(shape: WidgetStatePropertyAll(shape)),
          ),
        ),
      ),
    );
  }
}
