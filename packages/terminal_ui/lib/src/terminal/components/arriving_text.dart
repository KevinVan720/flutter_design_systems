import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../cursor.dart';
import '../primitives/control.dart';
import '../primitives/typed.dart';
import '../style.dart';
import '../theme.dart';

/// Text that is still being written: live captions, dictation, a translation
/// while someone speaks. Give it all the text so far, again and again.
/// The cursor
/// types new words cell by cell and waits after the last one. What has
/// arrived never moves; the last word waits until it is whole. Under Reduce
/// Motion new words stand there at once.
///
/// It is set as a [Text] is, one paragraph to each: a long text is a list of
/// them, and only the last one costs anything as it grows. A screen reader
/// reads what has arrived; say once that it began and once that it ended.
///
/// ```dart
/// TermArrivingText('The first train leaves at ', done: false)
/// ```
class TermArrivingText extends StatelessWidget {
  /// [text], all of it so far.
  TermArrivingText(
    String text, {
    super.key,
    required this.done,
    this.isNew = false,
    this.textStyle,
    this.style,
  }) : span = TextSpan(text: text);

  /// [span], all of it so far: words in several styles, links, small widgets
  /// in the line.
  const TermArrivingText.rich(
    this.span, {
    super.key,
    required this.done,
    this.isNew = false,
    this.textStyle,
    this.style,
  });

  /// All the text so far.
  final InlineSpan span;

  /// Whether nothing more will come.
  final bool done;

  /// Whether the words it starts with come in as well: the next paragraph of
  /// a text that is still being written.
  final bool isNew;

  /// The text's own style, over the [DefaultTextStyle].
  final TextStyle? textStyle;

  /// This part's style, over the theme's
  /// [TermComponentThemes.arrivingText].
  ///
  /// Reads only `motion`.
  final TermStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    return RawArrivingText(
      span,
      done: done,
      isNew: isNew,
      style: textStyle,
      motion:
          style?.motion ??
          TermTheme.of(context).components.arrivingText?.motion ??
          termTypingOf(context),
      oneByOne: true,
      painter: _Typing(
        // One cursor in a text of many paragraphs: in the one being written.
        cursor: !done,
        cell: grid.cellWidth,
        color: theme.cursorColor,
        shape: theme.cursor.shape,
        stroke: termStrokeWidth(theme, grid),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<InlineSpan>('span', span))
      ..add(
        DiagnosticsProperty<TextStyle>(
          'textStyle',
          textStyle,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('done', value: done, ifFalse: 'arriving'))
      ..add(FlagProperty('isNew', value: isNew, ifTrue: 'new'))
      ..add(DiagnosticsProperty<TermStyle>('style', style, defaultValue: null));
  }
}

// Words typed cell by cell, the cursor on the next cell.
@immutable
class _Typing extends RawArrivalPainter {
  const _Typing({
    required this.cursor,
    required this.cell,
    required this.color,
    required this.shape,
    required this.stroke,
  });

  final bool cursor;
  final double cell;
  final Color color;
  final TermCursorShape shape;
  final double stroke;

  @override
  void paintArrival(Canvas canvas, RawArrival arrival) {
    final box = arrival.box;
    final ltr = arrival.textDirection == TextDirection.ltr;
    final cells = (box.width / cell).round();
    final written = (arrival.presence * cells).floor() * cell;
    canvas
      ..save()
      ..clipRect(
        ltr
            ? Rect.fromLTWH(box.left, box.top, written, box.height)
            : Rect.fromLTWH(box.right - written, box.top, written, box.height),
      );
    arrival.paint();
    canvas.restore();
    _cursor(canvas, ltr ? box.left + written : box.right - written, box, ltr);
  }

  @override
  void paintEnd(Canvas canvas, Rect after, TextDirection textDirection) =>
      _cursor(canvas, after.left, after, textDirection == TextDirection.ltr);

  void _cursor(Canvas canvas, double x, Rect line, bool ltr) {
    if (!cursor) return;
    termPaintCursorShape(
      canvas,
      Rect.fromLTWH(ltr ? x : x - cell, line.top, cell, line.height),
      shape,
      Paint()..color = color,
      width: stroke,
      rtl: !ltr,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is _Typing &&
      other.cursor == cursor &&
      other.cell == cell &&
      other.color == color &&
      other.shape == shape &&
      other.stroke == stroke;

  @override
  int get hashCode => Object.hash(cursor, cell, color, shape, stroke);
}
