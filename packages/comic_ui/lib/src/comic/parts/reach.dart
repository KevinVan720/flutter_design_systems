// A mark drawn inside a row that is itself the target (a check row's box) takes no reach of its own: the row already
// stands at least a target tall and takes the press, so the box's face starts on the row's leading keyline instead of
// half a reach in (keylines: "a checkbox starts 22 px in; the leading keyline is 14 px in").
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Tells [child] that the row around it is pressed, so that it needs no tap
/// area of its own.
class ComicRowMark extends InheritedWidget {
  /// Creates a [ComicRowMark].
  const ComicRowMark({super.key, required super.child});

  /// Whether [context] is inside a [ComicRowMark].
  static bool inRow(BuildContext context) =>
      context.getInheritedWidgetOfExactType<ComicRowMark>() != null;

  @override
  bool updateShouldNotify(ComicRowMark oldWidget) => false;
}

/// Paints [child] up to [margin] beyond its place on each side. It takes no
/// space for that, and a press counts only in its place.
class ComicOutward extends SingleChildRenderObjectWidget {
  /// Creates a [ComicOutward].
  const ComicOutward({
    super.key,
    required this.margin,
    this.inwardWhenHeld = false,
    required super.child,
  });

  /// How far it goes beyond its place on each side.
  final EdgeInsetsGeometry margin;

  /// Whether it stays inside at the sides when its parent sets the width.
  final bool inwardWhenHeld;

  @override
  RenderComicOutward createRenderObject(BuildContext context) =>
      RenderComicOutward(margin.resolve(Directionality.of(context)))
        ..inwardWhenHeld = inwardWhenHeld;

  @override
  void updateRenderObject(
    BuildContext context,
    RenderComicOutward renderObject,
  ) => renderObject
    ..margin = margin.resolve(Directionality.of(context))
    ..inwardWhenHeld = inwardWhenHeld;
}

/// The render object of a [ComicOutward].
class RenderComicOutward extends RenderShiftedBox {
  /// Creates a [RenderComicOutward].
  RenderComicOutward(this._margin) : super(null);

  /// How far it goes beyond its place on each side.
  EdgeInsets get margin => _margin;
  EdgeInsets _margin;
  set margin(EdgeInsets value) {
    if (value == _margin) return;
    _margin = value;
    markNeedsLayout();
  }

  /// Whether it stays inside at the sides when its parent sets the width.
  bool get inwardWhenHeld => _inwardWhenHeld;
  bool _inwardWhenHeld = false;
  set inwardWhenHeld(bool value) {
    if (value == _inwardWhenHeld) return;
    _inwardWhenHeld = value;
    markNeedsLayout();
  }

  // The margins standing out under [c]: the side ones stay inside a set width with [inwardWhenHeld].
  EdgeInsets _out(BoxConstraints c) => _inwardWhenHeld && c.hasTightWidth
      ? EdgeInsets.only(top: _margin.top, bottom: _margin.bottom)
      : _margin;

  BoxConstraints _grown(BoxConstraints c) {
    final m = _out(c);
    return BoxConstraints(
      minWidth: c.minWidth + m.horizontal,
      maxWidth: c.maxWidth + m.horizontal,
      minHeight: c.minHeight + m.vertical,
      maxHeight: c.maxHeight + m.vertical,
    );
  }

  Size _less(Size s, BoxConstraints c) {
    final m = _out(c);
    return Size(
      math.max(0, s.width - m.horizontal),
      math.max(0, s.height - m.vertical),
    );
  }

  @override
  double computeMinIntrinsicWidth(double height) => math.max(
    0,
    (child?.getMinIntrinsicWidth(height + _margin.vertical) ?? 0) -
        _margin.horizontal,
  );

  @override
  double computeMaxIntrinsicWidth(double height) => math.max(
    0,
    (child?.getMaxIntrinsicWidth(height + _margin.vertical) ?? 0) -
        _margin.horizontal,
  );

  @override
  double computeMinIntrinsicHeight(double width) => math.max(
    0,
    (child?.getMinIntrinsicHeight(width + _margin.horizontal) ?? 0) -
        _margin.vertical,
  );

  @override
  double computeMaxIntrinsicHeight(double width) => math.max(
    0,
    (child?.getMaxIntrinsicHeight(width + _margin.horizontal) ?? 0) -
        _margin.vertical,
  );

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.smallest;
    return constraints.constrain(
      _less(child.getDryLayout(_grown(constraints)), constraints),
    );
  }

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final at = child?.getDryBaseline(_grown(constraints), baseline);
    return at == null ? null : at - _out(constraints).top;
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    final m = _out(constraints);
    child.layout(_grown(constraints), parentUsesSize: true);
    size = constraints.constrain(_less(child.size, constraints));
    (child.parentData! as BoxParentData).offset = Offset(-m.left, -m.top);
  }

  // A screen reader outlines the box this takes, as a tap reaches it; the room outside is drawn only.
  @override
  Rect? describeSemanticsClip(RenderObject? child) => Offset.zero & size;
}

/// Marks content that is cut off at the edge of a panel. It has no effect any
/// more.
class ComicRingInClip extends InheritedWidget {
  /// Creates a [ComicRingInClip].
  const ComicRingInClip({super.key, required super.child});

  /// Whether [context] is inside a [ComicRingInClip].
  static bool of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<ComicRingInClip>() != null;

  @override
  bool updateShouldNotify(ComicRingInClip oldWidget) => false;
}
