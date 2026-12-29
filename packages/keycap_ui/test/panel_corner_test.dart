// What opens over a page has the corners of the theme's cards: in Keycap's styles and in a theme with corners of its own.
// ignore_for_file: avoid_relative_lib_imports
import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_parts.dart';

import '../example/lib/presets/keycap_presets.dart';

const _button = Text('Open');

final _panels = <String, Widget Function()>{
  'menu': () => KeycapMenu(
    entries: const [
      RawMenuEntry(label: 'Rename'),
      RawMenuEntry(label: 'Move'),
    ],
    builder: (context, anchor) =>
        KeycapButton(onPressed: anchor.toggle, child: _button),
  ),
  'popover': () => KeycapPopover(
    content: (context, close) => const Text('What it says'),
    builder: (context, anchor) =>
        KeycapButton(onPressed: anchor.toggle, child: _button),
  ),
  'select': () => SizedBox(
    width: 240,
    child: KeycapSelect<int>(
      items: const [KeycapSelectItem(value: 0, label: _button)],
      value: 0,
      onChanged: (_) {},
    ),
  ),
  'split button': () => KeycapSplitButton(
    label: _button,
    onPressed: () {},
    menuLabel: 'More',
    actions: [RawSplitAction(label: 'Rename', onPressed: () {})],
  ),
  'day': () => SizedBox(
    width: 240,
    child: KeycapDatePicker(
      value: DateTime(2026, 11, 20),
      firstDate: DateTime(2026),
      lastDate: DateTime(2027),
      onChanged: (_) {},
    ),
  ),
  'sheet in a window': () => Builder(
    builder: (context) => KeycapButton(
      onPressed: () => showKeycapBottomSheet<void>(
        context: context,
        title: const Text('New list'),
        builder: (context) => const Text('Its name'),
      ),
      child: _button,
    ),
  ),
  'dialog': () => const KeycapDialog(title: _button),
  'sheet': () => const KeycapSheet(title: _button, child: Text('Its page')),
};

/// Which points on the diagonal in from the top left [decoration] covers, a
/// quarter of a pixel apart.
List<bool> _corner(Decoration decoration) {
  final path = decoration.getClipPath(
    const Rect.fromLTWH(0, 0, 200, 200),
    TextDirection.ltr,
  );
  return [for (var i = 0; i < 40; i++) path.contains(Offset(i * .25, i * .25))];
}

void main() {
  setUpAll(keycapLoadFonts);

  final themes = {
    for (final preset in keycapPresets)
      preset.id: preset.theme(Brightness.light),
    'own': KeycapThemeData.light().copyWith(
      shapeScheme: const RawShapeScheme(corners: RawCornerScale(medium: 3)),
    ),
  };

  for (final MapEntry(key: name, value: build) in _panels.entries) {
    testWidgets('$name: the corners of the cards', (tester) async {
      tester.view.physicalSize = const Size(900, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      for (final MapEntry(key: id, value: theme) in themes.entries) {
        await tester.pumpWidget(
          KeycapApp(
            key: ValueKey(id),
            theme: theme,
            darkTheme: theme,
            home: KeycapScreen(
              scroll: false,
              body: Align(alignment: Alignment.topCenter, child: build()),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final panel = find.byType(KeycapPanel);
        if (panel.evaluate().isEmpty) {
          final part = switch (name) {
            'split button' => find.bySemanticsLabel('More'),
            _ => find.byType(AnimatedKeycapCap),
          };
          await tester.tap(part.first);
          await tester.pumpAndSettle();
        }
        final drawn = tester.widget<DecoratedBox>(
          find.descendant(of: panel, matching: find.byType(DecoratedBox)).first,
        );
        final shape = theme.shapeOf(RawCorner.medium);
        final card = shape == null
            ? BoxDecoration(
                borderRadius: BorderRadius.circular(
                  theme.radius(RawCorner.medium),
                ),
              )
            : ShapeDecoration(shape: shape);
        expect(_corner(drawn.decoration), _corner(card), reason: id);
      }
    });
  }
}
