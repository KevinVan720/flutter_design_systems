/// The mark of a floating list's keyboard row.
library;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';

/// Marks the keyboard's row of a floating list (a menu's, a select's, a
/// combobox's) with a rule round it, inside its edges, in [color]. A cell
/// between shared rules takes a bar along its foot; a list's rows share no
/// rules, and that bar on its last row reads as the panel's own rule doubled.
class BrutalKeyedRowPainter extends CustomPainter {
  /// A rule round the row in [color].
  BrutalKeyedRowPainter(this.color) : _row = null;

  /// A rule in [color] round the row whose context is given, with the corners
  /// of the [BrutalRowsIn] it stands in.
  BrutalKeyedRowPainter.within(BuildContext this._row, this.color);

  /// The colour of the rule.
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

/// A floating list's row with a rule in [color] round it while the keyboard is
/// on it ([BrutalKeyedRowPainter]). In a [BrutalRowsIn] the first and the last
/// row take the list's corners.
class BrutalKeyedRow extends StatelessWidget {
  /// [child] with a rule round it in [color], none where that is null.
  const BrutalKeyedRow({super.key, required this.color, required this.child});

  /// The colour of the rule; null while the keyboard is elsewhere.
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

/// The rows of a floating list, or the cells of a group, whose rule, [rule]
/// wide, has the outline [shape].
class BrutalRowsIn extends SingleChildRenderObjectWidget {
  /// [child], the list's rows. With [within] its box lies inside the rule, else
  /// the rule is drawn over it.
  const BrutalRowsIn({
    super.key,
    required this.shape,
    required this.rule,
    this.within = false,
    super.child,
  });

  /// The outline of the list; null in one that is square.
  final OutlinedBorder? shape;

  /// How wide the list's rule is.
  final double rule;

  /// Whether the child's box lies inside the rule.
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
