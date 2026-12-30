import 'package:flutter/widgets.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../grid/shape.dart';
import '../icons/icons.dart';
import '../theme/colors.dart';
import '../theme/materials.dart';
import '../theme/theme.dart';
import 'common.dart';

/// The mouse cursor for something that can be pressed: a hand, or an arrow when
/// it is disabled.
MouseCursor pixelClickCursor(Set<WidgetState> states) =>
    states.contains(WidgetState.disabled)
    ? SystemMouseCursors.basic
    : SystemMouseCursors.click;

/// The shape of one button in a row of joined ones. It has the steps of
/// [corner] only at the side that is the [left] or the [right] end of the row.
PixelShape pixelSegmentShape(
  int width,
  int height,
  List<int> corner, {
  bool left = true,
  bool right = true,
}) {
  final h = height < 0 ? 0 : height, w = width < 0 ? 0 : width;
  final a = List<int>.filled(h, 0), b = List<int>.filled(h, w);
  final half = (h + 1) ~/ 2;
  for (var i = 0; i < corner.length && i < half; i++) {
    final c = corner[i];
    if (left) a[i] = a[h - 1 - i] = c;
    if (right) b[i] = b[h - 1 - i] = w - c;
  }
  return PixelShape(w, h, a, b);
}

/// Draws buttons with a shape of your own.
extension PixelKit on PixelCanvas {
  /// Draws a raised button as [PixelMaterials.key] does, with [face] as the
  /// shape of its surface.
  ///
  /// Make [face] as high as the canvas without the front of the button.
  void keyShape(
    PixelShape face,
    PixelRamp ramp, {
    required PixelColors colors,
    required PixelRelief effects,
    PixelKeyState state = PixelKeyState.rest,
    Color? edge,
    int? front,
    int x = 0,
    int y = 0,
  }) {
    final band = front ?? effects.band;
    if (state == PixelKeyState.disabled) {
      shape(face, colors.well.face, dx: x, dy: y + band);
      ditherShape(face, colors.background, 6, dx: x, dy: y + band);
      runs(face.outline(), colors.textFaint, dx: x, dy: y + band);
      return;
    }
    final line = edge ?? ramp.edge;
    final sink = switch (state) {
      PixelKeyState.pressed => band,
      PixelKeyState.latched => band ~/ 2,
      _ => 0,
    };
    if (band > 0 && sink < band) {
      shape(face, ramp.band, dx: x, dy: y + band);
      runs(face.outline(), line, dx: x, dy: y + band);
    }
    final fill = switch (state) {
      PixelKeyState.hover => Color.lerp(ramp.face, ramp.light, 0.5)!,
      PixelKeyState.pressed || PixelKeyState.latched => ramp.shade,
      _ => ramp.face,
    };
    shape(face, fill, dx: x, dy: y + sink);
    if (effects.bevels) {
      final (light, shade) = face.erode().bevel(rtl: rtl);
      if (state == PixelKeyState.pressed || state == PixelKeyState.latched) {
        runs(light, ramp.band, dx: x, dy: y + sink);
      } else {
        runs(light, ramp.light, dx: x, dy: y + sink);
        runs(shade, ramp.shade, dx: x, dy: y + sink);
      }
    }
    runs(face.outline(), line, dx: x, dy: y + sink);
  }

  /// Draws a dotted line down from [x], [y], [h] art pixels long. Every
  /// [step]th pixel is filled.
  void dotsDown(int x, int y, int h, Color color, {int step = 2}) {
    for (var i = 0; i < h; i += step) {
      rect(x, y + i, 1, 1, color);
    }
  }
}

/// How far the surface of a button is pressed down in [state], in art pixels.
int pixelSink(PixelKeyState state, int band) => switch (state) {
  PixelKeyState.pressed => band,
  PixelKeyState.latched => band ~/ 2,
  _ => 0,
};

/// The [icon] in [color].
Widget pixelTinted(Widget icon, Color color) => IconTheme.merge(
  data: IconThemeData(color: color),
  child: icon,
);

/// An error under a component: an icon and [message], in the colour of errors.
Widget pixelErrorLine(BuildContext context, String message) {
  final theme = PixelTheme.of(context);
  final c = theme.colors;
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      PixelIcon(PixelIcons.error, color: c.danger.face),
      const PixelGapX(2),
      Expanded(
        child: pixelLabel(
          Text(message),
          style: theme.textTheme.caption,
          color: c.dangerText,
          maxLines: null,
        ),
      ),
    ],
  );
}

/// The width of [text] in [style] on one line, in logical pixels.
double pixelWordsWidth(BuildContext context, String text, TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: Directionality.of(context),
    maxLines: 1,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width;
}

/// A row whose [children] share the width by [flexes], in whole art pixels.
class PixelFlexRow extends StatelessWidget {
  /// A row of [children].
  const PixelFlexRow({
    super.key,
    required this.flexes,
    required this.children,
    this.crossAxisAlignment = CrossAxisAlignment.center,
  }) : assert(flexes.length == children.length);

  /// The share of each child.
  final List<int> flexes;

  /// The widgets in the row.
  final List<Widget> children;

  /// How the children are aligned from top to bottom.
  final CrossAxisAlignment crossAxisAlignment;

  @override
  Widget build(BuildContext context) {
    final grid = PixelGrid.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final room = grid.floor(constraints.maxWidth);
        final shares = flexes.fold<int>(0, (sum, flex) => sum + flex);
        var left = room;
        return Row(
          crossAxisAlignment: crossAxisAlignment,
          children: [
            for (final (i, child) in children.indexed)
              SizedBox(
                width: grid.art(() {
                  final cells = i == children.length - 1
                      ? left
                      : room * flexes[i] ~/ shares;
                  left -= cells;
                  return cells;
                }()),
                child: child,
              ),
          ],
        );
      },
    );
  }
}
