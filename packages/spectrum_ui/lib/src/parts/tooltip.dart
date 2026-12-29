import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/scale.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'opening.dart';

const AnimationStyle _motion = AnimationStyle(
  duration: Duration(milliseconds: 200),
  reverseDuration: Duration(milliseconds: 200),
  curve: Curves.ease,
  reverseCurve: FlippedCurve(spectrumEaseIn),
);

/// A word or two about a control, black, while a pointer rests on it or the
/// keyboard's focus is on it. A finger sees it on a long press.
///
/// ```dart
/// SpectrumTooltip(
///   message: 'Change the words',
///   child: SpectrumActionButton.icon(
///     onPressed: edit,
///     icon: const SpectrumIcon(SpectrumIcons.edit),
///     semanticLabel: 'Edit',
///   ),
/// )
/// ```
///
/// {@category Overlays}
class SpectrumTooltip extends StatelessWidget {
  /// Tells [message] about [child].
  const SpectrumTooltip({
    super.key,
    this.message,
    this.richMessage,
    this.placement = SpectrumPlacement.top,
    this.wait = const Duration(milliseconds: 1500),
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
  final SpectrumPlacement placement;

  /// How long a pointer has to rest on the control.
  final Duration wait;

  /// Its look over [SpectrumThemeData.tooltipStyle]: the box, the words, the
  /// corner and the padding.
  final SpectrumStyle? style;

  /// The control.
  final Widget child;

  @override
  Widget build(BuildContext context) => RawTooltipSemantics(
    child: RawTooltipPlacement(
      placement: RawPopoverPlacement(
        side: spectrumSideOf(placement),
        align: RawPopoverAlign.center,
        gap: 4,
        margin: 12,
        matchAnchorWidth: false,
        maxWidth: 170,
        preferredExtent: 48,
      ),
      builder: (context, position) => RawTooltip(
        semanticsTooltip: message,
        hoverDelay: wait,
        positionDelegate: position,
        // Heard with the control.
        tooltipBuilder: (context, animation) => ExcludeSemantics(
          excluding: message != null,
          child: Builder(builder: (context) => _build(context, animation)),
        ),
        animationStyle: _motion,
        child: RawTooltipFocusTrigger(child: child),
      ),
    ),
  );

  Widget _build(BuildContext context, Animation<double> animation) {
    final part = SpectrumPart(
      context,
      [style, SpectrumTheme.of(context).tooltipStyle],
      const {},
      size: SpectrumSize.s,
    );
    final c = part.colors;
    final fill = part.look.backgroundColor ?? c.body;
    final at = RawTooltipPlacement.sideOf(context) ?? spectrumSideOf(placement);
    final ltr = part.direction == TextDirection.ltr;
    // How far the tip of the arrow stands out of the box.
    final tip = part.px(5);
    final room = part.edge;
    return SpectrumOpening(
      animation: animation,
      from: switch (at) {
        RawPopoverSide.above => const Offset(0, 4),
        RawPopoverSide.below => const Offset(0, -4),
        RawPopoverSide.start => Offset(ltr ? 4 : -4, 0),
        RawPopoverSide.end => Offset(ltr ? -4 : 4, 0),
      },
      child: CustomPaint(
        painter: _Arrow(
          at,
          fill,
          tip: tip,
          leftToRight: ltr,
          room: tip + part.corners.control,
          anchor: RawTooltipPlacement.anchorOf(context),
        ),
        child: Padding(
          padding: switch (at) {
            RawPopoverSide.above => EdgeInsets.only(bottom: tip),
            RawPopoverSide.below => EdgeInsets.only(top: tip),
            RawPopoverSide.start => EdgeInsets.only(
              right: ltr ? tip : 0,
              left: ltr ? 0 : tip,
            ),
            RawPopoverSide.end => EdgeInsets.only(
              left: ltr ? tip : 0,
              right: ltr ? 0 : tip,
            ),
          },
          child: SpectrumSurface(
            face: part.rimmed(
              SpectrumFace(
                fill: fill,
                line: part.look.sideColor,
                radius: part.corners.control,
                corners: part.look.borderRadius?.resolve(part.direction),
              ),
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: part.px(160),
                minHeight: part.heightOf(context),
              ),
              child: Padding(
                padding: part.padding(
                  EdgeInsets.symmetric(
                    horizontal: room,
                    vertical: (part.height - part.line) / 2,
                  ),
                ),
                child: DefaultTextStyle(
                  style: part.text(part.words, part.ink(c.gray[25])),
                  child: richMessage ?? Text(message!),
                ),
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
      ..add(StringProperty('message', message, defaultValue: null))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

// The small triangle that points at the control, with a rounded tip.
class _Arrow extends CustomPainter {
  const _Arrow(
    this.side,
    this.color, {
    required this.tip,
    required this.leftToRight,
    required this.room,
    required this.anchor,
  }) : super(repaint: anchor);

  final RawPopoverSide side;
  final Color color;
  final double tip;
  final bool leftToRight;

  // The least from a corner of the box to the arrow's middle.
  final double room;

  // The control's middle: off the box's own where the screen's edge moved it.
  final ValueListenable<Offset?>? anchor;

  double _along(double? at, double length) => at == null || length < 2 * room
      ? length / 2
      : at.clamp(room, length - room);

  @override
  void paint(Canvas canvas, Size size) {
    final x = _along(anchor?.value?.dx, size.width);
    final y = _along(anchor?.value?.dy, size.height);
    final path = Path()
      ..moveTo(-5, 0)
      ..lineTo(-0.707, 4.293)
      ..cubicTo(-0.317, 4.683, 0.317, 4.683, 0.707, 4.293)
      ..lineTo(5, 0)
      ..close();
    final atEnd = switch (side) {
      RawPopoverSide.start => leftToRight,
      RawPopoverSide.end => !leftToRight,
      _ => false,
    };
    final (place, turn) = switch (side) {
      RawPopoverSide.above => (Offset(x, size.height - tip), 0.0),
      RawPopoverSide.below => (Offset(x, tip), math.pi),
      _ =>
        atEnd
            ? (Offset(size.width - tip, y), -math.pi / 2)
            : (Offset(tip, y), math.pi / 2),
    };
    canvas
      ..save()
      ..translate(place.dx, place.dy)
      ..rotate(turn)
      ..scale(tip / 5)
      ..drawPath(path, Paint()..color = color)
      ..restore();
  }

  @override
  bool shouldRepaint(_Arrow old) =>
      old.side != side ||
      old.color != color ||
      old.tip != tip ||
      old.leftToRight != leftToRight ||
      old.room != room ||
      old.anchor != anchor;
}
