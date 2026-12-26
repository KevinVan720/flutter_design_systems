/// Text typed over a place cell by cell: the cursor writes the new cells and
/// the old ones stand until it reaches them.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../cursor.dart';
import '../grid.dart';
import '../theme.dart';
import 'control.dart';

/// The time a change is typed in, whatever its length: a steady hand, none
/// under Reduce Motion.
RawMotion termTypingOf(BuildContext context) => rawReduceMotionOf(context)
    ? RawMotion.none
    : const RawMotion.timed(
        duration: Duration(milliseconds: 180),
        curve: Curves.linear,
      );

/// [child] with the cells written so far, in the order they are read, and the
/// cursor on the next one. Going, the cursor takes them back.
class TermTyped extends StatelessWidget {
  /// [child], written as far as [presence].
  const TermTyped({
    super.key,
    required this.presence,
    this.ahead = true,
    this.covered,
    this.room,
    required this.child,
  });

  /// How much is written.
  final Animation<double> presence;

  /// Whether this is what the cursor writes, else what it writes over.
  final bool ahead;

  /// How much a newer text has written over this one, 0 to 1.
  final ValueGetter<double>? covered;

  /// The cells the cursor runs through; null: the child's own.
  final ValueGetter<Size>? room;

  /// What is written.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final cells = _Cells(
      grid: grid,
      presence: presence,
      ahead: ahead,
      covered: covered,
      room: room,
      rtl: Directionality.of(context) == TextDirection.rtl,
    );
    return CustomPaint(
      foregroundPainter: ahead
          ? _TypingCursor(
              cells,
              color: theme.cursorColor,
              shape: theme.cursor.shape,
              stroke: termStrokeWidth(theme, grid),
            )
          : null,
      child: ClipPath(clipper: _TypedCells(cells), child: child),
    );
  }
}

// Which cells of a text show.
class _Cells {
  const _Cells({
    required this.grid,
    required this.presence,
    required this.ahead,
    required this.covered,
    required this.room,
    required this.rtl,
  });

  final TermGrid grid;
  final Animation<double> presence;
  final bool ahead;
  final ValueGetter<double>? covered;
  final ValueGetter<Size>? room;
  final bool rtl;

  ({int cols, int lines}) countIn(Size size) {
    final area = room?.call() ?? size;
    return (
      cols: math.max(1, (area.width / grid.cellWidth - .01).ceil()),
      lines: math.max(1, (area.height / grid.lineHeight - .01).ceil()),
    );
  }

  double get written => presence.value.clamp(0.0, 1.0);

  // A cell of [size], [index] cells on in the order they are read.
  Rect cellAt(Size size, int index, int cols) {
    final col = index % cols;
    final left = col * grid.cellWidth;
    return Rect.fromLTWH(
      rtl ? size.width - left - grid.cellWidth : left,
      index ~/ cols * grid.lineHeight,
      grid.cellWidth,
      grid.lineHeight,
    );
  }

  // The cells that show, from the first to before the last. The cursor's own
  // cell belongs to neither text.
  ({int from, int to}) shownOf(int count) {
    final over = covered?.call() ?? 0;
    var from = over <= 0 ? 0 : (over * count).floor() + 1;
    if (ahead) return (from: from, to: (written * count).floor());
    if (written < 1) {
      from = math.max(from, ((1 - written) * count).floor() + 1);
    }
    return (from: from, to: count);
  }
}

class _TypedCells extends CustomClipper<Path> {
  _TypedCells(this.cells) : super(reclip: cells.presence);

  final _Cells cells;

  @override
  Path getClip(Size size) {
    final (:cols, :lines) = cells.countIn(size);
    final count = cols * lines;
    final (:from, :to) = cells.shownOf(count);
    final path = Path();
    if (from == 0 && to >= count) return path..addRect(Offset.zero & size);
    for (var line = from ~/ cols; line < lines && line * cols < to; line++) {
      final first = math.max(from, line * cols);
      final last = math.min(to, (line + 1) * cols) - 1;
      if (last < first) continue;
      path.addRect(
        cells
            .cellAt(size, first, cols)
            .expandToInclude(cells.cellAt(size, last, cols)),
      );
    }
    return path;
  }

  @override
  bool shouldReclip(_TypedCells old) => true;
}

class _TypingCursor extends CustomPainter {
  _TypingCursor(
    this.cells, {
    required this.color,
    required this.shape,
    required this.stroke,
  }) : super(repaint: cells.presence);

  final _Cells cells;
  final Color color;
  final TermCursorShape shape;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final written = cells.written;
    if (size.isEmpty || written <= 0 || written >= 1) return;
    final (:cols, :lines) = cells.countIn(size);
    termPaintCursorShape(
      canvas,
      cells.cellAt(size, (written * cols * lines).floor(), cols),
      shape,
      Paint()..color = color,
      width: stroke,
      rtl: cells.rtl,
    );
  }

  @override
  bool shouldRepaint(_TypingCursor old) => true;
}
