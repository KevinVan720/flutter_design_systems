import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'backdrop_blur.dart';
import 'status_bar.dart' show SheetStatusBarScrollToTop;

/// The inside of a dialog, a sheet or a popover: a [top] (its title), a
/// [child] that scrolls (what it holds) and a [bottom] (its buttons).
///
/// While there is room, [top] and [bottom] stand and [child] scrolls between
/// them, as in a `Column` with a `SingleChildScrollView` in the middle. Where
/// less than [minChildHeight] is left for [child] (a phone on its side with
/// its keyboard up, very large text), all three scroll together, so that a
/// field is never squeezed away between the title and the buttons and every
/// button can be reached.
///
/// It is one tree in both arrangements: a field keeps its focus, its text and
/// its caret as the keyboard comes up, and what was in view stays where it
/// was. As the height shrinks, the field being typed in is brought into view
/// with its label.
///
/// As tall as what it holds, up to the height it is given; [expand] takes all
/// of that height. As wide as it may be (give it a bounded width); with
/// neither [top] nor [bottom], as wide as [child].
///
/// ```dart
/// RawScrollingBody(
///   padding: const EdgeInsets.all(24),
///   // A field with its label, growing with the text.
///   minChildHeight: MediaQuery.textScalerOf(context).scale(20) + 52,
///   top: const Text('Rename the note'),
///   bottom: const Text('Save'),
///   child: const SizedBox(height: 120),
/// )
/// ```
///
/// {@category Overlays & routes}
class RawScrollingBody extends StatefulWidget {
  /// Lays out [top], [child] and [bottom] in one column.
  const RawScrollingBody({
    super.key,
    this.top,
    required this.child,
    this.bottom,
    required this.minChildHeight,
    this.childMayScroll = false,
    this.childRowHeight,
    this.padding = EdgeInsets.zero,
    this.controller,
    this.expand = false,
  }) : assert(minChildHeight >= 0),
       assert(childRowHeight == null || childRowHeight > 0);

  /// What stands over [child], the gap to it included. Null: nothing.
  final Widget? top;

  /// What scrolls. It is laid out as tall as it is, so it holds no list
  /// (`ListView`) of its own along the vertical, unless [childMayScroll].
  final Widget child;

  /// What stands under [child], the gap to it included. Null: nothing.
  final Widget? bottom;

  /// The least height [child] must have to scroll by itself. With less (and
  /// more in [child] than fits), [top] and [bottom] scroll too.
  ///
  /// Pass the height of the tallest thing that must be seen whole: a text
  /// field with its label, at the reader's text size. For a field whose text
  /// line is 24 at the normal size, with 28 of padding and a label of 20,
  /// that is `MediaQuery.textScalerOf(context).scale(24 + 20) + 28`.
  ///
  /// A list to pick from passes one row.
  final double minChildHeight;

  /// Whether [child] may hold a list that scrolls by itself (a `ListView`),
  /// as an app's own content can. [child] is then given the height that is
  /// left, or [minChildHeight] if that is more, and scrolls here only where
  /// it would run off. Defaults to false.
  final bool childMayScroll;

  /// The height of a row of [child], for a design system whose lines all
  /// stand on one grid (a terminal's): where [child] scrolls by itself it
  /// shows whole rows only, and the three stand as much shorter. Null: all
  /// the height there is.
  final double? childRowHeight;

  /// The room round the three. It scrolls with them when they all scroll.
  final EdgeInsetsGeometry padding;

  /// The controller of [child]'s scroll view: a bottom sheet's
  /// (`RawBottomSheetDetails.scrollController`), so that a drag moves the
  /// sheet once the content is at its top. While all three scroll, they
  /// answer a drag as it would, and it stands at 0.
  final ScrollController? controller;

  /// Whether it takes all the height it is given, [child] the most of it.
  /// Defaults to false: as tall as what it holds.
  final bool expand;

  @override
  State<RawScrollingBody> createState() => _RawScrollingBodyState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('minChildHeight', minChildHeight))
      ..add(
        FlagProperty(
          'childMayScroll',
          value: childMayScroll,
          ifTrue: 'child may scroll',
        ),
      )
      ..add(
        DoubleProperty('childRowHeight', childRowHeight, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: EdgeInsets.zero,
        ),
      )
      ..add(
        DiagnosticsProperty<ScrollController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('expand', value: expand, ifTrue: 'expand'));
  }
}

class _RawScrollingBodyState extends State<RawScrollingBody> {
  ScrollController? _like;
  // The three's, and the child's where its own list has the one given.
  var _together = _LikeController(null);
  var _apart = _LikeController(null);
  final GlobalKey _body = GlobalKey();
  final GlobalKey _held = GlobalKey();
  ScrollPosition? _child;
  // In a sheet: ends that a tap on an iPhone's status bar leads it to its top.
  VoidCallback? _unfollow;

  void _match() {
    final like =
        widget.controller ??
        (widget.childMayScroll
            ? PrimaryScrollController.maybeOf(context)
            : null);
    if (like != _like) _renew(like);
    _unfollow?.call();
    _unfollow = SheetStatusBarScrollToTop.follow(context, [_together, _apart]);
  }

  void _renew(ScrollController? like) {
    _like = like;
    final old = [_together, _apart];
    _together = _LikeController(like);
    _apart = _LikeController(like);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final controller in old) {
        controller.dispose();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _match();
  }

  @override
  void didUpdateWidget(RawScrollingBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    _match();
  }

  @override
  void dispose() {
    _unfollow?.call();
    _together.dispose();
    _apart.dispose();
    super.dispose();
  }

  // Less height, or the other arrangement: the field being typed in comes
  // back into view, with its label where both fit. A text field does so by
  // itself only while a keyboard rises, and for its caret alone.
  void _showTyped() {
    final typed = FocusManager.instance.primaryFocus?.context;
    final body = _body.currentContext?.findRenderObject();
    if (!mounted || typed == null || !typed.mounted || body == null) return;
    final editor = typed.findAncestorStateOfType<EditableTextState>();
    if (editor == null) return;
    final line = editor.renderEditable;
    RenderBox? field;
    RenderObject? up = line;
    while (up != null && up != body) {
      if (up is RenderBox && up.size.height <= widget.minChildHeight + 0.5) {
        field = up;
      }
      up = up.parent;
    }
    if (up == null) return;
    if (field != null && body is RenderBox) {
      // A little clear of the edges, where there is room for that.
      final clear = (body.size.height - field.size.height) / 2;
      field.showOnScreen(
        rect: (Offset.zero & field.size).inflate(clear.clamp(0, 8)),
      );
    }
    // The line the caret is in, whole.
    final selection = editor.textEditingValue.selection;
    if (!selection.isValid) return line.showOnScreen();
    final caret = line.getLocalRectForCaret(selection.extent);
    final short = math.max(0.0, line.preferredLineHeight - caret.height) / 2;
    line.showOnScreen(
      rect: Rect.fromLTRB(
        caret.left,
        math.max(0, caret.top - short),
        caret.right,
        math.min(line.size.height, caret.bottom + short),
      ),
    );
  }

  // A list of the child's own keeps a finger's drag to itself. Partly out of
  // sight, it comes whole into view, so that its last row can be reached.
  bool _showDragged(ScrollStartNotification start) {
    if (start.dragDetails != null && start.metrics.axis == Axis.vertical) {
      start.context?.findRenderObject()?.showOnScreen(
        duration: const Duration(milliseconds: 100),
      );
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final padding = widget.padding.resolve(Directionality.of(context));
    return Scrollable(
      controller: _together,
      hitTestBehavior: HitTestBehavior.translucent,
      viewportBuilder: (context, offset) => _Body(
        key: _body,
        offset: offset,
        childOffset: () => _child,
        onLess: _showTyped,
        minChildHeight: widget.minChildHeight,
        held: widget.childMayScroll
            ? () => _held.currentContext?.findRenderObject() as _RenderHeld?
            : null,
        rowHeight: widget.childRowHeight,
        padding: padding,
        expand: widget.expand,
        top: widget.top,
        bottom: widget.bottom,
        child: SingleChildScrollView(
          // A list of the child's own keeps the primary controller.
          controller:
              widget.controller ?? (widget.childMayScroll ? _apart : null),
          padding: padding.copyWith(top: 0, bottom: 0),
          child: Builder(
            builder: (context) {
              _child = Scrollable.of(context).position;
              final held = _Held(
                key: _held,
                free: !widget.childMayScroll,
                child: widget.child,
              );
              return widget.childMayScroll
                  ? NotificationListener<ScrollStartNotification>(
                      onNotification: _showDragged,
                      child: held,
                    )
                  : held;
            },
          ),
        ),
      ),
    );
  }
}

// A controller whose position is of the kind another makes (a sheet's hands a
// drag to the sheet) and stays out of that one, which has the child's alone.
class _LikeController extends ScrollController {
  _LikeController(this.like);

  final ScrollController? like;

  @override
  ScrollPosition createScrollPosition(
    ScrollPhysics physics,
    ScrollContext context,
    ScrollPosition? oldPosition,
  ) =>
      like?.createScrollPosition(physics, context, oldPosition) ??
      super.createScrollPosition(physics, context, oldPosition);
}

// Holds what may scroll by itself to a height, and lets it be as tall as it
// is where it would run off that height.
class _Held extends SingleChildRenderObjectWidget {
  const _Held({super.key, required this.free, required super.child});

  final bool free;

  @override
  _RenderHeld createRenderObject(BuildContext context) => _RenderHeld();

  @override
  void updateRenderObject(BuildContext context, _RenderHeld renderObject) {
    if (free) renderObject.most = double.infinity;
  }
}

class _RenderHeld extends RenderProxyBox implements RawPaintsNothing {
  double _most = double.infinity;
  set most(double value) {
    if (value == _most) return;
    _most = value;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null || _most.isInfinite) return super.performLayout();
    var height = _most;
    // Once more, as much taller as it ran off; more only where a column
    // stands in another that was itself held.
    for (var i = 0; i < 4; i++) {
      child.layout(
        constraints.copyWith(
          maxHeight: math.min(constraints.maxHeight, height),
        ),
        parentUsesSize: true,
      );
      // The sizes further in may be read in a layout callback only.
      var missing = 0.0;
      invokeLayoutCallback<BoxConstraints>((_) => missing = _missing(child));
      if (missing <= precisionErrorTolerance) break;
      height += missing;
    }
    size = constraints.constrain(child.size);
  }

  // How much taller the columns, the wraps and the words in [box] are than
  // they were allowed to be. What a scroll view holds is its own affair.
  // A box of a fixed size inside may be laid out later in the frame: what it
  // holds may be new, or hold a text not measured yet.
  static double _missing(RenderObject box) {
    if (box is RenderAbstractViewport) return 0;
    if (box is RenderBox && !box.hasSize) return 0;
    if (box is RenderParagraph) {
      final given = box.constraints;
      final height = box.size.height;
      if (height < given.maxHeight || box.childCount > 0) return 0;
      return box
              .getDryLayout(given.copyWith(maxHeight: double.infinity))
              .height -
          height;
    }
    final lays =
        box is RenderFlex && box.direction == Axis.vertical ||
        box is RenderWrap && box.direction == Axis.horizontal;
    var most = 0.0;
    var first = 0.0;
    var last = lays ? (box as RenderBox).size.height : 0.0;
    box.visitChildren((child) {
      most = math.max(most, _missing(child));
      if (!lays || child is! RenderBox || !child.hasSize) return;
      final at = (child.parentData! as BoxParentData).offset.dy;
      first = math.min(first, at);
      last = math.max(last, at + child.size.height);
    });
    return lays
        ? math.max(most, last - first - (box as RenderBox).size.height)
        : most;
  }
}

enum _Slot { top, child, bottom }

class _Body extends SlottedMultiChildRenderObjectWidget<_Slot, RenderBox> {
  const _Body({
    super.key,
    required this.offset,
    required this.childOffset,
    required this.onLess,
    required this.minChildHeight,
    required this.held,
    required this.rowHeight,
    required this.padding,
    required this.expand,
    required this.top,
    required this.child,
    required this.bottom,
  });

  final ViewportOffset offset;
  final ViewportOffset? Function() childOffset;
  final VoidCallback onLess;
  final double minChildHeight;
  final _RenderHeld? Function()? held;
  final double? rowHeight;
  final EdgeInsets padding;
  final bool expand;
  final Widget? top;
  final Widget child;
  final Widget? bottom;

  @override
  _BodyElement createElement() => _BodyElement(this);

  @override
  Iterable<_Slot> get slots => _Slot.values;

  @override
  Widget? childForSlot(_Slot slot) => switch (slot) {
    _Slot.top => top,
    _Slot.child => child,
    _Slot.bottom => bottom,
  };

  @override
  _RenderBody createRenderObject(BuildContext context) =>
      _RenderBody(offset, childOffset, onLess, minChildHeight, padding, expand)
        ..held = held
        ..rowHeight = rowHeight;

  @override
  void updateRenderObject(BuildContext context, _RenderBody renderObject) {
    renderObject
      ..offset = offset
      ..childOffset = childOffset
      ..onLess = onLess
      ..held = held
      ..rowHeight = rowHeight
      ..minChildHeight = minChildHeight
      ..padding = padding
      ..expand = expand;
  }
}

// A viewport's element: what the child's scroll view says is a step further
// in, so the scrollbar of the three does not take it for theirs.
class _BodyElement extends SlottedRenderObjectElement<_Slot, RenderBox>
    with NotifiableElementMixin, ViewportElementMixin {
  _BodyElement(_Body super.widget);
}

// A column in a viewport of its own: it moves only while all three scroll.
class _RenderBody extends RenderBox
    with SlottedContainerRenderObjectMixin<_Slot, RenderBox>
    implements RenderAbstractViewport, RawPaintsNothing {
  _RenderBody(
    this._offset,
    this.childOffset,
    this.onLess,
    this._minChildHeight,
    this._padding,
    this._expand,
  );

  ViewportOffset _offset;
  set offset(ViewportOffset value) {
    if (value == _offset) return;
    if (attached) _offset.removeListener(_scrolled);
    _offset = value;
    if (attached) _offset.addListener(_scrolled);
    markNeedsLayout();
  }

  /// The child's own scroll position.
  ViewportOffset? Function() childOffset;

  /// Told, after the frame, that the height shrank or what scrolls changed.
  VoidCallback onLess;

  _RenderHeld? Function()? _held;

  /// What holds a child that may scroll by itself. Null: the child does not.
  set held(_RenderHeld? Function()? value) {
    final other = (value == null) != (_held == null);
    _held = value;
    if (other) markNeedsLayout();
  }

  double? _rowHeight;
  set rowHeight(double? value) {
    if (value == _rowHeight) return;
    _rowHeight = value;
    markNeedsLayout();
  }

  double _minChildHeight;
  set minChildHeight(double value) {
    if (value == _minChildHeight) return;
    _minChildHeight = value;
    markNeedsLayout();
  }

  EdgeInsets _padding;
  set padding(EdgeInsets value) {
    if (value == _padding) return;
    _padding = value;
    markNeedsLayout();
  }

  bool _expand;
  set expand(bool value) {
    if (value == _expand) return;
    _expand = value;
    markNeedsLayout();
  }

  /// Whether all three scroll.
  bool _together = false;

  double _contentHeight = 0;

  double get _most => math.max(0, _contentHeight - size.height);

  Offset get _shift => Offset(0, -_offset.pixels);

  void _scrolled() {
    markNeedsPaint();
    markNeedsSemanticsUpdate();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _offset.addListener(_scrolled);
  }

  @override
  void detach() {
    _offset.removeListener(_scrolled);
    super.detach();
  }

  @override
  void setupParentData(RenderObject child) {
    if (child.parentData is! BoxParentData) child.parentData = BoxParentData();
  }

  RenderBox? get _top => childForSlot(_Slot.top);
  RenderBox get _child => childForSlot(_Slot.child)!;
  RenderBox? get _bottom => childForSlot(_Slot.bottom);

  // A column's width: all of it. A child alone keeps its own. The child has the
  // padding at its sides in what scrolls, so that it is cut at the body's edges.
  BoxConstraints _across(BoxConstraints box) => !box.hasBoundedWidth
      ? const BoxConstraints()
      : _top == null && _bottom == null
      ? box.widthConstraints()
      : BoxConstraints.tightFor(width: box.maxWidth);

  BoxConstraints _within(BoxConstraints across) =>
      across.deflate(_padding.copyWith(top: 0, bottom: 0));

  ({Size size, bool together, double content}) _measure(
    BoxConstraints box,
    ChildLayouter layout, {
    void Function({required bool together})? before,
    void Function(double height)? hold,
  }) {
    final across = _across(box);
    final top = _top, bottom = _bottom;
    final within = _within(across);
    final over = top == null ? Size.zero : layout(top, within);
    final under = bottom == null ? Size.zero : layout(bottom, within);
    final round = _padding.vertical + over.height + under.height;
    final room = math.max(0.0, box.maxHeight - round);
    hold?.call(math.max(room, _minChildHeight));
    var together = false;
    Size middle;
    if (room >= _minChildHeight) {
      before?.call(together: false);
      final row = _rowHeight;
      final most = row == null || room.isInfinite
          ? room
          : ((room + precisionErrorTolerance) / row).floor() * row;
      middle = layout(
        _child,
        across.copyWith(
          minHeight: _expand && most.isFinite ? most : 0,
          maxHeight: most,
        ),
      );
    } else {
      middle = layout(_child, across);
      together = middle.height > room + precisionErrorTolerance;
      if (together) before?.call(together: true);
    }
    final content = round + middle.height;
    final width = across.hasTightWidth
        ? across.maxWidth
        : math.max(
            middle.width,
            _padding.horizontal + math.max(over.width, under.width),
          );
    final size = box.constrain(
      Size(width, _expand && box.hasBoundedHeight ? box.maxHeight : content),
    );
    return (size: size, together: together, content: content);
  }

  @override
  void performLayout() {
    final was = _together;
    final old = hasSize ? size.height : null;
    final child = childOffset();
    final scrolled = child != null && child.hasPixels ? child.pixels : 0.0;
    final laid = _measure(
      constraints,
      ChildLayoutHelper.layoutChild,
      hold: (height) {
        final held = _held?.call();
        if (held == null) return;
        invokeLayoutCallback<BoxConstraints>((_) => held.most = height);
      },
      // What was in view stays where it was: the child stands as far under
      // the top's place, whichever of the two has scrolled.
      before: ({required together}) {
        if (together == was || !_offset.hasPixels) return;
        if (together) {
          _offset.correctBy(scrolled);
        } else {
          child?.correctBy(_offset.pixels);
          _offset.correctBy(-_offset.pixels);
        }
      },
    );
    size = laid.size;
    _together = laid.together;
    _contentHeight = laid.content;

    var y = _padding.top;
    for (final box in [?_top, _child, ?_bottom]) {
      final x = box == _child ? 0.0 : _padding.left;
      (box.parentData! as BoxParentData).offset = Offset(x, y);
      y += box.size.height;
    }

    if (_offset.hasPixels) {
      final to = _offset.pixels.clamp(0.0, _most);
      if (to != _offset.pixels) _offset.correctBy(to - _offset.pixels);
    }
    _offset
      ..applyViewportDimension(size.height)
      ..applyContentDimensions(0, _most);
    if (old != null && (size.height < old || _together != was)) {
      WidgetsBinding.instance.addPostFrameCallback((_) => onLess());
    }
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _measure(constraints, ChildLayoutHelper.dryLayoutChild).size;

  double _widest(double Function(RenderBox box) of) => [
    for (final box in children)
      of(box) + (box == _child ? 0 : _padding.horizontal),
  ].fold(0, math.max);

  double _sum(double width, double Function(RenderBox box, double width) of) {
    final inner = math.max(0.0, width - _padding.horizontal);
    return children.fold(
      _padding.vertical,
      (sum, box) => sum + of(box, box == _child ? width : inner),
    );
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _widest((box) => box.getMinIntrinsicWidth(double.infinity));

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _widest((box) => box.getMaxIntrinsicWidth(double.infinity));

  @override
  double computeMinIntrinsicHeight(double width) =>
      _sum(width, (box, width) => box.getMinIntrinsicHeight(width));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _sum(width, (box, width) => box.getMaxIntrinsicHeight(width));

  bool get _clips => _most > 0;

  /// Whether what it holds is cut at its edges, by the name Flutter's own
  /// viewports have it.
  Clip get clipBehavior => _clips ? Clip.hardEdge : Clip.none;

  final LayerHandle<ClipRectLayer> _clip = LayerHandle<ClipRectLayer>();

  @override
  void dispose() {
    _clip.layer = null;
    super.dispose();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    void all(PaintingContext context, Offset offset) {
      for (final box in [?_top, _child, ?_bottom]) {
        final at = (box.parentData! as BoxParentData).offset;
        context.paintChild(box, offset + at + _shift);
      }
    }

    if (_clips) {
      _clip.layer = context.pushClipRect(
        needsCompositing,
        offset,
        Offset.zero & size,
        all,
        oldLayer: _clip.layer,
      );
    } else {
      _clip.layer = null;
      all(context, offset);
    }
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    final at = (child.parentData! as BoxParentData).offset + _shift;
    transform.translateByDouble(at.dx, at.dy, 0, 1);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final box in [?_bottom, _child, ?_top]) {
      final hit = result.addWithPaintOffset(
        offset: (box.parentData! as BoxParentData).offset + _shift,
        position: position,
        hitTest: (result, at) => box.hitTest(result, position: at),
      );
      if (hit) return true;
    }
    return false;
  }

  @override
  Rect? describeApproximatePaintClip(RenderObject child) =>
      _clips ? Offset.zero & size : null;

  @override
  Rect describeSemanticsClip(RenderObject? child) => Rect.fromLTRB(
    0,
    -_offset.pixels,
    size.width,
    size.height + _most - _offset.pixels,
  );

  @override
  RevealedOffset getOffsetToReveal(
    RenderObject target,
    double alignment, {
    Rect? rect,
    Axis? axis,
  }) {
    rect ??= target.paintBounds;
    if (target is! RenderBox) {
      return RevealedOffset(offset: _offset.pixels, rect: rect);
    }
    // Where it is now, in what is shown.
    final now = MatrixUtils.transformRect(target.getTransformTo(this), rect);
    final to =
        now.top + _offset.pixels - (size.height - now.height) * alignment;
    return RevealedOffset(
      offset: to,
      rect: now.shift(Offset(0, _offset.pixels - to)),
    );
  }

  @override
  void showOnScreen({
    RenderObject? descendant,
    Rect? rect,
    Duration duration = Duration.zero,
    Curve curve = Curves.ease,
  }) {
    if (!_offset.allowImplicitScrolling) {
      return super.showOnScreen(
        descendant: descendant,
        rect: rect,
        duration: duration,
        curve: curve,
      );
    }
    final shown = RenderViewportBase.showInViewport(
      descendant: descendant,
      viewport: this,
      offset: _offset,
      rect: rect,
      duration: duration,
      curve: curve,
    );
    super.showOnScreen(rect: shown, duration: duration, curve: curve);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('together', value: _together, ifTrue: 'all scroll'))
      ..add(DoubleProperty('scrolled', _offset.hasPixels ? _offset.pixels : 0));
  }
}
