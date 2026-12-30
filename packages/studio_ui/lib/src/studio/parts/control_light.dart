import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawRadialGradient;

import '../surface.dart';
import '../theme.dart';

/// How much of a button's surface is left when it is disabled. Its shadow fades
/// too, so it looks flat.
const double studioUnpowered = 0.4;

/// The colour of the label of a disabled button. In light mode a button with a
/// narrow gap round it ([seated]) has a darker surface and needs a darker
/// label.
Color studioUnpoweredInk(StudioColors c, {bool seated = false}) =>
    seated && c.brightness == Brightness.light ? c.legendMuted : c.disabled;

/// How bright the light of a component is in [states]: brightest with the
/// keyboard focus, less under the pointer.
double studioControlLight(Set<WidgetState> states) {
  if (states.contains(WidgetState.disabled)) return 0;
  if (states.contains(WidgetState.focused)) return 0.72;
  return states.contains(WidgetState.hovered) ? 0.5 : 0;
}

/// The light of the keyboard focus round a component whose own light is already
/// on ([lit]); transparent in all other cases.
Color studioLitFocus(
  StudioColors c,
  Set<WidgetState> states, {
  required bool lit,
}) =>
    lit &&
        states.contains(WidgetState.focused) &&
        !states.contains(WidgetState.disabled)
    ? c.focusRing
    : c.focusRing.withValues(alpha: 0);

/// [face] a little red, for an error.
StudioDecoration studioFaultFace(StudioDecoration face, StudioColors c) =>
    face.copyWith(
      fill: Color.lerp(face.fill, c.danger, 0.2),
      fillLow: Color.lerp(face.fillLow, c.danger, 0.26),
    );

/// The light of a component, which gets brighter with the keyboard focus.
class StudioControlLamp extends StatelessWidget {
  /// A light, which shines when [on].
  const StudioControlLamp({
    super.key,
    required this.on,
    required this.states,
    this.color,
    this.size = StudioMetrics.lampSize,
  });

  /// Whether it is on.
  final bool on;

  /// The states of the component.
  final Set<WidgetState> states;

  /// The colour; null uses the accent colour.
  final Color? color;

  /// The diameter.
  final double size;

  @override
  Widget build(BuildContext context) {
    // The keyboard brightens the lens; a pointer does not: a lamp half lit would read as half on.
    final amount = studioControlLight(
      states.difference(const {WidgetState.hovered}),
    );
    final light = color ?? StudioTheme.of(context).colors.indicator;
    return Stack(
      children: [
        StudioLamp(on: on, color: light, size: size),
        if (amount > 0)
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RawRadialGradient(
                  colors: [
                    Color.lerp(
                      light,
                      const Color(0xFFFFFFFF),
                      0.65,
                    )!.withValues(alpha: amount),
                    light.withValues(alpha: amount * 0.45),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
