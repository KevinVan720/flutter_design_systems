/// The focus on a field that opens a list.
library;

import 'package:flutter/widgets.dart';

import 'control.dart';
import '../cursor.dart';
import '../theme.dart';

/// Shows the focus on the value of a field.
class TermFieldCursor extends StatelessWidget {
  /// Shows the focus on [child].
  const TermFieldCursor({super.key, required this.focus, required this.child});

  /// How far the focus has arrived, from 0 to 1.
  final double focus;

  /// The value.
  final Widget child;

  /// The colour of a text that is [rest] without the focus.
  static Color textColorOf(BuildContext context, Color rest) {
    final scope = context.dependOnInheritedWidgetOfExactType<_Scope>();
    return termCursorTextColor(TermTheme.of(context), rest, scope?.focus ?? 0);
  }

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    return _Scope(
      focus: focus,
      child: CustomPaint(
        painter: focus <= 0
            ? null
            : _ValueLineCursor(
                amount: focus,
                color: theme.cursorColor,
                reach: grid.cellWidth * 0.5,
                line: grid.lineHeight,
                shape: theme.cursor.shape,
                width: termCursorMarkWidth(theme, grid),
                rtl: Directionality.maybeOf(context) == TextDirection.rtl,
              ),
        child: child,
      ),
    );
  }
}

class _Scope extends InheritedWidget {
  const _Scope({required this.focus, required super.child});

  final double focus;

  @override
  bool updateShouldNotify(_Scope old) => old.focus != focus;
}

// The cursor over a field's value: its lines alone where the input covers
// the frame (three lines or more: the frame's top and bottom lines carry the
// label and the note), else all of it.
class _ValueLineCursor extends CustomPainter {
  const _ValueLineCursor({
    required this.amount,
    required this.color,
    required this.reach,
    required this.line,
    required this.shape,
    required this.width,
    required this.rtl,
  });

  final double amount;
  final Color color;
  final double reach;
  final double line;
  final TermCursorShape shape;
  final double width;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final a = amount.clamp(0.0, 1.0);
    if (a <= 0) return;
    final framed = size.height >= line * 3 - 0.5;
    termPaintCursorShape(
      canvas,
      Rect.fromLTRB(
        -reach,
        framed ? line : 0,
        size.width + reach,
        framed ? size.height - line : size.height,
      ),
      shape,
      Paint()..color = color.withValues(alpha: color.a * a),
      width: width,
      rtl: rtl,
    );
  }

  @override
  bool shouldRepaint(_ValueLineCursor old) =>
      old.amount != amount ||
      old.color != color ||
      old.reach != reach ||
      old.line != line ||
      old.shape != shape ||
      old.width != width ||
      old.rtl != rtl;
}
