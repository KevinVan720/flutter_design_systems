/// The keyboard focus of a row in an open list.
library;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';

/// Draws a border inside a row, for the row with the keyboard focus in the list
/// of a menu, a select or a combobox.
class BrutalKeyedRowPainter extends CustomPainter {
  /// A border in this [color].
  BrutalKeyedRowPainter(this.color) : _row = null;

  /// A border in this [color] that follows the corners of the list around the
  /// row ([BrutalRowsIn]).
  BrutalKeyedRowPainter.within(BuildContext this._row, this.color);

  /// The colour of the border.
  final Color color;

  // The row, which knows where it lies in its list.
  final BuildContext? _row;

  @override
  void paint(Canvas canvas, Size size) {
    final box = (Offset.zero & size).deflate(BrutalMetrics.focusGap);
    if (box.isEmpty) return;
    final w = BrutalMetrics.focusWidth.clamp(0.0, box.shortestSide / 2);
    final paint = Paint()..color = color;
    if (_alongList(size, w) case final ring?) {
      canvas.drawPath(ring, paint);
      return;
    }
    canvas
      ..drawRect(
        Rect.fromLTRB(box.left, box.top, box.right, box.top + w),
        paint,
      )
      ..drawRect(
        Rect.fromLTRB(box.left, box.bottom - w, box.right, box.bottom),
        paint,
      )
      ..drawRect(
        Rect.fromLTRB(box.left, box.top + w, box.left + w, box.bottom - w),
        paint,
      )
      ..drawRect(
        Rect.fromLTRB(box.right - w, box.top + w, box.right, box.bottom - w),
        paint,
      );
  }

  // The rule, [w] wide, that keeps as far from the corners of the row's list as
  // from the row's sides; null in no list, or in one without corners.
  Path? _alongList(Size size, double w) {
    final row = _row;
    final list = row?.findAncestorRenderObjectOfType<_RenderRowsIn>();
    final shape = RawCornerBorder.maybeFrom(list?.shape);
    if (row == null || list == null || shape == null) return null;
    final direction = Directionality.of(row);
    final outline = MatrixUtils.inverseTransformRect(
      row.findRenderObject()!.getTransformTo(list),
      Offset.zero & list.size,
    ).inflate(list.within ? list.rule : 0);
    Path inside(double by) => Path.combine(
      PathOperation.intersect,
      Path()..addRect((Offset.zero & size).deflate(by)),
      shape
          .inset(EdgeInsets.all(list.rule + by))
          .getOuterPath(
            outline.deflate(list.rule + by),
            textDirection: direction,
          ),
    );
    // The band between the two outlines, filled by the even-odd rule.
    return Path()
      ..fillType = PathFillType.evenOdd
      ..addPath(inside(BrutalMetrics.focusGap), Offset.zero)
      ..addPath(inside(BrutalMetrics.focusGap + w), Offset.zero);
  }

  @override
  bool shouldRepaint(BrutalKeyedRowPainter old) =>
      old.color != color || old._row != _row;
}

/// A row of an open list with a border while it has the keyboard focus. The
/// first and the last row take the corners of the list ([BrutalRowsIn]).
class BrutalKeyedRow extends StatelessWidget {
  /// [child] with a border in this [color]; null for none.
  const BrutalKeyedRow({super.key, required this.color, required this.child});

  /// The colour of the border; null while the focus is elsewhere.
  final Color? color;

  /// The row.
  final Widget child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: switch (color) {
      final color? => BrutalKeyedRowPainter.within(context, color),
      null => null,
    },
    child: child,
  );
}

/// Tells the rows of a list or a group its [shape] and the width of its border,
/// [rule].
class BrutalRowsIn extends SingleChildRenderObjectWidget {
  /// [child] with the rows. With [within] they are inside the border, else the
  /// border is drawn over them.
  const BrutalRowsIn({
    super.key,
    required this.shape,
    required this.rule,
    this.within = false,
    super.child,
  });

  /// The shape of the list; null when it is square.
  final OutlinedBorder? shape;

  /// The width of the border of the list.
  final double rule;

  /// Whether [child] is inside the border.
  final bool within;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderRowsIn()..take(this);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderRowsIn).take(this);
}

class _RenderRowsIn extends RenderProxyBox {
  OutlinedBorder? shape;
  double rule = 0;
  bool within = false;

  void take(BrutalRowsIn list) {
    if (list.shape == shape && list.rule == rule && list.within == within) {
      return;
    }
    shape = list.shape;
    rule = list.rule;
    within = list.within;
    markNeedsPaint();
  }
}
