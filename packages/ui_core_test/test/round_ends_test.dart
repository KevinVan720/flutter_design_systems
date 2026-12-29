// testRoundEnds on parts drawn with ui_core's own corner scale, in each of the
// ways a part can draw its shape; and that it finds one that ignores the scale.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/round_ends.dart';
import 'package:ui_core_test/src/internal/drawn_corners.dart';

class _Scale extends InheritedWidget {
  const _Scale({required this.corners, required super.child});

  final RawCornerScale corners;

  static RawCornerScale of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Scale>()!.corners;

  @override
  bool updateShouldNotify(_Scale old) => old.corners != corners;
}

Widget _app(double? most, Widget home) => _Scale(
  corners: RawCornerScale(fullMaxRadius: most),
  child: Directionality(textDirection: TextDirection.ltr, child: home),
);

Widget _part(Widget Function(ShapeBorder full, double most) draw) => Builder(
  builder: (context) {
    final scale = _Scale.of(context);
    return draw(
      scale.border(RawCorner.full),
      scale.fullMaxRadius ?? double.infinity,
    );
  },
);

const _size = Size(96, 32), _blue = Color(0xFF0B63D1);

void main() {
  testRoundEnds(
    app: _app,
    ends: {
      'a shape': () => _part(
        (full, _) => Container(
          width: _size.width,
          height: _size.height,
          decoration: ShapeDecoration(shape: full, color: _blue),
        ),
      ),
      'a box with a border': () => _part(
        (_, most) => Container(
          width: _size.width,
          height: _size.height,
          decoration: BoxDecoration(
            border: Border.all(color: _blue),
            borderRadius: BorderRadius.circular(most.clamp(0, 16)),
          ),
        ),
      ),
      'what is cut to a shape': () => _part(
        (full, _) => ClipPath(
          clipper: ShapeBorderClipper(shape: full),
          child: SizedBox.fromSize(
            size: _size,
            child: const ColoredBox(color: _blue),
          ),
        ),
      ),
    },
    always: {
      'a disc': () => Container(
        width: 20,
        height: 20,
        decoration: const BoxDecoration(color: _blue, shape: BoxShape.circle),
      ),
    },
  );

  testWidgets('a corner is read as it is drawn, in every way', (tester) async {
    for (final radius in [0.0, 4.0, 9.0, 16.0]) {
      final round = BorderRadius.circular(radius);
      for (final decoration in <Decoration>[
        BoxDecoration(color: _blue, borderRadius: round),
        BoxDecoration(
          border: Border.all(color: _blue, width: 2),
          borderRadius: round,
        ),
        ShapeDecoration(
          color: _blue,
          shape: RoundedRectangleBorder(borderRadius: round),
        ),
        ShapeDecoration(
          color: _blue,
          shape: RawCornerBorder(borderRadius: round),
        ),
      ]) {
        final key = GlobalKey();
        await tester.pumpWidget(
          Center(
            child: SizedBox.fromSize(
              key: key,
              size: _size,
              child: DecoratedBox(decoration: decoration),
            ),
          ),
        );
        final found = drawnCorners(key.currentContext!.findRenderObject()!);
        expect(found, isNotEmpty);
        for (final corner in found) {
          expect(
            corner.radius,
            moreOrLessEquals(radius, epsilon: .5),
            reason: '$decoration',
          );
        }
      }
    }
  });
}
