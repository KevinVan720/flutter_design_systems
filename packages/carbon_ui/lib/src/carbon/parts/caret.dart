/// The caret of Carbon's popover, tooltip and definition note. Not exported.
library;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawPopoverInfo, RawPopoverSide;

/// [child] in [color] with a 12 by 6 caret on the edge that faces what it is
/// about, over the middle of that wherever [child] stands: a popover makes way
/// for the window's edge, and its caret stays with its key.
class CarbonCaret extends StatelessWidget {
  /// A caret on the top of [child] where it stands [below], else at its foot.
  /// [key] is the middle of what it points at in [child]'s own coordinates;
  /// null, or null in it: the middle of [child].
  const CarbonCaret({
    super.key,
    required this.color,
    required this.below,
    this.at,
    required this.child,
  }) : info = null;

  /// The caret of a popover placed as [info] says.
  CarbonCaret.of(
    RawPopoverInfo this.info, {
    super.key,
    required this.color,
    required this.child,
  }) : below = info.side == RawPopoverSide.below,
       at = null;

  /// [child]'s own fill.
  final Color color;

  /// Whether [child] stands under what it is about.
  final bool below;

  /// Where that is.
  final ValueListenable<Offset?>? at;

  /// Where a popover and its key are.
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
