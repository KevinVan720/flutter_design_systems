// A scale's fullMaxRadius is the most a round end reaches: a badge's, a tag's
// points, and every control's a style gives the full step. A person's picture,
// a switch and a radio stay as they are.
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_parts.dart';
import 'package:ui_core_test/round_ends.dart';

const _full = LacquerStyle(
  corners: WidgetStatePropertyAll(RawCorners.all(RawCorner.full)),
);

void _tap() {}

LacquerThemeData _theme(double? most) {
  const own = LacquerThemeData.defaultShapeScheme;
  return LacquerThemeData(
    colors: LacquerColors.light,
    // The line inlaid in a button has a bevel of its own.
    ornament: LacquerOrnament.quiet.copyWith(trim: LacquerTrim.none),
    shapeScheme: own.copyWith(
      corners: own.corners.copyWith(fullMaxRadius: most),
    ),
  );
}

Widget _app(double? most, Widget home) => LacquerApp(
  key: UniqueKey(),
  theme: _theme(most),
  home: Align(alignment: Alignment.topLeft, child: home),
);

void main() {
  testRoundEnds(
    app: _app,
    ends: {
      'a button with full corners': () => const LacquerButton(
        style: _full,
        onPressed: _tap,
        child: Text('Save'),
      ),
      'a primary button with full corners': () => const LacquerButton.primary(
        style: _full,
        onPressed: _tap,
        child: Text('Save'),
      ),
      'a chip with full corners': () => LacquerChip(
        label: const Text('Saved'),
        selected: true,
        style: _full,
        onSelected: (_) {},
      ),
      'a badge': () => const UnconstrainedBox(child: LacquerBadge(count: 128)),
    },
    always: {
      'a switch': () => LacquerSwitch(
        value: true,
        semanticLabel: 'Reminders',
        onChanged: (_) {},
      ),
      "a person's picture": () => const LacquerAvatar(name: 'Ana Ruiz'),
    },
  );

  testWidgets("a tag's points are cut as deep as fullMaxRadius", (
    tester,
  ) async {
    const corner = Offset(1, 1);
    for (final (most, square) in [(null, false), (6.0, false), (0.0, true)]) {
      await tester.pumpWidget(_app(most, const LacquerTag(Text('Draft'))));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(LacquerTag),
          matching: find.byWidgetPredicate(
            (w) => w is CustomPaint && w.painter != null && w.child is Padding,
          ),
        ),
        square
            ? (paints..path(includes: const [corner]))
            : (paints..path(excludes: const [corner])),
        reason: 'fullMaxRadius $most',
      );
    }
  });
}
