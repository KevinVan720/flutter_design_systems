/// A small piece that changes where it stands: a word, an icon, a line. The
/// old one leaves, the new one comes, and the width and the height follow.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'internal/swap_wait.dart';
import 'motion.dart';

/// Builds what a [RawSwap] shows for [value].
///
/// {@category Motion & haptics}
typedef RawSwapBuilder<T> = Widget Function(BuildContext context, T value);

/// Draws [child] on its way in or out of a [RawSwap].
///
/// {@category Motion & haptics}
typedef RawSwapTransitionBuilder = Widget Function(
  BuildContext context,
  RawSwapDetails details,
  Widget child,
);

/// One piece of a [RawSwap] on its way, as a transition draws it.
///
/// {@category Motion & haptics}
@immutable
class RawSwapDetails {
  /// A piece's details; the swap makes them.
  const RawSwapDetails({
    required this.value,
    required this.presence,
    required this.isLeaving,
    required this.isAhead,
    required this._covered,
    required this._room,
  });

  /// The [RawSwap.value] the piece was built for: the old one while it leaves.
  final Object? value;

  /// How far it is there: from 0 to 1 as it comes, back to 0 as it leaves,
  /// turned round where it is when the value goes back. On a spring it may
  /// pass 1 for a moment.
  final Animation<double> presence;

  /// Whether the piece is on its way out.
  final bool isLeaving;

  /// Whether its way in or out is ahead, where new pieces come from, or
  /// behind, where old ones go. A piece turned round half way keeps its side,
  /// so a slide drawn from this goes back the way it came.
  final bool isAhead;

  final ValueGetter<double> _covered;
  final ValueGetter<Size> _room;

  /// How far a newer piece coming from ahead is there over this one, 0 to 1:
  /// where a wipe hides the old piece as the new one is written over it. It
  /// changes with every frame, so read it while painting.
  double get covered => _covered();

  /// The largest width and height among the pieces shown: what a wipe across
  /// the old and the new piece runs along. Known once they are laid out, so
  /// read it while painting (a clipper, a painter), not while building.
  Size get room => _room();
}

/// Shows [builder]'s piece for [value], and changes it in place when [value]
/// changes: "Send" to "Stop", "Copy" to "Copied", a spinner to a check, a
/// skeleton to the text it stood for.
///
/// ## Moving
///
/// The old piece leaves and the new one comes, each drawn on its way by
/// [transitionBuilder] from its [RawSwapDetails.presence]. The box moves from
/// the size it has to the new piece's on [sizeMotion], so what stands beside
/// it follows instead of jumping, and its baseline is the new piece's.
/// Changed half way, everything goes on from where it is; changed back, the
/// same piece turns round, its state kept.
///
/// A piece that only grows or is told something new while [value] stays the
/// same is no change: the box takes its size at once.
///
/// Under Reduce Motion the box takes the new size at once, the pieces fade
/// for a moment in place, and [transitionBuilder] isn't asked.
///
/// ## Focus and screen reader
///
/// A piece on its way out takes no taps and no focus and isn't read. If it
/// held the focus, the first control of the new piece takes it. The change
/// isn't announced: put a `Semantics(liveRegion: true)` round a change a
/// reader must hear at once.
///
/// Flutter's nearest is `AnimatedSwitcher`, which tells pieces apart by key
/// or type, keeps the old one in reach, and takes the largest one's size
/// until all are gone.
///
/// ```dart
/// RawSwap<bool>(
///   value: copied,
///   builder: (context, copied) => Text(copied ? 'Copied' : 'Copy'),
///   transitionBuilder: (context, details, child) =>
///       FadeTransition(opacity: details.presence, child: child),
/// )
/// ```
///
/// {@category Motion & haptics}
class RawSwap<T> extends StatefulWidget {
  /// Shows [builder]'s piece for [value].
  const RawSwap({
    super.key,
    required this.value,
    required this.builder,
    required this.transitionBuilder,
    this.motion = const RawMotion.spring(dampingRatio: 1, stiffness: 1400),
    this.sizeMotion,
    this.alignment,
    this.sizeStep = Size.zero,
    this.clipBehavior = Clip.hardEdge,
  });

  /// What is shown. A value unlike the last (`==`) is a change.
  final T value;

  /// Builds the piece for a value. It is asked again for an old value while
  /// its piece leaves.
  final RawSwapBuilder<T> builder;

  /// Draws a piece on its way in or out. A piece at rest stands as built.
  final RawSwapTransitionBuilder transitionBuilder;

  /// How a piece comes and leaves.
  final RawMotion motion;

  /// How the box moves to its new size, on a spring
  /// ([RawMotionPolicy.springOf]); null: as [motion].
  final RawMotion? sizeMotion;

  /// Where the pieces stand in the box while it moves; null: where the old
  /// one stood. A box that grows from its middle, such as a word in a button
  /// with room to spare, then holds them in its middle, one at the end of a
  /// row at its end, any other at its start; up and down in the middle, and at
  /// the top where the box moves in steps ([sizeStep]).
  final AlignmentGeometry? alignment;

  /// The steps the box moves in, for a design system on a grid of cells: a
  /// moving width and height are rounded up to whole steps. A side of 0
  /// moves smoothly.
  final Size sizeStep;

  /// Whether a piece wider or higher than the moving box is cut at that edge.
  final Clip clipBehavior;

  @override
  State<RawSwap<T>> createState() => _RawSwapState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(ObjectFlagProperty<RawSwapBuilder<T>>.has('builder', builder))
      ..add(
        ObjectFlagProperty<RawSwapTransitionBuilder>.has(
          'transitionBuilder',
          transitionBuilder,
        ),
      )
      ..add(DiagnosticsProperty<RawMotion>('motion', motion))
      ..add(
        DiagnosticsProperty<RawMotion>(
          'sizeMotion',
          sizeMotion,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<AlignmentGeometry>(
          'alignment',
          alignment,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Size>(
          'sizeStep',
          sizeStep,
          defaultValue: Size.zero,
        ),
      )
      ..add(
        EnumProperty<Clip>(
          'clipBehavior',
          clipBehavior,
          defaultValue: Clip.hardEdge,
        ),
      );
  }
}

// One value's piece, there or on its way.
class _Piece<T> {
  _Piece(this.value, this.presence);

  final T value;
  final AnimationController presence;

  // The piece keeps its state whatever is drawn round it on its way.
  final GlobalKey body = GlobalKey();
  final FocusNode area = FocusNode(
    debugLabel: 'RawSwap piece',
    canRequestFocus: false,
    skipTraversal: true,
  );
  bool leaving = false;
  bool ahead = true;

  // What starts it once it has stood still for [wait], while it waits.
  VoidCallback? start;
  Duration wait = Duration.zero;

  Duration get waitLeft => start == null
      ? Duration.zero
      : wait - (presence.lastElapsedDuration ?? Duration.zero);

  bool get gone => leaving && !presence.isAnimating && presence.value <= 0;

  bool get resting => !leaving && !presence.isAnimating;

  void dispose() {
    presence.dispose();
    area.dispose();
  }
}

// Stands still at a place for a time.
class _Still extends Simulation {
  _Still(this.place, Duration time)
    : _seconds = time.inMicroseconds / Duration.microsecondsPerSecond;

  final double place;
  final double _seconds;

  @override
  double x(double time) => place;

  @override
  double dx(double time) => 0;

  @override
  bool isDone(double time) => time >= _seconds;
}

class _RawSwapState<T> extends State<RawSwap<T>> with TickerProviderStateMixin {
  // The piece in force is the last, over those on their way out.
  late final List<_Piece<T>> _pieces = [_piece(1)];
  late final AnimationController _width = AnimationController.unbounded(
    vsync: this,
  );
  late final AnimationController _height = AnimationController.unbounded(
    vsync: this,
  );
  final _Room _room = _Room();
  int _change = 0;

  // The value's piece, [there] from 0 to 1.
  _Piece<T> _piece(double there) {
    // A timed token takes its share of the time when turned round, which
    // needs the ends; a spring may pass 1.
    final presence = widget.motion is RawTimedMotion
        ? AnimationController(vsync: this, value: there)
        : AnimationController.unbounded(vsync: this, value: there);
    final piece = _Piece(widget.value, presence);
    presence.addStatusListener((status) => _moved(piece, status));
    return piece;
  }

  void _moved(_Piece<T> piece, AnimationStatus status) {
    if (status.isAnimating || !mounted) return;
    final start = piece.start;
    if (start != null) {
      piece.start = null;
      return start();
    }
    setState(_clear);
  }

  // Sends [piece] to [target], once it has stood where it is for [wait].
  void _drive(
    _Piece<T> piece,
    double target,
    Duration wait,
    RawMotionMode mode,
  ) {
    // Under Reduce Motion the pieces only fade, which is an effect.
    void start() => widget.motion.drive(
      piece.presence,
      target,
      mode: mode,
      effects: mode != RawMotionMode.full,
    );
    piece.start = null;
    if (wait <= Duration.zero || piece.presence.value == target) {
      return start();
    }
    piece
      ..wait = wait
      ..start = start;
    piece.presence.animateWith(_Still(piece.presence.value, wait));
  }

  // Takes away the pieces that have left.
  void _clear() {
    for (final piece in _pieces.where((p) => p.gone).toList()) {
      _pieces.remove(piece);
      // Its controller may be telling us so: let it finish first.
      WidgetsBinding.instance.addPostFrameCallback((_) => piece.dispose());
    }
  }

  @override
  void didUpdateWidget(RawSwap<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value == oldWidget.value) return;
    final mode = RawMotionScope.of(context);
    final old = _pieces.last;
    final focused = old.area.hasFocus;
    var next = _pieces.where((p) => p.value == widget.value).firstOrNull;
    if (next == null) {
      next = _piece(0);
    } else {
      _pieces.remove(next);
    }
    _pieces.add(next);
    _change++;
    // A piece on its way turns round where it is; one that still waits hands
    // on the rest of its wait.
    final wait = mode != RawMotionMode.full
        ? Duration.zero
        : old.resting
        ? SwapWait.of(context)
        : old.waitLeft;
    // At rest it goes on behind; caught on its way in, it turns back.
    if (old.resting) old.ahead = false;
    old.leaving = true;
    next.leaving = false;
    _drive(old, 0, wait, mode);
    _drive(next, 1, wait, mode);
    _clear();
    if (focused) _handFocusOn(next);
  }

  // The focus was in the piece that leaves: to the new one's first control.
  void _handFocusOn(_Piece<T> next) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || next.leaving) return;
      for (final node in next.area.descendants) {
        if (node.canRequestFocus && !node.skipTraversal) {
          node.requestFocus();
          return;
        }
      }
    });
  }

  @override
  void dispose() {
    for (final piece in _pieces) {
      piece.dispose();
    }
    _width.dispose();
    _height.dispose();
    super.dispose();
  }

  double _coverOf(_Piece<T> piece) {
    var cover = 0.0;
    for (final over in _pieces.skip(_pieces.indexOf(piece) + 1)) {
      if (over.ahead) cover = math.max(cover, over.presence.value);
    }
    return math.min(cover, 1);
  }

  Widget _build(BuildContext context, _Piece<T> piece, bool reduced) {
    Widget child = KeyedSubtree(
      key: piece.body,
      child: Builder(
        builder: (context) => widget.builder(context, piece.value),
      ),
    );
    if (!piece.resting) {
      child = reduced
          ? FadeTransition(opacity: piece.presence, child: child)
          : widget.transitionBuilder(
              context,
              RawSwapDetails(
                value: piece.value,
                presence: piece.presence,
                isLeaving: piece.leaving,
                isAhead: piece.ahead,
                covered: () => _coverOf(piece),
                room: () => _room.size,
              ),
              child,
            );
    }
    return Focus(
      key: ObjectKey(piece),
      focusNode: piece.area,
      includeSemantics: false,
      child: ExcludeFocus(
        excluding: piece.leaving,
        child: IgnorePointer(
          ignoring: piece.leaving,
          child: ExcludeSemantics(excluding: piece.leaving, child: child),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final policy = RawMotionPolicy.of(context);
    return _SwapBox(
      change: _change,
      width: _width,
      height: _height,
      room: _room,
      spring: policy.reduceMotion
          ? null
          : policy.springOf(widget.sizeMotion ?? widget.motion),
      alignment: widget.alignment,
      textDirection: Directionality.maybeOf(context),
      step: widget.sizeStep,
      clipBehavior: widget.clipBehavior,
      children: [
        for (final piece in _pieces)
          _build(context, piece, policy.reduceMotion),
      ],
    );
  }
}

// The largest size among the pieces, from their last layout.
class _Room {
  Size size = Size.zero;
}

class _SwapBox extends MultiChildRenderObjectWidget {
  const _SwapBox({
    required this.change,
    required this.width,
    required this.height,
    required this.room,
    required this.spring,
    required this.alignment,
    required this.textDirection,
    required this.step,
    required this.clipBehavior,
    required super.children,
  });

  final int change;
  final AnimationController width;
  final AnimationController height;
  final _Room room;

  /// The spring the size runs on; null: the size is taken at once.
  final SpringDescription? spring;
  final AlignmentGeometry? alignment;
  final TextDirection? textDirection;
  final Size step;
  final Clip clipBehavior;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderSwap(
    change: change,
    width: width,
    height: height,
    room: room,
    spring: spring,
    alignment: alignment,
    textDirection: textDirection,
    step: step,
    clipBehavior: clipBehavior,
  );

  @override
  void updateRenderObject(BuildContext context, _RenderSwap renderObject) {
    renderObject
      ..change = change
      ..spring = spring
      ..alignment = alignment
      ..textDirection = textDirection
      ..step = step
      ..clipBehavior = clipBehavior;
  }
}

class _SwapSlot extends ContainerBoxParentData<RenderBox> {}

class _RenderSwap extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _SwapSlot>,
        RenderBoxContainerDefaultsMixin<RenderBox, _SwapSlot> {
  _RenderSwap({
    required this._change,
    required this.width,
    required this.height,
    required this.room,
    required this.spring,
    required this._alignment,
    required this._textDirection,
    required this._step,
    required this._clipBehavior,
  });

  final AnimationController width;
  final AnimationController height;
  final _Room room;
  SpringDescription? spring;

  int _change;
  set change(int value) {
    if (value == _change) return;
    _change = value;
    if (childCount < 2 && !_moving) _lookRound();
    markNeedsLayout();
  }

  AlignmentGeometry? _alignment;
  set alignment(AlignmentGeometry? value) {
    if (value == _alignment) return;
    _alignment = value;
    markNeedsLayout();
  }

  TextDirection? _textDirection;
  set textDirection(TextDirection? value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  Size _step;
  set step(Size value) {
    if (value == _step) return;
    _step = value;
    markNeedsLayout();
  }

  Clip _clipBehavior;
  set clipBehavior(Clip value) {
    if (value == _clipBehavior) return;
    _clipBehavior = value;
    markNeedsPaint();
  }

  // The change the size last set out for, and where it goes; null before the
  // first layout.
  int _laidChange = 0;
  Size? _target;
  bool _cutWidth = false;
  bool _cutHeight = false;

  // Whether the change the box is on its way for made it smaller.
  bool _narrows = false;
  bool _flattens = false;
  bool _laying = false;

  bool get _moving => width.isAnimating || height.isAnimating;

  // The boxes round this one as a change found them at rest, each with its
  // width and with this box's left edge in it, and the width this one had.
  final List<(RenderBox, double, double)> _around = [];
  double _widthThen = 0;

  // How much of what the box grows by goes to its left, 0 to 1; null while
  // that isn't known.
  double? _toLeft;

  // Where a piece stands with no [alignment] given and nothing known.
  Alignment get _resting =>
      (_alignment ??
              (_step.height > 0
                  ? AlignmentDirectional.topStart
                  : AlignmentDirectional.centerStart))
          .resolve(_textDirection);

  void _lookRound() {
    _around.clear();
    if (_alignment != null || !hasSize) return;
    _widthThen = size.width;
    var left = 0.0;
    RenderBox box = this;
    while (true) {
      final parent = box.parent;
      if (parent is! RenderBox || !parent.hasSize) break;
      if (box.parentData case final BoxParentData slot) left += slot.offset.dx;
      _around.add((parent, parent.size.width, left));
      box = parent;
    }
  }

  // With no [alignment] given, the pieces stand where the old one stood. How
  // the box moves shows only once all round it is laid out: from where it is
  // now in the nearest box that kept its width. Scrolling and a pressed
  // button's scale are no part of that.
  void _keepInPlace() {
    final grown = size.width - _widthThen;
    if (grown.abs() > 0.01) {
      var left = 0.0;
      RenderBox box = this;
      for (final (parent, width, before) in _around) {
        if (box.parent != parent) break;
        if (box.parentData case final BoxParentData slot) {
          left += slot.offset.dx;
        }
        if ((parent.size.width - width).abs() < 0.01) {
          _toLeft = clampDouble((before - left) / grown, 0, 1);
          break;
        }
        box = parent;
      }
    }
    final toLeft = _toLeft;
    if (toLeft == null) return;
    // The old piece stands still; on a grid of cells the others stand whole
    // steps from it.
    final old = grown * toLeft;
    final step = childCount > 1 ? _step.width : 0.0;
    for (
      RenderBox? child = firstChild;
      child != null;
      child = childAfter(child)
    ) {
      final slot = child.parentData! as _SwapSlot;
      var x = (size.width - child.size.width) * toLeft;
      if (step > 0) x = old + ((x - old) / step).roundToDouble() * step;
      slot.offset = Offset(x, slot.offset.dy);
    }
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _SwapSlot) child.parentData = _SwapSlot();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    width.addListener(_ticked);
    height.addListener(_ticked);
  }

  @override
  void detach() {
    width.removeListener(_ticked);
    height.removeListener(_ticked);
    _around.clear();
    super.detach();
  }

  // A side moved; one this layout sets itself needs no other.
  void _ticked() {
    if (!_laying) markNeedsLayout();
  }

  // The size the box has now, in whole steps.
  Size get _now => Size(
    _stepped(width.value, _step.width),
    _stepped(height.value, _step.height),
  );

  static double _stepped(double value, double step) {
    final v = math.max(0.0, value);
    return step <= 0 ? v : (v / step - 1e-3).ceil() * step;
  }

  // Whether a layout asked for now would still find the box on its way.
  bool get _onTheWay =>
      _target != null && spring != null && (_moving || _change != _laidChange);

  @override
  double computeMinIntrinsicWidth(double height) =>
      lastChild?.getMinIntrinsicWidth(height) ?? 0;

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _onTheWay ? _now.width : lastChild?.getMaxIntrinsicWidth(height) ?? 0;

  @override
  double computeMinIntrinsicHeight(double width) =>
      _onTheWay ? _now.height : lastChild?.getMinIntrinsicHeight(width) ?? 0;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _onTheWay ? _now.height : lastChild?.getMaxIntrinsicHeight(width) ?? 0;

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    if (_onTheWay) return constraints.constrain(_now);
    return lastChild?.getDryLayout(constraints) ?? constraints.smallest;
  }

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final child = lastChild;
    if (child == null) return null;
    final at = child.getDryBaseline(constraints, baseline);
    if (at == null) return null;
    final box = getDryLayout(constraints);
    final own = child.getDryLayout(constraints);
    return at + _resting.alongOffset(box - own as Offset).dy;
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    final child = lastChild;
    if (child == null) return null;
    final at = child.getDistanceToActualBaseline(baseline);
    if (at == null) return null;
    return at + (child.parentData! as _SwapSlot).offset.dy;
  }

  void _setOut(Size target) {
    final spring = this.spring;
    final from = _target;
    final changed = _change != _laidChange;
    _laidChange = _change;
    _target = target;
    if (from == null || spring == null || !(changed || _moving)) {
      _land(target);
      return;
    }
    if (target == from && !changed) return;
    if (!changed) {
      _grow(width, target.width - from.width, target.width, spring);
      _grow(height, target.height - from.height, target.height, spring);
      return;
    }
    _narrows = target.width < width.value;
    _flattens = target.height < height.value;
    _run(width, target.width, spring);
    _run(height, target.height, spring);
  }

  // The piece in force has grown by [by] on the way: the box takes that at
  // once, as at rest, and goes on with what it had left. Set out anew for it,
  // a piece that keeps growing would never be caught up with.
  static void _grow(
    AnimationController side,
    double by,
    double to,
    SpringDescription spring,
  ) {
    if (!side.isAnimating) {
      side.value = to;
    } else if (by != 0) {
      side.animateWith(
        rawSpringSimulation(
          spring,
          from: side.value + by,
          to: to,
          velocity: side.velocity,
          tolerance: _within,
        ),
      );
    }
  }

  static void _run(
    AnimationController side,
    double to,
    SpringDescription spring,
  ) {
    if (side.value == to && !side.isAnimating) return;
    side.springTo(to, spring, tolerance: _within);
  }

  // Within a tenth of a pixel, and slow: there.
  static const Tolerance _within = Tolerance(distance: 0.1, velocity: 4);

  void _land(Size target) {
    if (width.value != target.width || width.isAnimating) {
      width.value = target.width;
    }
    if (height.value != target.height || height.isAnimating) {
      height.value = target.height;
    }
  }

  @override
  void performLayout() {
    final current = lastChild;
    if (current == null) {
      size = constraints.smallest;
      return;
    }
    var room = Size.zero;
    for (
      RenderBox? child = firstChild;
      child != null;
      child = childAfter(child)
    ) {
      child.layout(constraints, parentUsesSize: true);
      room = Size(
        math.max(room.width, child.size.width),
        math.max(room.height, child.size.height),
      );
    }
    this.room.size = room;
    _laying = true;
    _setOut(current.size);
    _laying = false;
    size = constraints.constrain(_moving ? _now : current.size);
    final alignment = _resting;
    _cutWidth = _cutHeight = false;
    for (
      RenderBox? child = firstChild;
      child != null;
      child = childAfter(child)
    ) {
      (child.parentData! as _SwapSlot).offset = alignment.alongOffset(
        size - child.size as Offset,
      );
      _cutWidth |= child.size.width > size.width + 0.01;
      _cutHeight |= child.size.height > size.height + 0.01;
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  // Past any screen.
  static const double _beyond = 1e5;

  final LayerHandle<ClipRectLayer> _clip = LayerHandle<ClipRectLayer>();

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_around.isNotEmpty) _keepInPlace();
    if ((_cutWidth || _cutHeight) && _clipBehavior != Clip.none) {
      // Only along the side a piece is too long for: one that glides, or
      // throws a shadow, over the other side is whole there.
      final beyondX = _cutWidth ? 0.0 : _beyond;
      final beyondY = _cutHeight ? 0.0 : _beyond;
      // A box on its way to a smaller piece may bounce past that one's size:
      // it cuts the old one alone.
      final now = lastChild!;
      final piece = (now.parentData! as _SwapSlot).offset & now.size;
      _clip.layer = context.pushClipRect(
        needsCompositing,
        offset,
        Rect.fromLTRB(
          (_narrows ? math.min(0, piece.left) : 0) - beyondX,
          (_flattens ? math.min(0, piece.top) : 0) - beyondY,
          (_narrows ? math.max(size.width, piece.right) : size.width) + beyondX,
          (_flattens ? math.max(size.height, piece.bottom) : size.height) +
              beyondY,
        ),
        defaultPaint,
        clipBehavior: _clipBehavior,
        oldLayer: _clip.layer,
      );
    } else {
      _clip.layer = null;
      defaultPaint(context, offset);
    }
  }

  @override
  void dispose() {
    _clip.layer = null;
    super.dispose();
  }
}
