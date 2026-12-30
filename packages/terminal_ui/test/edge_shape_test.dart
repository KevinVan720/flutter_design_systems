// What a control draws at its edge has the control's own corners: the line of the
// keyboard, an error's, the colour under a pointer and under a finger. Also where a
// style gives it another shape.
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';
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

List<Widget> _parts(TermStyle? style) => [
  TermButton(label: const Text('Save'), style: style, onPressed: () {}),
  TermTextField(labelText: 'Title', style: style, onChanged: (_) {}),
  TermTextField(
    labelText: 'Date',
    errorText: 'No such day',
    style: style,
    onChanged: (_) {},
  ),
  TermCheckbox(
    semanticLabel: 'Post',
    value: true,
    style: style,
    onChanged: (_) {},
  ),
  TermSwitch(
    semanticLabel: 'Loud',
    value: true,
    style: style,
    onChanged: (_) {},
  ),
  TermSelect<String>(
    labelText: 'Paper',
    value: 'A4',
    items: const [TermSelectItem(value: 'A4', label: 'A4')],
    style: style,
    onChanged: (_) {},
  ),
  TermChip(
    label: const Text('Saved'),
    selected: true,
    style: style,
    onSelected: (_) {},
  ),
  TermSplitButton(
    label: const Text('Send'),
    menuLabel: 'Send options',
    actions: [RawSplitAction(label: 'Later', onPressed: () {})],
    style: style,
    onPressed: () {},
  ),
  TermToggleGroup<String>(
    semanticLabel: 'Period',
    options: const ['Week', 'Month'],
    labelOf: (one) => one,
    selected: const {'Week'},
    onSelectionChanged: (_) {},
    style: style,
  ),
  SizedBox(
    width: 260,
    height: 150,
    child: TermBoard<String>(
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
    TermApp(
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
                : TermStyle(shape: WidgetStatePropertyAll(shape)),
          ),
        ),
      ),
    );
  }
}
