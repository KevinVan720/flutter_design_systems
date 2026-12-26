import 'package:flutter/widgets.dart';

import '../light/face.dart';
import '../light/surface.dart';
import 'common.dart';
import 'even_row.dart';

/// The opening that a few panels lie in, side by side. Not exported.
Widget backlitPanelRow(
  BacklitPart part, {
  required List<Widget> children,
  required bool expanded,
  bool off = false,
}) => BacklitSurface(
  isWall: true,
  effects: part.effects,
  face: BacklitFace.opening(
    fill: part.colors.open,
    radius: part.height / 2,
    touch: 0,
    opacity: off ? 0.5 : 1,
  ),
  child: Padding(
    // Over and under a panel the rim is part of it, so that a finger finds
    // it.
    padding: const EdgeInsets.symmetric(horizontal: 4),
    child: BacklitEvenRow(
      equal: true,
      expand: expanded,
      stacks: true,
      gap: 4,
      children: children,
    ),
  ),
);

/// One panel in a [backlitPanelRow]: its words, its icon or both, on [face]. Not
/// exported.
Widget backlitRowPanel(
  BacklitPart part,
  BacklitFace face, {
  required String label,
  required Widget? icon,
  bool iconOnly = false,
  required Color ink,
}) {
  final alone = iconOnly && icon != null;
  final words = Text(label, textAlign: TextAlign.center);
  return BacklitPressable(
    minSize: Size.zero,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: part.surface(
        face,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: part.height - 8,
            minWidth: part.height,
          ),
          child: Padding(
            padding: alone
                ? EdgeInsets.zero
                : part.padding(const EdgeInsets.symmetric(horizontal: 18)),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: BacklitWords(
                style: part.text(part.theme.textTheme.label, ink),
                textAlign: TextAlign.center,
                child: IconTheme.merge(
                  data: IconThemeData(size: part.look.iconSize ?? 17),
                  child: icon == null
                      ? words
                      : alone
                      ? icon
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            icon,
                            const SizedBox(width: 7),
                            Flexible(child: words),
                          ],
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// The face of a choice that lies in an opening: nothing at rest, a panel
/// under a pointer, with a lamp behind it while it is on. Not exported.
BacklitFace backlitToggleFace(
  BacklitPart part, {
  required bool on,
  required double radius,
}) {
  final c = part.colors;
  if (!on) {
    return BacklitFace(
      fill: part.raised,
      radius: radius,
      gap: 5,
      touch: 0.7,
      opacity: part.isOver ? 1 : 0,
    );
  }
  return BacklitFace(
    fill: part.raised,
    radius: radius,
    gap: 6,
    lamp: part.isPlain ? null : const BacklitLamp(power: 0.2, gap: 6),
    edge: part.isPlain ? c.ink : null,
  );
}
