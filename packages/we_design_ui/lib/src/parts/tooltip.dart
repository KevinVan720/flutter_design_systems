import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'opening.dart';

/// The side of a part on which words about it stand: under it, over it, before
/// it or after it in reading order.
///
/// {@category Overlays}
typedef WeSide = RawPopoverSide;

/// Words about [child] on a small dark piece under it: they come after a pointer has
/// rested on it for half a second, on a long press, and while it has keyboard
/// focus.
///
/// A [WeIconButton] says what it does to a screen reader by itself; a
/// tooltip says it to everybody else.
///
/// ```dart
/// WeTooltip(
///   message: 'Start a timer',
///   child: WeIconButton(
///     icon: const WeIcon(WeIcons.timer),
///     semanticLabel: 'Start a timer',
///     onPressed: start,
///   ),
/// )
/// ```
///
/// {@category Overlays}
class WeTooltip extends StatelessWidget {
  /// [child] with [message], or [richMessage].
  const WeTooltip({
    super.key,
    this.message,
    this.richMessage,
    this.side = WeSide.below,
    this.style,
    required this.child,
  }) : assert(
         message != null || richMessage != null,
         'A tooltip needs a message or a richMessage.',
       );

  /// The words; a screen reader reads them too.
  final String? message;

  /// What is shown in place of [message]: words in several styles, a key.
  final Widget? richMessage;

  /// Where it stands: under its [child], or beside it for a button in a bar at
  /// the side, whose next button it would cover. Where there is no room it
  /// stands on the other side.
  final WeSide side;

  /// Its look over [WeThemeData.tooltipStyle]: the ground, the words, the
  /// corner and the padding.
  final WeStyle? style;

  /// What it is about.
  final Widget child;

  @override
  Widget build(BuildContext context) => RawTooltipSemantics(
    child: RawTooltipPlacement(
      placement: RawPopoverPlacement(
        side: side,
        align: RawPopoverAlign.center,
        // Clear of the line of focus round what it is about.
        gap: 8,
        matchAnchorWidth: false,
        maxWidth: 240,
        preferredExtent: side.isVertical ? 48 : 120,
      ),
      builder: (context, position) => RawTooltip(
        semanticsTooltip: message,
        hoverDelay: const Duration(milliseconds: 500),
        positionDelegate: position,
        tooltipBuilder: (context, animation) => ExcludeSemantics(
          excluding: message != null,
          child: WeOverPage(builder: (context) => _build(context, animation)),
        ),
        child: RawTooltipFocusTrigger(child: child),
      ),
    ),
  );

  Widget _build(BuildContext context, Animation<double> animation) {
    final part = WePart(context, [
      style,
      WeTheme.of(context).tooltipStyle,
    ], const {});
    final c = part.colors;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 240),
      child: WeOpening(
        animation: animation,
        face: part.face(
          WeFace(fill: c.toast, radius: part.corners.control, lift: 1),
        ),
        child: Padding(
          padding: part.padding(
            const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          ),
          child: DefaultTextStyle(
            style: part.text(
              part.type.secondary,
              part.ink(const Color(0xE6FFFFFF)),
            ),
            child: richMessage ?? Text(message!),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('message', message, defaultValue: null))
      ..add(EnumProperty('side', side, defaultValue: WeSide.below))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}
