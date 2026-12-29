/// The room over and under a button's words that gives way when the button is held
/// lower than it would stand.
library;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Puts [room] over and under [child], a button's words in at most [lines] lines
/// of [line] each.
///
/// In a button that is held lower than it would stand (in a bar, in a box an app
/// gives it) the words come first: the room gives way, and of the lines only
/// those are set that stand there whole, so the last one ends in the words' own
/// ellipsis and is not cut off by the button's edge.
class Fluent2WordsRoom extends SingleChildRenderObjectWidget {
  /// [child] with [room] over and under it, where there is any.
  const Fluent2WordsRoom({
    super.key,
    required this.room,
    required this.line,
    required this.lines,
    required super.child,
  });

  /// What is left free over the words, and under them.
  final double room;

  /// One line's height, at the reader's text size.
  final double line;

  /// The most lines the words may take.
  final int lines;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderWordsRoom(room: room, line: line, lines: lines);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant RenderObject renderObject,
  ) {
    (renderObject as _RenderWordsRoom)
      ..room = room
      ..line = line
      ..lines = lines;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('room', room))
      ..add(DoubleProperty('line', line))
      ..add(IntProperty('lines', lines));
  }
}

class _RenderWordsRoom extends RenderShiftedBox {
  _RenderWordsRoom({
    required this._room,
    required this._line,
    required this._lines,
  }) : super(null);

  double _room;
  set room(double value) {
    if (value == _room) return;
    _room = value;
    markNeedsLayout();
  }

  double _line;
  set line(double value) {
    if (value == _line) return;
    _line = value;
    markNeedsLayout();
  }

  int _lines;
  set lines(int value) {
    if (value == _lines) return;
    _lines = value;
    markNeedsLayout();
  }

  // Whether the words were given fewer lines than they asked for.
  bool _fewer = false;

  // The one run of words in the child, if it is one.
  RenderParagraph? get _words {
    RenderObject? at = child;
    while (at != null && at is! RenderParagraph) {
      RenderObject? only;
      var children = 0;
      at.visitChildren((c) {
        only = c;
        children++;
      });
      at = children == 1 ? only : null;
    }
    return at as RenderParagraph?;
  }

  // Sets the words in as many lines as stand whole in [height].
  void _fitLines(double height) {
    final fit = height.isFinite
        ? ((height + 0.5) / _line).floor().clamp(1, _lines)
        : _lines;
    if (fit == _lines && !_fewer) return;
    final words = _words;
    if (words == null) return;
    final now = words.maxLines;
    if (fit < _lines ? now == null || now > fit : now != _lines) {
      invokeLayoutCallback<BoxConstraints>((_) => words.maxLines = fit);
    }
    _fewer = fit < _lines;
  }

  BoxConstraints _inner(BoxConstraints constraints) =>
      constraints.copyWith(minHeight: 0);

  Size _around(BoxConstraints constraints, Size words) =>
      constraints.constrain(Size(words.width, words.height + 2 * _room));

  @override
  double computeMinIntrinsicHeight(double width) =>
      super.computeMinIntrinsicHeight(width) + 2 * _room;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      super.computeMaxIntrinsicHeight(width) + 2 * _room;

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) => _around(
    constraints,
    child?.getDryLayout(_inner(constraints)) ?? Size.zero,
  );

  @override
  double? computeDryBaseline(
    covariant BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final inner = _inner(constraints);
    final own = child?.getDryBaseline(inner, baseline);
    if (own == null) return null;
    final words = child!.getDryLayout(inner);
    return own + (_around(constraints, words).height - words.height) / 2;
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = _around(constraints, Size.zero);
      return;
    }
    _fitLines(constraints.maxHeight);
    child.layout(_inner(constraints), parentUsesSize: true);
    size = _around(constraints, child.size);
    (child.parentData! as BoxParentData).offset = Offset(
      0,
      (size.height - child.size.height) / 2,
    );
  }
}
