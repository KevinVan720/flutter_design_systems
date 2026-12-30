/// The arrow of a popover or a tooltip.
library;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawPopoverInfo, RawPopoverSide;

/// [child] with a small arrow that points at what it is about. The arrow stays
/// there when the window's edge pushes [child] aside.
class CarbonCaret extends StatelessWidget {
  /// An arrow above [child] when that is [below] its target, otherwise under
  /// it. [at] is where the target is from [child]; null uses the middle.
  const CarbonCaret({
    super.key,
    required this.color,
    required this.below,
    this.at,
    required this.child,
  }) : info = null;

  /// The arrow of a popover at [info].
  CarbonCaret.of(
    RawPopoverInfo this.info, {
    super.key,
    required this.color,
    required this.child,
  }) : below = info.side == RawPopoverSide.below,
       at = null;

  /// The colour of the arrow, the same as the background of [child].
  final Color color;

  /// Whether [child] is below its target.
  final bool below;

  /// Where the target is.
  final ValueListenable<Offset?>? at;

  /// Where the popover and its button are.
  final RawPopoverInfo? info;

  /// The panel.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    const room = SizedBox(height: _CaretPainter.height);
    // The same panel when it turns to the other side: a field in it keeps its
    // text.
    final panel = Flexible(key: const ValueKey('panel'), child: child);
    return CustomPaint(
      painter: _CaretPainter(color: color, up: below, at: at, info: info),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: below ? [room, panel] : [panel, room],
      ),
    );
  }
}

class _CaretPainter extends CustomPainter {
  _CaretPainter({required this.color, required this.up, this.at, this.info})
    : super(repaint: at ?? info?.surfaceRect);

  static const double height = 6;

  final Color color;
  final bool up;
  final ValueListenable<Offset?>? at;
  final RawPopoverInfo? info;

  double? get _middle {
    if (info case final info?) {
      final panel = info.surfaceRect.value;
      return panel == null ? null : info.anchorRect.center.dx - panel.left;
    }
    return at?.value?.dx;
  }

  @override
  void paint(Canvas canvas, Size size) {
    // Clear of the panel's corners, 2 round.
    const least = 8.0;
    final x = size.width < 2 * least
        ? size.width / 2
        : (_middle ?? size.width / 2).clamp(least, size.width - least);
    final (foot, tip) = up
        ? (height, 0.0)
        : (size.height - height, size.height);
    canvas.drawPath(
      Path()
        ..moveTo(x - 6, foot)
        ..lineTo(x, tip)
        ..lineTo(x + 6, foot)
        ..close(),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_CaretPainter old) =>
      old.color != color || old.up != up || old.at != at || old.info != info;
}
