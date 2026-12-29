import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// A sentence that ends in something to do: "Both are in your timesheet", and
/// "Undo" at the row's end.
///
/// The letters of the [action] end where the row does and stand on the
/// sentence's baseline; what its button has round them hangs outside. Where the
/// two have no room on one line the action goes under the sentence, its letters
/// where the sentence begins.
class EndsInAction extends StatelessWidget {
  /// [child] with [action] at the row's end, after [mark].
  const EndsInAction({
    super.key,
    this.mark,
    this.spacing = 8,
    this.gap,
    this.minHeight = 0,
    this.frame = 0,
    required this.action,
    required this.child,
  });

  /// What stands before the sentence.
  final Widget? mark;

  /// The room between the parts.
  final double spacing;

  /// The least room between the sentence and the letters of the action, where it
  /// isn't [spacing].
  final double? gap;

  /// The least the row takes.
  final double minHeight;

  /// How far what belongs to the word of the action reaches past its letters on
  /// each side, such as the brackets round it.
  final double frame;

  /// A button in words.
  final Widget action;

  /// The sentence.
  final Widget child;

  @override
  Widget build(BuildContext context) => _Row(
    spacing,
    gap ?? spacing,
    minHeight,
    frame,
    mark: mark,
    words: child,
    action: action,
  );
}

enum _Part { mark, words, action }

class _Row extends SlottedMultiChildRenderObjectWidget<_Part, RenderBox> {
  const _Row(
    this.spacing,
    this.gap,
    this.minHeight,
    this.frame, {
    required this.mark,
    required this.words,
    required this.action,
  });

  final double spacing, gap, minHeight, frame;
  final Widget? mark;
  final Widget words, action;

  @override
  Iterable<_Part> get slots => _Part.values;

  @override
  Widget? childForSlot(_Part slot) => switch (slot) {
    _Part.mark => mark,
    _Part.words => words,
    _Part.action => action,
  };

  @override
  _RenderRow createRenderObject(BuildContext context) =>
      _RenderRow(spacing, gap, minHeight, frame, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, _RenderRow renderObject) =>
      renderObject.change(
        spacing,
        gap,
        minHeight,
        frame,
        Directionality.of(context),
      );
}

class _RenderRow extends RenderBox
    with SlottedContainerRenderObjectMixin<_Part, RenderBox> {
  _RenderRow(
    this._spacing,
    this._gap,
    this._minHeight,
    this._frame,
    this._direction,
  );

  double _spacing, _gap, _minHeight, _frame;
  TextDirection _direction;

  void change(
    double spacing,
    double gap,
    double minHeight,
    double frame,
    TextDirection direction,
  ) {
    if (spacing == _spacing &&
        gap == _gap &&
        minHeight == _minHeight &&
        frame == _frame &&
        direction == _direction) {
      return;
    }
    _spacing = spacing;
    _gap = gap;
    _minHeight = minHeight;
    _frame = frame;
    _direction = direction;
    markNeedsLayout();
  }

  RenderBox? get _mark => childForSlot(_Part.mark);
  RenderBox get _words => childForSlot(_Part.words)!;
  RenderBox get _action => childForSlot(_Part.action)!;

  @override
  Iterable<RenderBox> get children => [
    for (final part in _Part.values) ?childForSlot(part),
  ];

  /// The letters in [box].
  static RenderParagraph? _lettersOf(RenderObject box) {
    if (box is RenderParagraph) return box;
    RenderParagraph? found;
    box.visitChildren((child) => found ??= _lettersOf(child));
    return found;
  }

  /// How wide the letters in [box] are, or all of it where it has none.
  static double _widthOf(RenderBox box) =>
      (_lettersOf(box) ?? box).getMaxIntrinsicWidth(double.infinity);

  /// How wide the word of the action is, with what belongs to it.
  double get _actionWidth => _widthOf(_action) + 2 * _frame;

  /// Where the letters of the action begin and end in it, once it is laid out.
  (double, double) _reach() {
    final letters = _lettersOf(_action);
    if (letters == null) return (0, _action.size.width);
    var from = 0.0;
    for (RenderObject at = letters; at != _action; at = at.parent!) {
      if (at.parentData case BoxParentData(:final offset)) from += offset.dx;
      from += _shiftOf(at.parent!, at);
    }
    from += _shiftOf(this, _action);
    final boxes = letters.getBoxesForSelection(
      TextSelection(
        baseOffset: 0,
        extentOffset: letters.text.toPlainText().length,
      ),
    );
    if (boxes.isEmpty) return (0, _action.size.width);
    // The room set after each letter is no part of the last.
    final after = letters.text.style?.letterSpacing ?? 0;
    final left = boxes.map((box) => box.left).reduce(math.min);
    final right = boxes.map((box) => box.right).reduce(math.max) - after;
    return (from + left, from + right);
  }

  /// How far [parent] draws [child] from where it stands: a look may set the
  /// words of its button where a line begins.
  static double _shiftOf(RenderObject parent, RenderObject child) {
    if (parent is! RenderTransform ||
        parent.alignment != null ||
        child is! RenderBox) {
      return 0;
    }
    final shift = Matrix4.identity();
    parent.applyPaintTransform(child, shift);
    return shift.getTranslation().x;
  }

  double get _markRoom => switch (_mark) {
    final mark? => mark.getMaxIntrinsicWidth(double.infinity) + _spacing,
    null => 0,
  };

  bool _fits(double width) =>
      _markRoom + _widthOf(_words) + _gap + _actionWidth <= width + .01;

  Size _arrange(
    BoxConstraints constraints,
    ChildLayouter layout,
    ChildBaselineGetter baselineOf, {
    bool places = false,
  }) {
    final loose = BoxConstraints(maxWidth: constraints.maxWidth);
    final mark = _mark, before = _markRoom;
    final width = constraints.maxWidth.isFinite
        ? constraints.maxWidth
        : before + _widthOf(_words) + _gap + _actionWidth;
    final beside = _fits(width);
    final markSize = mark == null ? Size.zero : layout(mark, loose);
    final forWords = BoxConstraints(
      maxWidth: math.max(
        0,
        width - before - (beside ? _gap + _actionWidth : 0),
      ),
    );
    final words = layout(_words, forWords), action = layout(_action, loose);
    const base = TextBaseline.alphabetic;
    final wordsAt = baselineOf(_words, forWords, base) ?? words.height;
    final actionAt = baselineOf(_action, loose, base) ?? action.height;
    final double wordsTop, actionTop;
    if (beside) {
      final baseline = math.max(
        math.max(wordsAt, actionAt),
        (markSize.height - words.height) / 2 + wordsAt,
      );
      wordsTop = baseline - wordsAt;
      actionTop = baseline - actionAt;
    } else {
      wordsTop = math.max(0, (markSize.height - words.height) / 2);
      actionTop = wordsTop + words.height;
    }
    final markTop = wordsTop + (words.height - markSize.height) / 2;
    final height = [
      wordsTop + words.height,
      actionTop + action.height,
      markTop + markSize.height,
    ].reduce(math.max);
    final size = constraints.constrain(
      Size(width, math.max(height, _minHeight)),
    );
    if (places) {
      final down = math.max(0.0, (size.height - height) / 2);
      final isLtr = _direction == TextDirection.ltr;
      void put(RenderBox child, double left, double top) =>
          (child.parentData! as BoxParentData).offset = Offset(
            left,
            down + top,
          );
      if (mark != null) {
        put(mark, isLtr ? 0 : size.width - markSize.width, markTop);
      }
      put(_words, isLtr ? before : size.width - before - words.width, wordsTop);
      final (from, to) = _reach();
      put(
        _action,
        // Its last letter at the row's end, or its first where the words begin.
        beside == isLtr
            ? (beside ? size.width : size.width - before) - to - _frame
            : (beside ? 0 : before) - from + _frame,
        actionTop,
      );
    }
    return size;
  }

  @override
  void performLayout() => size = _arrange(
    constraints,
    ChildLayoutHelper.layoutChild,
    ChildLayoutHelper.getBaseline,
    places: true,
  );

  @override
  Size computeDryLayout(BoxConstraints constraints) => _arrange(
    constraints,
    ChildLayoutHelper.dryLayoutChild,
    ChildLayoutHelper.getDryBaseline,
  );

  @override
  double computeMinIntrinsicWidth(double height) => math.max(
    _markRoom + _words.getMinIntrinsicWidth(double.infinity),
    _markRoom + _actionWidth,
  );

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _markRoom + _widthOf(_words) + _gap + _actionWidth;

  double _heightAt(double width) =>
      getDryLayout(BoxConstraints(maxWidth: width)).height;

  @override
  double computeMinIntrinsicHeight(double width) => _heightAt(width);

  @override
  double computeMaxIntrinsicHeight(double width) => _heightAt(width);

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    final at = _words.getDistanceToActualBaseline(baseline);
    return at == null ? null : at + _offsetOf(_words).dy;
  }

  static Offset _offsetOf(RenderBox child) =>
      (child.parentData! as BoxParentData).offset;

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final child in children) {
      context.paintChild(child, _offsetOf(child) + offset);
    }
  }

  // The part of the button that hangs outside the row gets no press there, so
  // as much of the room on its other side counts as the button.
  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final box = _offsetOf(_action) & _action.size;
    final past = math.max(0.0, box.right - size.width);
    final before = math.max(0.0, -box.left);
    final touch = Rect.fromLTRB(
      box.left - past,
      box.top,
      box.right + before,
      box.bottom,
    );
    if (touch.contains(position)) {
      final inside = Offset(
        position.dx.clamp(box.left, box.right - .01),
        position.dy,
      );
      return result.addWithPaintOffset(
        offset: _offsetOf(_action) + (position - inside),
        position: position,
        hitTest: (result, at) => _action.hitTest(result, position: at),
      );
    }
    for (final child in [_words, ?_mark]) {
      final hit = result.addWithPaintOffset(
        offset: _offsetOf(child),
        position: position,
        hitTest: (result, at) => child.hitTest(result, position: at),
      );
      if (hit) return true;
    }
    return false;
  }
}
