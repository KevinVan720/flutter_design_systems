// What fills a small control lies on the control's own outline: the ink of a
// checkbox that is on is the bead's own disc, and a switch's tint and knob run
// inside its track by the same step on every side, whatever the size, the
// shape and the edge an app gives. The ink of a checkbox stood a pixel out
// all round and was no disc; an edge of an app's own was counted twice in a
// switch, and its knob was wider than high.
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_parts.dart';

const _square = RoundedRectangleBorder(
  borderRadius: BorderRadius.all(Radius.circular(6)),
);

FrostedStyle _style({Size? size, OutlinedBorder? shape, double? side}) =>
    FrostedStyle.from(
      fixedSize: size,
      shape: shape,
      side: side == null
          ? null
          : BorderSide(color: const Color(0xFFD0021B), width: side),
    );

Future<void> _show(WidgetTester tester, Brightness brightness, Widget part) =>
    tester
        .pumpWidget(
          FrostedApp(
            debugShowCheckedModeBanner: false,
            brightness: brightness,
            home: Center(child: part),
          ),
        )
        .then((_) => tester.pumpAndSettle());

/// Where each of [finder] stands, with the outline it is cut to there.
List<({Rect box, RRect outline})> _faces(WidgetTester tester, Finder finder) =>
    [
      for (final e in finder.evaluate())
        () {
          final box = tester.getRect(
            find.byElementPredicate((x) => identical(x, e)),
          );
          final (shape, radius) = switch (e.widget) {
            FrostedGlass(:final shape, :final radius) => (shape, radius),
            DecoratedBox(decoration: ShapeDecoration(:final shape)) => (
              shape,
              BorderRadius.zero,
            ),
            _ => (null, BorderRadius.zero),
          };
          final corners = shape is RoundedRectangleBorder
              ? shape.borderRadius.resolve(TextDirection.ltr)
              : radius;
          // As it is painted: no corner is rounder than half its box.
          return (box: box, outline: corners.toRRect(box).scaleRadii());
        }(),
    ];

/// That [inner] runs inside [outer] by [by] on every side and round every
/// corner.
void _runsInside(
  ({Rect box, RRect outline}) inner,
  ({Rect box, RRect outline}) outer,
  double by,
) {
  expect(inner.box, rectMoreOrLessEquals(outer.box.deflate(by)));
  expect(
    inner.outline.tlRadiusX,
    moreOrLessEquals(outer.outline.tlRadiusX - by),
  );
}

void main() {
  final glasses = find.byType(FrostedGlass);

  for (final (name, size, shape) in [
    ('24', null, null),
    ('64', const Size.square(64), null),
    ('24 and square', null, _square),
  ]) {
    for (final side in [null, 1.0, 3.0]) {
      testWidgets(
        'the ink of a checkbox is its bead: $name, side ${side ?? 'none'}',
        (tester) async {
          for (final value in [true, null]) {
            await _show(
              tester,
              Brightness.light,
              FrostedCheckbox(
                value: value,
                tristate: true,
                semanticLabel: 'Orders',
                onChanged: (_) {},
                style: _style(size: size, shape: shape, side: side),
              ),
            );
            final [bead, ink] = _faces(
              tester,
              find.descendant(
                of: find.byType(FrostedCheckbox),
                matching: glasses,
              ),
            );
            _runsInside(ink, bead, 0);
          }
        },
      );
    }
  }

  for (final brightness in Brightness.values) {
    for (final (name, size, shape) in [
      ('44 by 26', null, null),
      ('110 by 64', const Size(110, 64), null),
      ('44 by 26 and square', null, _square),
    ]) {
      for (final side in [null, 1.0, 3.0]) {
        testWidgets('a switch holds its tint and its knob evenly: $name, side '
            '${side ?? 'none'}, ${brightness.name}', (tester) async {
          await _show(
            tester,
            brightness,
            FrostedSwitch(
              value: true,
              semanticLabel: 'Alerts',
              onChanged: (_) {},
              style: _style(size: size, shape: shape, side: side),
            ),
          );
          final own = find.byType(FrostedSwitch);
          final [track, knob] = _faces(
            tester,
            find.descendant(of: own, matching: glasses),
          );
          final tint = _faces(
            tester,
            find.descendant(
              of: own,
              matching: find.byWidgetPredicate(
                (w) => w is DecoratedBox && w.decoration is ShapeDecoration,
              ),
            ),
          ).first;
          final edge = side ?? 0;
          _runsInside(tint, track, edge + 1);
          expect(knob.box.width, moreOrLessEquals(knob.box.height));
          expect(track.box.right - knob.box.right, moreOrLessEquals(edge + 2));
          expect(knob.box.top - track.box.top, moreOrLessEquals(edge + 2));
        });
      }
    }
  }
}
