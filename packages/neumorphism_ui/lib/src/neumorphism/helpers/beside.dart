// A row's words and its figure, side by side or the figure under the words: shared by the list rows and the toast.
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// A text with a value beside it or, if there is too little space, below it. The value is never broken into lines, and
/// takes at most [share] of the width.
class NeumorphicBesideOrUnder extends MultiChildRenderObjectWidget {
  /// The first of the [children] is the text, and the second one the value.
  const NeumorphicBesideOrUnder({
    super.key,
    required this.need,
    required this.centre,
    this.mark = 48,
    this.topFrom = double.infinity,
    this.firstLine = 0,
    this.minTextWidth,
    this.reach = 0,
    required super.children,
  });

  /// The width that the text needs beside the value, such as that of its longest word.
  final double need;

  /// Whether the value is in the middle of the text's height, and not at its top.
  final bool centre;

  /// The width up to which the value is only a mark, such as a chevron, which always stays beside the text; 0 for none.
  final double mark;

  /// The height of the text from which the value is in the middle of the first line, with [centre].
  final double topFrom;

  /// The height of the first line of text.
  final double firstLine;

  /// The width that the text keeps beside the value in every row of a list, so that the values of all rows have the
  /// same place. Null decides each row by [need].
  final double? minTextWidth;

  /// How far a value on the first line can reach above the text, into the padding of the row.
  final double reach;

  /// The largest share of the width for a value beside the text.
  static const share = .4;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderBesideOrUnder(
    need,
    centre,
    Directionality.of(context),
    mark,
    topFrom,
    firstLine,
    minTextWidth,
    reach,
  );

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderBesideOrUnder)
        ..need = need
        ..centre = centre
        ..direction = Directionality.of(context)
        ..mark = mark
        ..topFrom = topFrom
        ..firstLine = firstLine
        ..leastWords = minTextWidth
        ..reach = reach;
}

class _BesideData extends ContainerBoxParentData<RenderBox> {}

typedef _Plan = ({bool beside, Size words, Size side});

/// The render object of a [NeumorphicBesideOrUnder].
class _RenderBesideOrUnder extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _BesideData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _BesideData> {
  /// Lays out the text and the value.
  _RenderBesideOrUnder(
    this._need,
    this._centre,
    this._direction,
    this._mark, [
    this._topFrom = double.infinity,
    this._firstLine = 0,
    this._leastWords,
    this._reach = 0,
  ]);

  static const _gap = 12.0, _under = 6.0;

  double _need;
  set need(double value) {
    if (value == _need) return;
    _need = value;
    markNeedsLayout();
  }

  bool _centre;
  set centre(bool value) {
    if (value == _centre) return;
    _centre = value;
    markNeedsLayout();
  }

  TextDirection _direction;
  set direction(TextDirection value) {
    if (value == _direction) return;
    _direction = value;
    markNeedsLayout();
  }

  double _topFrom;
  set topFrom(double value) {
    if (value == _topFrom) return;
    _topFrom = value;
    markNeedsLayout();
  }

  double _firstLine;
  set firstLine(double value) {
    if (value == _firstLine) return;
    _firstLine = value;
    markNeedsLayout();
  }

  double? _leastWords;
  set leastWords(double? value) {
    if (value == _leastWords) return;
    _leastWords = value;
    markNeedsLayout();
  }

  double _reach;
  set reach(double value) {
    if (value == _reach) return;
    _reach = value;
    markNeedsLayout();
  }

  // Beside words this tall, a centred figure stands on their first line, reaching above the box by up to [_reach]; the
  // words stand lower only by what it needs above beyond that.
  bool _atTop(_Plan p) => p.beside && _centre && p.words.height >= _topFrom;
  double _drop(_Plan p) =>
      math.max(0, (p.side.height - _firstLine) / 2 - _reach);

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _BesideData) child.parentData = _BesideData();
  }

  _Plan _plan(
    BoxConstraints c,
    Size Function(RenderBox child, BoxConstraints constraints) measure,
  ) {
    final words = firstChild!, side = childAfter(words)!;
    if (!c.hasBoundedWidth) {
      return (
        beside: true,
        words: measure(words, const BoxConstraints()),
        side: measure(side, const BoxConstraints()),
      );
    }
    // Measured by laying out, not by intrinsics: a figure may hold a LayoutBuilder (a toast's link), which has none.
    // Each child's last measure is the one it keeps. A figure wider than its share stands under the words without
    // being laid out in the share: one that draws from its width (a tag's shape) would flip between two shapes on
    // every layout, and an animated one would never come to rest.
    final w = c.maxWidth, most = w * NeumorphicBesideOrUnder.share;
    final least = _leastWords;
    if (least != null) {
      // A list's row: beside while the words keep their room beside the figure's largest share, at any figure; a
      // compact one (an icon key) beside at every width. The figure is laid out once, at the width it keeps, so one
      // that draws from its width (a tag's shape) settles.
      if (w - most - _gap >= least) {
        final s = measure(side, BoxConstraints(maxWidth: most));
        return (
          beside: true,
          words: measure(
            words,
            BoxConstraints.tightFor(width: w - s.width - _gap),
          ),
          side: s,
        );
      }
      // Narrower: a figure that fits on one line in its share, leaving the words their room, still stands beside, as a
      // mark does. Only one that would leave them less goes under: a live status's LED alone must not send it under
      // while a plain status in the next row stays.
      final alone = measure(side, BoxConstraints(maxWidth: w));
      final fits =
          alone.width <= _mark ||
          (alone.width <= most && w - alone.width - _gap >= least);
      return (
        beside: fits,
        words: measure(
          words,
          BoxConstraints.tightFor(width: fits ? w - alone.width - _gap : w),
        ),
        side: alone,
      );
    }
    final alone = measure(side, BoxConstraints(maxWidth: w));
    if (alone.width > most) {
      return (
        beside: false,
        words: measure(words, BoxConstraints.tightFor(width: w)),
        side: alone,
      );
    }
    final s = measure(side, BoxConstraints(maxWidth: most));
    final room = w - s.width - _gap;
    // On one line in its share, the words keeping [need] beside it.
    var beside =
        alone.width <= most && s.height <= alone.height + .5 && room >= _need;
    if (beside && alone.width > _mark) {
      // A price or a status beside the words must not cost them a line.
      final lines = measure(words, BoxConstraints.tightFor(width: w)).height;
      final next = measure(words, BoxConstraints.tightFor(width: room));
      if (next.height <= lines + .5) {
        return (beside: true, words: next, side: s);
      }
      beside = false;
    }
    if (beside) {
      return (
        beside: true,
        words: measure(words, BoxConstraints.tightFor(width: room)),
        side: s,
      );
    }
    return (
      beside: false,
      words: measure(words, BoxConstraints.tightFor(width: w)),
      side: measure(side, BoxConstraints(maxWidth: w)),
    );
  }

  Size _size(_Plan p, BoxConstraints c) => c.constrain(
    Size(
      c.hasBoundedWidth ? c.maxWidth : p.words.width + _gap + p.side.width,
      _atTop(p)
          ? _drop(p) +
                math.max(p.words.height, (_firstLine + p.side.height) / 2)
          : p.beside
          ? math.max(p.words.height, p.side.height)
          : p.words.height + _under + p.side.height,
    ),
  );

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) =>
      _size(_plan(constraints, (b, k) => b.getDryLayout(k)), constraints);

  @override
  void performLayout() {
    final p = _plan(constraints, (b, k) {
      b.layout(k, parentUsesSize: true);
      return b.size;
    });
    size = _size(p, constraints);
    final words = firstChild!, side = childAfter(words)!;
    final rtl = _direction == TextDirection.rtl;
    final wordsAt = words.parentData! as _BesideData;
    final sideAt = side.parentData! as _BesideData;
    double startOf(double width) => rtl ? size.width - width : 0;
    if (_atTop(p)) {
      final drop = _drop(p);
      wordsAt.offset = Offset(startOf(p.words.width), drop);
      sideAt.offset = Offset(
        rtl ? 0 : size.width - p.side.width,
        drop + (_firstLine - p.side.height) / 2,
      );
    } else if (p.beside) {
      double y(double height) => _centre ? (size.height - height) / 2 : 0;
      wordsAt.offset = Offset(startOf(p.words.width), y(p.words.height));
      sideAt.offset = Offset(
        rtl ? 0 : size.width - p.side.width,
        y(p.side.height),
      );
    } else {
      wordsAt.offset = Offset(startOf(p.words.width), 0);
      sideAt.offset = Offset(startOf(p.side.width), p.words.height + _under);
    }
  }

  double _mark;
  set mark(double value) {
    if (value == _mark) return;
    _mark = value;
    markNeedsLayout();
  }

  /// Whether the value fits beside the text in [width]: on one line, and without giving the text more lines. The layout
  /// decides the same by laying out the children.
  bool _beside(double width) {
    final words = firstChild!, side = childAfter(words)!;
    final natural = side.getMaxIntrinsicWidth(double.infinity);
    final least = _leastWords;
    if (least != null) {
      final most = width * NeumorphicBesideOrUnder.share;
      return width - most - _gap >= least ||
          natural <= _mark ||
          (natural <= most && width - natural - _gap >= least);
    }
    if (natural > width * NeumorphicBesideOrUnder.share) return false;
    final room = width - natural - _gap;
    if (room < _need) return false;
    if (natural <= _mark) return true;
    return words.getMinIntrinsicHeight(room) <=
        words.getMinIntrinsicHeight(width) + .5;
  }

  double _heightAt(double width) {
    final words = firstChild!, side = childAfter(words)!;
    final sideWidth = math.min(
      side.getMaxIntrinsicWidth(double.infinity),
      width * NeumorphicBesideOrUnder.share,
    );
    final room = width - sideWidth - _gap;
    if (_beside(width)) {
      final w = words.getMinIntrinsicHeight(room);
      final s = side.getMinIntrinsicHeight(sideWidth);
      if (_centre && w >= _topFrom) {
        return math.max(0, (s - _firstLine) / 2 - _reach) +
            math.max(w, (_firstLine + s) / 2);
      }
      return math.max(w, s);
    }
    return words.getMinIntrinsicHeight(width) +
        _under +
        side.getMinIntrinsicHeight(width);
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      firstChild!.getMinIntrinsicWidth(height);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      firstChild!.getMaxIntrinsicWidth(height) +
      _gap +
      childAfter(firstChild!)!.getMaxIntrinsicWidth(height);

  @override
  double computeMinIntrinsicHeight(double width) => _heightAt(width);

  @override
  double computeMaxIntrinsicHeight(double width) => _heightAt(width);

  // A figure on the first line may stand above this box, in the row's padding; it takes its taps there too.
  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (hitTestChildren(result, position: position)) {
      result.add(BoxHitTestEntry(this, position));
      return true;
    }
    return false;
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}
