// The corner scale's fullMaxRadius is the most a round end reaches, in every
// control a style gives the full step. A radio stays round.
import 'package:brutal_ui/brutal_parts.dart';
import 'package:ui_core_test/round_ends.dart';

const _full = BrutalStyle(
  corners: WidgetStatePropertyAll(RawCorners.all(RawCorner.full)),
);

void _tap() {}

Widget _app(double? most, Widget home) => BrutalApp(
  key: UniqueKey(),
  theme: BrutalThemeData(
    colors: const BrutalColors.light(),
    cornerScale: RawCornerScale(fullMaxRadius: most),
  ),
  home: Align(alignment: Alignment.topLeft, child: home),
);

void main() {
  testRoundEnds(
    app: _app,
    ends: {
      'a button with full corners': () => const BrutalButton.filled(
        style: _full,
        onPressed: _tap,
        child: Text('Save'),
      ),
      'a framed button with full corners': () => const BrutalButton(
        style: _full,
        onPressed: _tap,
        child: Text('Save'),
      ),
      'a chip with full corners': () => BrutalChip(
        label: const Text('Saved'),
        selected: true,
        style: _full,
        onSelected: (_) {},
      ),
      'a tag with full corners': () =>
          const BrutalTag(Text('Draft'), style: _full),
    },
  );
}
