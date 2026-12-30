import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import 'common.dart';

/// A small button that closes something, such as an alert.
class AntCross extends StatelessWidget {
  /// A button that calls [onPressed].
  const AntCross({
    super.key,
    this.size,
    this.color,
    this.label,
    this.gap = 0,
    required this.onPressed,
  });

  /// The size of the icon; that of small text when null.
  final double? size;

  /// The colour; grey when null.
  final Color? color;

  /// The space before it, which can be pressed too.
  final double gap;

  /// The name for a screen reader; "Close" in the app's language when null.
  final String? label;

  /// Called when pressed.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => AntReach(
    child: RawButton(
      onPressed: onPressed,
      semanticLabel:
          label ?? RawWidgetsLocalizations.of(context).closeButtonLabel,
      mouseCursor: SystemMouseCursors.click,
      builder: (context, states, _) {
        final part = AntPart(context, const [], states);
        final c = part.colors;
        return AntPressable(
          minSize: Size.zero,
          child: Padding(
            padding: EdgeInsetsDirectional.only(start: gap),
            child: part.surface(
              AntFace(fill: c.fill.withValues(alpha: 0), radius: 0),
              child: AntWords(
                style: part.type.base.copyWith(
                  color: part.isHovered || part.isPressed
                      ? color ?? c.text
                      : color ?? c.textTertiary,
                ),
                iconSize: size ?? part.type.small.fontSize,
                child: const AntIcon(AntIcons.closeOutlined),
              ),
            ),
          ),
        );
      },
    ),
  );
}
