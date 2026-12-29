// A scale's fullMaxRadius is the most a round end reaches: in the floating key,
// round by itself, and in every control a style gives the full step. A lamp, a
// radio button, a track and a person's picture stay as they are.
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_ui.dart';
import 'package:ui_core/ui_core.dart'
    show RawCorner, RawCornerScale, RawCorners, RawShapeScheme, RawWorkState;
import 'package:ui_core_test/round_ends.dart';

import 'support/plain_page.dart';

const _full = StudioStyle(
  corners: WidgetStatePropertyAll(RawCorners.all(RawCorner.full)),
);

void _tap() {}

/// Studio with every corner square but the full step's, and square lamps: a
/// round one is round by nature.
StudioThemeData _theme(double? most) => StudioThemeData.light().copyWith(
  lamp: StudioLampForm.square,
  shapeScheme: RawShapeScheme(
    corners: RawCornerScale(
      extraSmall: 0,
      small: 0,
      medium: 0,
      large: 0,
      extraLarge: 0,
      fullMaxRadius: most,
    ),
  ),
);

Widget _app(StudioThemeData theme, Widget home) =>
    StudioApp(key: UniqueKey(), theme: theme, home: plainPage(home));

void main() {
  testRoundEnds(
    app: (most, home) => _app(_theme(most), home),
    ends: {
      'a floating key': () => const StudioFloatingKey(
        icon: Icon(LucideIcons.mic),
        tooltip: 'Record',
        onPressed: _tap,
      ),
      'a floating key with a label': () => const StudioFloatingKey.extended(
        icon: Icon(LucideIcons.mic),
        label: Text('Record'),
        onPressed: _tap,
      ),
      'a button with full corners': () =>
          const StudioButton(Text('Save'), style: _full, onPressed: _tap),
      'an icon button with full corners': () => const StudioIconButton(
        icon: Icon(LucideIcons.chevronLeft),
        tooltip: 'Back',
        style: _full,
        onPressed: _tap,
      ),
      'a chip with full corners': () => StudioChip(
        label: const Text('Interviews'),
        style: _full,
        onSelected: (_) {},
      ),
      'a tag with full corners': () =>
          const StudioTag(Text('Draft'), style: _full),
      'a segmented button with full corners': () => StudioSegmentedButton<int>(
        segments: const [
          StudioSegment(value: 0, label: Text('Day')),
          StudioSegment(value: 1, label: Text('Week')),
        ],
        value: 0,
        style: _full,
        onChanged: (_) {},
      ),
      'a search field with full corners': () => StudioSearchField(
        hintText: 'Search',
        style: _full,
        onChanged: (_) {},
      ),
      'a text field with full corners': () =>
          StudioTextField(labelText: 'Title', style: _full, onChanged: (_) {}),
      "a button with the scale's own border": () => Builder(
        builder: (context) => StudioButton(
          const Text('Save'),
          style: StudioStyle(
            shape: WidgetStatePropertyAll(
              StudioTheme.of(context).shapeScheme.corners
                  .border(RawCorner.full),
            ),
          ),
          onPressed: _tap,
        ),
      ),
    },
    always: {
      'a switch': () =>
          StudioSwitch(value: true, semanticLabel: 'Alerts', onChanged: (_) {}),
      'a progress bar': () =>
          const StudioProgressBar(value: .5, semanticLabel: 'Upload'),
      "a person's picture": () => const StudioAvatar(name: 'Ana Ruiz'),
    },
  );

  // What follows a smaller step, or the key it is on.
  final marks = <String, Widget Function()>{
    'a count': () => const StudioBadge(count: 12),
    'a mark of work': () => const StudioWorkMark(state: RawWorkState.done),
    "a mechanical key's dish": () =>
        const StudioButton(Text('Save'), onPressed: _tap),
  };
  for (final MapEntry(key: name, value: make) in marks.entries) {
    testWidgets('$name is square in a square theme', (tester) async {
      await tester.pumpWidget(
        _app(
          _theme(0).copyWith(key: StudioKeyForm.mechanical),
          Center(
            child: RepaintBoundary(key: const ValueKey('part'), child: make()),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final rounded = <String>[];
      expect(
        find.byKey(const ValueKey('part')),
        paints..everything((method, arguments) {
          if (method == #drawRRect) {
            final r = arguments.first as RRect;
            if (r.shortestSide > 7 && r.tlRadiusX > 0) rounded.add('$r');
          }
          return true;
        }),
      );
      expect(rounded, isEmpty);
    });
  }
}
