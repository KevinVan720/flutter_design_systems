// The shade under a raised part is one the renderer has a short way for: one
// of half a pixel costs it passes of its own, for every frame.
import 'package:appliance_ui/appliance_ui.dart';
import 'package:appliance_ui/src/appliance/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final colors in [
    ApplianceThemeData.light().colors,
    ApplianceThemeData.dark().colors,
  ]) {
    test(
      'no shade is as soft as half a pixel alone, ${colors.brightness.name}',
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
          expect(shades.soft, hasLength(2));
          // A blur's figure is its own secret, but it equals its like.
          expect(shades.soft, isNot(contains(_long)));
        }
      },
    );
  }
}

const MaskFilter _long = MaskFilter.blur(BlurStyle.normal, 0.5);

/// How each blurred shape drawn on it is blurred.
class _Shades implements Canvas {
  final List<MaskFilter> soft = [];

  @override
  dynamic noSuchMethod(Invocation call) {
    for (final paint in call.positionalArguments.whereType<Paint>()) {
      if (paint.maskFilter case final blur?) soft.add(blur);
    }
    return null;
  }
}
