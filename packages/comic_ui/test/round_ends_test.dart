// A scale's fullMaxRadius is the most a round corner reaches: a balloon's, and
// every control's a style gives the full step. A person's picture, a switch and
// a progress bar stay as they are.
import 'package:comic_ui/comic_ui.dart';
import 'package:ui_core_test/round_ends.dart';

const _full = ComicStyle(
  corners: WidgetStatePropertyAll(RawCorners.all(RawCorner.full)),
);

void _tap() {}

Widget _app(double? most, Widget home) => ComicApp(
  key: UniqueKey(),
  theme: ComicThemeData().copyWith(
    shapeScheme: comicShapeScheme.copyWith(
      corners: comicShapeScheme.corners.copyWith(fullMaxRadius: most),
    ),
  ),
  home: Align(alignment: Alignment.topLeft, child: home),
);

void main() {
  testRoundEnds(
    app: _app,
    ends: {
      'a balloon': () =>
          const ComicBalloon(Text('Back in five'), tail: ComicTail.none),
      'a button with full corners': () =>
          const ComicButton(style: _full, onPressed: _tap, child: Text('Save')),
      'an icon button with full corners': () => const ComicIconButton(
        Icon(ComicGlyphs.plus),
        semanticLabel: 'Add',
        style: _full,
        onPressed: _tap,
      ),
      'a chip with full corners': () => ComicChip.filter(
        const Text('Saved'),
        selected: true,
        style: _full,
        onSelected: (_) {},
      ),
      'a tag with full corners': () =>
          const ComicTag(Text('Draft'), style: _full),
      'a text field with full corners': () =>
          const ComicTextField(labelText: 'Title', style: _full),
    },
    always: {
      'a switch': () => ComicSwitch(
        value: true,
        semanticLabel: 'Reminders',
        onChanged: (_) {},
      ),
      'a progress bar': () => const ComicLinearProgressIndicator(
        value: .5,
        semanticLabel: 'Upload',
      ),
      "a person's picture": () => const ComicAvatar('AR', name: 'Ana Ruiz'),
    },
  );
}
