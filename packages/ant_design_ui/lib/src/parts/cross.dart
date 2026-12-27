import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import 'common.dart';

/// A small grey cross without a ground: it closes a note. Not exported.
class AntCross extends StatelessWidget {
  /// Calls [onPressed].
  const AntCross({
    super.key,
    this.size,
    this.color,
    this.label,
    this.gap = 0,
    required this.onPressed,
  });

  /// How large it is; as the small signs of a control when null.
  final double? size;

  /// Its colour at rest; quiet when null.
  final Color? color;

  /// The room before it, which takes its presses too.
  final double gap;

  /// What a screen reader calls it; the localized "Close" when null.
  final String? label;

  /// Closes the note.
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
