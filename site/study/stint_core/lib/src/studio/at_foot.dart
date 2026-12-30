import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// A talk that is shorter than its room, at the foot of it, over the field.
///
/// What joins it pushes up what was said before, as the [RawFollowEnd] round it
/// scrolls a longer one: on the same motion, and with less motion at once.
/// With the [room] and the [padding] it goes at once, as the field does.
class StandsAtFoot extends StatefulWidget {
  const StandsAtFoot({
    super.key,
    required this.room,
    this.padding = EdgeInsets.zero,
    required this.child,
  });

  /// How high the room is; a talk that is higher has its own height.
  final double room;

  /// What the room keeps free round the talk.
  final EdgeInsets padding;

  final Widget child;

  @override
  State<StandsAtFoot> createState() => _StandsAtFootState();
}

class _StandsAtFootState extends State<StandsAtFoot>
    with SingleTickerProviderStateMixin {
  RawMotion _motion = RawMotion.none;

  /// How far below its place the talk is still drawn.
  final _below = ValueNotifier<double>(0);
  late final Ticker _ticker = createTicker(_tick);
  Duration _last = Duration.zero;
  double _speed = 0;

  // Called as the talk is laid out: it is drawn after that.
  void _push(double by) {
    if (_motion == RawMotion.none || rawReduceMotionOf(context)) return;
    _below.value = math.max(0, _below.value + by);
    if (_ticker.isActive) return;
    _speed = 0;
    _last = Duration.zero;
    _ticker.start();
  }

  void _tick(Duration elapsed) {
    final seconds =
        (elapsed - _last).inMicroseconds / Duration.microsecondsPerSecond;
    _last = elapsed;
    final spring = SpringSimulation(
      RawMotionPolicy.of(context).springOf(_motion),
      _below.value,
      0,
      _speed,
    );
    var below = spring.x(seconds);
    _speed = spring.dx(seconds);
    // The newest line is in view soon, however much comes at once.
    if (below > 12) below = 12 + (below - 12) * math.exp(-seconds / .025);
    final there = below <= 0 || below < .5 && _speed.abs() < 8;
    if (there) _ticker.stop();
    _below.value = there ? 0 : below;
  }

  @override
  void dispose() {
    _ticker.dispose();
    _below.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final list = context.findAncestorWidgetOfExactType<RawFollowEnd>();
    _motion = list?.motion ?? RawMotion.none;
    return _AtFoot(
      room: widget.room,
      padding: widget.padding,
      below: _below,
      onPushed: _push,
      child: widget.child,
    );
  }
}

class _AtFoot extends SingleChildRenderObjectWidget {
  const _AtFoot({
    required this.room,
    required this.padding,
    required this.below,
    required this.onPushed,
    required super.child,
  });

  final double room;
  final EdgeInsets padding;
  final ValueNotifier<double> below;
  final ValueChanged<double> onPushed;

  @override
  _RenderAtFoot createRenderObject(BuildContext context) =>
      _RenderAtFoot(room, padding, below, onPushed);

  @override
  void updateRenderObject(BuildContext context, _RenderAtFoot renderObject) =>
      renderObject
        ..room = room
        ..padding = padding;
}

class _RenderAtFoot extends RenderShiftedBox {
  _RenderAtFoot(this._room, this._padding, this.below, this.onPushed)
    : super(null);

  final ValueNotifier<double> below;
  final ValueChanged<double> onPushed;
  final _clip = LayerHandle<ClipRectLayer>();

  // The talk's size when it was last drawn. It may be laid out more than once
  // before it is drawn, in another room to measure it: only the last push counts.
  Size? _talk;
  double _pushed = 0;

  double _room;
  set room(double value) {
    if (value == _room) return;
    _room = value;
    markNeedsLayout();
  }

  EdgeInsets _padding;
  set padding(EdgeInsets value) {
    if (value == _padding) return;
    _padding = value;
    markNeedsLayout();
  }

  Offset get _shift => Offset(0, below.value);

  void _moved() {
    markNeedsPaint();
    markNeedsSemanticsUpdate();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    below.addListener(_moved);
  }

  @override
  void detach() {
    below.removeListener(_moved);
    super.detach();
  }

  @override
  void dispose() {
    _clip.layer = null;
    super.dispose();
  }

  // How far below the room's top a talk [high] stands.
  double _topOf(double high) =>
      math.max(_padding.top, _room - _padding.bottom - high);

  Size _sizeFor(Size talk, BoxConstraints constraints) => constraints.constrain(
    Size(
      talk.width + _padding.horizontal,
      _topOf(talk.height) + talk.height + _padding.bottom,
    ),
  );

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _sizeFor(child!.getDryLayout(constraints.deflate(_padding)), constraints);

  @override
  void performLayout() {
    child!.layout(constraints.deflate(_padding), parentUsesSize: true);
    final talk = child!.size, before = _talk;
    size = _sizeFor(talk, constraints);
    final top = _topOf(talk.height);
    (child!.parentData! as BoxParentData).offset = Offset(_padding.left, top);
    // In another width its lines are others, and nothing joined it.
    final joined =
        before != null &&
        before.width == talk.width &&
        before.height < talk.height;
    final push = joined ? _topOf(before.height) - top : 0.0;
    if (push != _pushed) onPushed(push - _pushed);
    _pushed = push;
  }

  @override
  void applyPaintTransform(RenderObject child, Matrix4 transform) {
    super.applyPaintTransform(child, transform);
    transform.translateByDouble(0, below.value, 0, 1);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      result.addWithPaintOffset(
        offset: _shift,
        position: position,
        hitTest: (result, position) =>
            super.hitTestChildren(result, position: position),
      );

  // What is on its way comes from behind the field.
  @override
  void paint(PaintingContext context, Offset offset) {
    _talk = child!.size;
    _pushed = 0;
    if (below.value == 0) {
      _clip.layer = null;
      return super.paint(context, offset);
    }
    _clip.layer = context.pushClipRect(
      needsCompositing,
      offset,
      Offset.zero & size,
      (context, offset) => super.paint(context, offset + _shift),
      oldLayer: _clip.layer,
    );
  }
}
