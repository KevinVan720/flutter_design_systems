// What a field opens under it is as round as the field where that is rounder
// than a control, up to the scale's large step, and never squarer than a
// control.
import 'package:civic_ui/civic_ui.dart';
import 'package:civic_ui/src/civic/parts/corners.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

double _radius(CivicStyle? style, [CivicThemeData? theme]) {
  final shape = civicFieldPanelOutline(
    theme ?? CivicThemeData.light(),
    RawStyleOf([style], const {}),
  ) as RawCornerBorder;
  return shape.borderRadius.resolve(TextDirection.ltr).topLeft.x;
}

void main() {
  test('a panel under a field takes its corner', () {
    expect(_radius(null), 4);
    for (final (step, radius) in [
      (RawCorner.none, 4.0),
      (RawCorner.extraSmall, 4.0),
      (RawCorner.medium, 8.0),
      (RawCorner.large, 12.0),
      (RawCorner.extraLarge, 12.0),
      (RawCorner.full, 12.0),
    ]) {
      expect(
        _radius(CivicStyle.from(corners: RawCorners.all(step))),
        radius,
        reason: '$step',
      );
    }
    expect(
      _radius(
        CivicStyle.from(
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(10)),
          ),
        ),
      ),
      10,
    );
  });

  test('in a square theme it is square', () {
    final own = CivicThemeData.light();
    final square = own.copyWith(
      shapeScheme: own.shapeScheme.copyWith(
        corners: own.shapeScheme.corners.scaled(0),
      ),
    );
    expect(
      _radius(
        CivicStyle.from(corners: const RawCorners.all(RawCorner.medium)),
        square,
      ),
      0,
    );
  });
}
