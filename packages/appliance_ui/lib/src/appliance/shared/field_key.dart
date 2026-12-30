import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../in_field.dart';
import '../material.dart';
import '../theme.dart';

/// A small button at the end of a text field, such as the one that clears it.
class ApplianceFieldKey extends StatelessWidget {
  /// A button with [icon] that is called [semanticLabel].
  const ApplianceFieldKey({
    super.key,
    this.style,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.latched = false,
  });

  /// Its height and its width.
  static const double side = 28;

  /// The style of the field, for its `tapTargetSize`.
  final ApplianceStyle? style;

  /// The icon.
  final Widget icon;

  /// Its name for a screen reader.
  final String semanticLabel;

  /// Called when pressed; null disables it.
  final VoidCallback? onPressed;

  /// Whether it stays down, as while a password is shown.
  final bool latched;

  /// The space after it at the end of a field [height] high, whose style is
  /// [layered]: the same as above and below it.
  static double endOf(
    BuildContext context,
    double height,
    RawStyleOf layered,
  ) => ApplianceInField.endOf(
    height,
    side,
    target: math.max(
      layered.tapTargetSize?.width ?? 0,
      RawTapTargets.of(context).sizeOn().width,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final c = ApplianceTheme.of(context).colors;
    return RawButton(
      onPressed: onPressed,
      semanticLabel: semanticLabel,
      excludeSemantics: true,
      // A latched key (the eye, revealing) is a button that is selected.
      semanticSelected: latched ? true : null,
      builder: (context, states, _) {
        final down = latched || states.contains(WidgetState.pressed);
        final disabled = states.contains(WidgetState.disabled);
        final face =
            (down
                    ? ApplianceSurfaceDecoration.keyDown(
                        c,
                        radius: ApplianceTheme.of(context).radiusSmallKey,
                      )
                    : ApplianceSurfaceDecoration.key(
                        c,
                        radius: ApplianceTheme.of(context).radiusSmallKey,
                      ))
                .copyWith(
                  lift: disabled ? 0.3 : null,
                  foreground: disabled ? c.textDisabled : c.textMuted,
                  focus: states.contains(WidgetState.focused)
                      ? c.focus
                      : c.focus.withValues(alpha: 0),
                );
        return applianceTapTarget(
          context,
          RawStyleOf([
            style,
            ApplianceTheme.of(context).textFieldStyle,
          ], states),
          child: SizedBox.square(
            dimension: ApplianceInField.heightOf(context, side),
            child: AnimatedApplianceSurface(
              decoration: face,
              child: Center(
                child: IconTheme.merge(
                  data: IconThemeData(size: 16, color: face.foreground),
                  child: icon,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
