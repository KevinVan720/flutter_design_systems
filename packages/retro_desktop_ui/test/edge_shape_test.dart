// What is drawn at a part's edge has the part's own corners: the ring of the focus, the place for a card. Also where a
// style gives the part a shape that isn't the look's.
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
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

List<Widget> _parts(RetroDesktopStyle? style) => [
  RetroDesktopInputGroup(labelText: 'Weight', style: style),
  RetroDesktopCombobox<String>(
    labelText: 'City',
    options: const ['Oslo', 'Lima'],
    style: style,
    onSelected: (_) {},
  ),
  RetroDesktopInputOtp(labelText: 'Code', style: style, onChanged: (_) {}),
  RetroDesktopNumberField(value: 3, style: style, onChanged: (_) {}),
  RetroDesktopTabBar(
    tabs: const [Text('Overview'), Text('Notes')],
    style: style,
    onChanged: (_) {},
  ),
  SizedBox(
    width: 260,
    height: 170,
    child: RetroDesktopBoard<String>(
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
        RetroDesktopApp(
          home: Padding(
            padding: const EdgeInsets.all(40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 28,
              children: _parts(
                shape == null
                    ? null
                    : RetroDesktopStyle(shape: WidgetStatePropertyAll(shape)),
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
