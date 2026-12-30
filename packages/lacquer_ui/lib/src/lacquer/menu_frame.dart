import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'border.dart';
import 'corners.dart';
import 'theme.dart';

/// The panel of a menu, a popover or the command palette.
///
/// [inside] builds the content and gets the padding for it. With [menu] false,
/// it doesn't use the theme's style for menus.
Widget lacquerMenuFrame(
  BuildContext context, {
  required LacquerStyle? style,
  required Widget Function(EdgeInsetsGeometry padding) inside,
  bool menu = true,
}) {
  final theme = LacquerTheme.of(context);
  final c = theme.colors;
  final layered = RawStyleOf([style, if (menu) theme.menuStyle], const {});
  final shape = lacquerShape(
    theme,
    RawCorner.small,
    side: BorderSide(
      color: Color.lerp(c.line, c.metal, 0.45)!,
      width: theme.stroke,
    ),
    styleSide: layered.side,
    corners: layered.corners,
    shape: layered.shape,
    borderRadius: layered.borderRadius,
  );
  return Padding(
    padding: const EdgeInsets.only(bottom: LacquerSpacing.small),
    child: lacquerSized(
      layered,
      DecoratedBox(
        decoration: RawShapeDecoration(
          color: layered.backgroundColor ?? c.raised,
          shape: shape,
          shadows: lacquerShadows(layered, [
            BoxShadow(
              color: const Color(
                0xFF000000,
              ).withValues(alpha: c.brightness == Brightness.dark ? 0.55 : 0.2),
              blurRadius: c.brightness == Brightness.dark ? 18 : 10,
              offset: Offset(0, c.brightness == Brightness.dark ? 8 : 4),
            ),
          ]),
        ),
        child: CustomPaint(
          foregroundPainter: LacquerTrimPainter(
            layered.shape == null ? theme.trim : LacquerTrim.none,
            c.metal,
            outline: shape,
            direction: Directionality.of(context),
            stroke: theme.stroke,
          ),
          child: inside(
            layered.padding(Directionality.of(context)) ??
                const EdgeInsets.all(LacquerSpacing.tight),
          ),
        ),
      ),
    ),
  );
}
