// The two shades under a raised part are drawn without a blur, which costs the web's
// engine passes of its own, for every frame.
import 'package:appliance_ui/appliance_ui.dart';
import 'package:appliance_ui/src/appliance/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final colors in [
    ApplianceThemeData.light().colors,
    ApplianceThemeData.dark().colors,
  ]) {
    test(
      'a raised part casts two shades and blurs none, ${colors.brightness.name}',
      () {
        for (final face in [
          ApplianceSurfaceDecoration.key(colors),
          // A shape of its own takes another way to the canvas.
          ApplianceSurfaceDecoration.key(colors)
              .copyWith(shape: const StadiumBorder()),
        ]) {
          final shades = _Shades();
          paintApplianceSurface(
            shades,
            const Rect.fromLTWH(0, 0, 76, 56),
            face,
            colors,
          );
          expect(shades.nets, 2);
          expect(shades.blurred, isEmpty);
        }
      },
    );
  }
}

/// What is blurred on it, and how many soft shades are drawn as nets of points.
class _Shades implements Canvas {
  final List<Paint> blurred = [];
  int nets = 0;

  @override
  dynamic noSuchMethod(Invocation call) {
    for (final paint in call.positionalArguments.whereType<Paint>()) {
      if (paint.maskFilter != null) blurred.add(paint);
    }
    if (call.memberName == #drawVertices) nets++;
    return null;
  }
}
