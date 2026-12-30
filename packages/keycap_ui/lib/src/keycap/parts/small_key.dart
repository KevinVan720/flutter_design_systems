/// The small button inside a field, such as one to clear it.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../cap.dart';
import '../theme.dart';

/// A small button with [icon], for the inside of a field.
class KeycapSmallKey extends StatelessWidget {
  /// A button with [icon].
  const KeycapSmallKey({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.side = 32,
    this.width,
    this.toggled,
    this.focusNode,
  });

  /// The icon.
  final Widget icon;

  /// The name for a screen reader.
  final String semanticLabel;

  /// Called when it is pressed; null disables it.
  final VoidCallback? onPressed;

  /// The height.
  final double side;

  /// The width; null uses [side].
  final double? width;

  /// Whether it is switched on; null for a button that isn't switched on and
  /// off.
  final bool? toggled;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    return RawButton(
      onPressed: onPressed,
      focusNode: focusNode,
      semanticLabel: semanticLabel,
      // A button, selected while on, as `IconButton(isSelected:)`.
      semanticSelected: toggled,
      excludeSemantics: true,
      builder: (context, states, _) {
        final face = keycapKeyDecoration(
          theme,
          KeycapKind.alpha,
          states,
          radius: theme.radius(RawCorner.extraSmall),
        );
        return RawTapTargetPadding(
          child: SizedBox(
            height: side,
            width: width ?? side,
            child: AnimatedKeycapCap(
              decoration: face,
              walls: theme.strength == KeycapStrength.full
                  ? KeycapMetrics.walls(side)
                  : keycapWalls(theme, side),
              child: Center(
                child: IconTheme.merge(
                  data: IconThemeData(size: 16, color: face.legend),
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
