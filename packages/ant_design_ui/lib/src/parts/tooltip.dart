import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/sight.dart';
import '../surface/surface.dart';
import '../theme/palette.dart';
import '../theme/shape.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'opening.dart';

/// A word or two about a control, dark, while a pointer rests on it or the
/// keyboard's focus is on it. A finger sees it on a long press.
///
/// ```dart
/// AntTooltip(
///   message: 'Change the words',
///   child: AntButton.icon(
///     onPressed: edit,
///     icon: const AntIcon(AntIcons.editOutlined),
///     semanticLabel: 'Edit',
///   ),
/// )
/// ```
///
/// {@category Overlays}
class AntTooltip extends StatelessWidget {
  /// Tells [message] about [child].
  const AntTooltip({
    super.key,
    this.message,
    this.richMessage,
    this.placement = AntPlacement.top,
    this.hue,
    this.wait = const Duration(milliseconds: 100),
    this.style,
    required this.child,
  }) : assert(
         message != null || richMessage != null,
         'A tooltip needs a message or a richMessage.',
       );

  /// The words; a screen reader says them too.
  final String? message;

  /// Other content, in place of the words.
  final Widget? richMessage;

  /// Where it stands; across the control where there is no room.
  final AntPlacement placement;

  /// Its colour; nearly black when null.
  final AntHue? hue;

  /// How long a pointer has to rest on the control.
  final Duration wait;

  /// Its look over [AntThemeData.tooltipStyle]: the box, the words, the corner
  /// and the padding.
  final AntStyle? style;

  /// The control.
  final Widget child;

  @override
  Widget build(BuildContext context) => RawTooltipSemantics(
    child: RawTooltipPlacement(
      placement: RawPopoverPlacement(
        side: antSideOf(placement),
        align: antAlignOf(placement),
        gap: 12,
        margin: 8,
        matchAnchorWidth: false,
        maxWidth: 250,
        preferredExtent: 48,
      ),
      builder: (context, position) => RawTooltip(
        semanticsTooltip: message,
        hoverDelay: wait,
        animationStyle: const AnimationStyle(
          duration: antFast,
          reverseDuration: antFast,
          curve: Curves.linear,
          reverseCurve: Curves.linear,
        ),
        positionDelegate: position,
        // The control says the message.
        tooltipBuilder: (context, animation) => ExcludeSemantics(
          excluding: message != null,
          child: _build(context, animation),
        ),
        child: RawTooltipFocusTrigger(child: _GoesUnder(child: child)),
      ),
    ),
  );

  Widget _build(BuildContext context, Animation<double> animation) {
    final part = AntPart(context, [
      style,
      AntTheme.of(context).tooltipStyle,
    ], const {});
    final c = part.colors;
    final own = hue;
    final face = AntFace(
      fill:
          part.look.backgroundColor ??
          (own == null ? c.spotlight : c.hue(own)[6]),
      radius: part.corners.base,
      shadows: AntElevation.floating.shadows(isDark: c.isDark),
    );
    final at = RawTooltipPlacement.sideOf(context) ?? antSideOf(placement);
    return AntGrowing(
      animation: animation,
      side: at,
      child: CustomPaint(
        foregroundPainter: AntArrow(
          side: at,
          color: face.fill,
          leftToRight: part.direction == TextDirection.ltr,
        ),
        child: part.surface(
          face,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 250,
              minWidth: 28,
              minHeight: part.metrics.controlHeight,
            ),
            child: Padding(
              padding: part.padding(
                EdgeInsets.symmetric(
                  horizontal: part.metrics.xs,
                  vertical: part.metrics.sm / 2,
                ),
              ),
              child: DefaultTextStyle(
                style: part.text(
                  part.type.base,
                  part.ink(own == null ? const Color(0xFFFFFFFF) : c.onSolid),
                ),
                child: richMessage ?? Text(message!),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('message', message))
      ..add(EnumProperty<AntPlacement>('placement', placement))
      ..add(EnumProperty<AntHue>('hue', hue, defaultValue: null))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

// The tip goes as a menu or a dialog opens over its page. ui_core takes it down
// for a list that its own popover opens; pressed by a screen reader, the control
// has no pointer come down that would do it for the others.
class _GoesUnder extends StatefulWidget {
  const _GoesUnder({required this.child});

  final Widget child;

  @override
  State<_GoesUnder> createState() => _GoesUnderState();
}

class _GoesUnderState extends State<_GoesUnder> {
  bool _inUse = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final inUse = AntSight.of(context);
    if (inUse == _inUse) return;
    _inUse = inUse;
    if (inUse) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_inUse) RawTooltip.dismissAllToolTips();
    }, debugLabel: 'AntTooltip.under');
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// The tooltip's dark box round [child], always there: over a slider's handle.
/// Not exported.
Widget antBubble(BuildContext context, Widget child) {
  final part = AntPart(context, [AntTheme.of(context).tooltipStyle], const {});
  final c = part.colors;
  final face = AntFace(
    fill: part.look.backgroundColor ?? c.spotlight,
    radius: part.corners.base,
    shadows: AntElevation.floating.shadows(isDark: c.isDark),
  );
  return CustomPaint(
    foregroundPainter: AntArrow(
      side: RawPopoverSide.above,
      color: face.fill,
      leftToRight: true,
    ),
    child: part.surface(
      face,
      child: Container(
        constraints: BoxConstraints(
          minWidth: 28,
          minHeight: part.metrics.controlHeight,
        ),
        padding: EdgeInsets.symmetric(
          horizontal: part.metrics.xs,
          vertical: part.metrics.sm / 2,
        ),
        child: DefaultTextStyle(
          style: part.text(part.type.base, part.ink(const Color(0xFFFFFFFF))),
          textAlign: TextAlign.center,
          child: child,
        ),
      ),
    ),
  );
}
