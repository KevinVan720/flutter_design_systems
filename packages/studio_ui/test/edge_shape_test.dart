// What is drawn at a part's edge has the part's own corners: the light of the
// focus, the shade under it, what a mouse or a finger brings. Also where a style
// gives it a shape that isn't Studio's.
import 'package:flutter/material.dart' show Icons;
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

const _shapes = <String, OutlinedBorder>{
  'square': RoundedRectangleBorder(),
  'full': StadiumBorder(),
  'round, 20': RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(20)),
  ),
  'cut, 10': BeveledRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(10)),
  ),
};

List<Widget> _parts(StudioStyle? style) => [
  StudioButton(const Text('Save'), style: style, onPressed: () {}),
  StudioButton.lit(const Text('Send'), style: style, onPressed: () {}),
  StudioIconButton(
    icon: const Icon(Icons.chevron_left),
    tooltip: 'Back',
    style: style,
    onPressed: () {},
  ),
  StudioFloatingKey(
    icon: const Icon(Icons.mic),
    tooltip: 'Record',
    style: style,
    onPressed: () {},
  ),
  StudioTextField(labelText: 'Title', style: style, onChanged: (_) {}),
  StudioSearchField(hintText: 'Find', style: style, onChanged: (_) {}),
  StudioCheckbox(
    value: true,
    semanticLabel: 'Loud',
    style: style,
    onChanged: (_) {},
  ),
  StudioSelect<String>(
    labelText: 'Quality',
    value: 'high',
    items: const [StudioSelectItem(value: 'high', label: 'High')],
    style: style,
    onChanged: (_) {},
  ),
  StudioChip(
    label: const Text('Talks'),
    selected: true,
    style: style,
    onSelected: (_) {},
  ),
];

void main() {
  for (final MapEntry(key: name, value: shape) in {
    'its own': null,
    ..._shapes,
  }.entries) {
    testWidgets('the shape $name', (tester) async {
      tester.view
        ..physicalSize = const Size(700, 1000)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        StudioApp(
          home: Padding(
            padding: const EdgeInsets.all(40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 28,
              children: _parts(
                shape == null
                    ? null
                    : StudioStyle(shape: WidgetStatePropertyAll(shape)),
              ),
            ),
          ),
        ),
      );
      expect(
        await tester.runDesignCheck(const DesignEdgeShapeCheck()),
        hasNoDesignProblems,
      );
    });
  }
}
