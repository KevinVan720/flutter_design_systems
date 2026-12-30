import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawRadialGradient;

import '../finish.dart';
import '../material.dart';
import '../theme.dart';

/// How bright the light of a control is for [states]: it is on only with the
/// keyboard focus, not under the pointer.
double applianceControlLight(Set<WidgetState> states) {
  if (states.contains(WidgetState.disabled)) return 0;
  return states.contains(WidgetState.focused) ? 0.78 : 0;
}

/// The light below a control whose own light is already [lit], when it has the
/// keyboard focus; transparent otherwise.
Color applianceLitFocus(
  ApplianceColors c,
  Set<WidgetState> states, {
  required bool lit,
}) =>
    lit &&
        states.contains(WidgetState.focused) &&
        !states.contains(WidgetState.disabled)
    ? c.focus
    : c.focus.withValues(alpha: 0);

/// The small light of a control, which gets brighter with the keyboard focus.
class ApplianceControlLamp extends StatelessWidget {
  /// A light for a control in [states].
  const ApplianceControlLamp({
    super.key,
    required this.lit,
    required this.states,
    this.color,
    this.size,
  });

  /// Whether it is on.
  final bool lit;

  /// The states of the control.
  final Set<WidgetState> states;

  /// The colour; null uses the accent colour.
  final Color? color;

  /// The diameter, or the height of a long one; null uses
  /// [ApplianceLampStyle.size] of the theme.
  final double? size;

  @override
  Widget build(BuildContext context) {
    final amount = applianceControlLight(states);
    final theme = ApplianceTheme.of(context);
    final light = color ?? theme.colors.signal;
    final form = theme.lamp.form;
    return Stack(
      children: [
        ApplianceLamp(lit: lit, color: light, size: size),
        if (amount > 0)
          Positioned.fill(
            child: DecoratedBox(
              decoration:
                  form == ApplianceLampForm.dot ||
                      form == ApplianceLampForm.ring
                  ? BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: _brighten(light, amount),
                    )
                  : ShapeDecoration(
                      shape: applianceLampShape(form, size ?? theme.lamp.size),
                      gradient: _brighten(light, amount),
                    ),
            ),
          ),
      ],
    );
  }
}

Gradient _brighten(Color light, double amount) => RawRadialGradient(
  colors: [
    Color.lerp(light, const Color(0xFFFFFFFF), 0.65)!.withValues(alpha: amount),
    light.withValues(alpha: amount * 0.45),
  ],
);
