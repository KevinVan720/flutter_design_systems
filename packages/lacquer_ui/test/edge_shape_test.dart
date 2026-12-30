// What is drawn at a part's edge has the part's own corners: the inlaid line, the focus, the place for a card. Also where
// a style gives the part a shape that isn't the look's.
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';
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

List<Widget> _parts(LacquerStyle? style) => [
  LacquerButton(style: style, onPressed: () {}, child: const Text('Save')),
  LacquerTextField(labelText: 'Title', style: style, onChanged: (_) {}),
  LacquerChip(
    label: const Text('Saved'),
    selected: true,
    style: style,
    onSelected: (_) {},
  ),
  SizedBox(
    width: 260,
    height: 170,
    child: LacquerBoard<String>(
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
        ..physicalSize = const Size(700, 1000)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        LacquerApp(
          home: Padding(
            padding: const EdgeInsets.all(40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 28,
              children: _parts(
                shape == null
                    ? null
                    : LacquerStyle(shape: WidgetStatePropertyAll(shape)),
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
