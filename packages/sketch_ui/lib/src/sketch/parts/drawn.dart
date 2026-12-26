// A piece written in, or rubbed out: what is there ends in a slanted, ragged edge, as a pencil going back and forth
// leaves it, and that edge runs along the line.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../pencil.dart';
import '../theme.dart';

/// How far a drawn line may run past its box: the edge leaves that much round a piece.
const double _past = 14;

/// The part of [box] on one side of the pencil's edge, the edge [t] of the way along it (0 to 1) in the reading
/// [direction]: what is written already, or with [ahead] what the pencil has not come to.
Path sketchWrittenPart(
  Rect box,
  double t, {
  required TextDirection direction,
  required double roughness,
  bool ahead = false,
  int seed = 0x7772,
}) {
  final rtl = direction == TextDirection.rtl;
  final random = SketchRandom(seed);
  final top = box.top - _past;
  final height = box.height + 2 * _past;
  final slant = (height * 0.35).clamp(6.0, 26.0);
  final from = -_past, to = box.width + _past + slant;
  final x = from + (to - from) * t;
  Offset at(double along, double y) =>
      Offset(rtl ? box.right - along : box.left + along, top + y);
  final edge = <Offset>[];
  final steps = (height / 5).ceil();
  for (var i = 0; i <= steps; i++) {
    final down = i / steps;
    // One stroke runs out a little further than the next.
    final out = (i.isEven ? 1 : -1) * (1.2 + 2 * random.next()) * roughness;
    edge.add(at(x - slant * down + out, height * down));
  }
  final far = ahead ? to + 2 * _past : from - slant - 2 * _past;
  return Path()..addPolygon([at(far, 0), ...edge, at(far, height)], true);
}

/// [child] written in as [presence] runs from 0 to 1, and rubbed out as it runs back. The tree is the same while it
/// runs and after, so [child] keeps its state.
class SketchDrawn extends StatelessWidget {
  /// A piece written into its own box.
  const SketchDrawn({super.key, required this.presence, required this.child})
    : swap = null;

  /// A piece of a swap: the new one is written over the old one's place behind the edge that rubs the old one out.
  SketchDrawn.swap(RawSwapDetails details, {super.key, required this.child})
    : presence = details.presence,
      swap = details;

  /// How far it is there.
  final Animation<double> presence;

  /// The swap it changes places in.
  final RawSwapDetails? swap;

  /// What is drawn.
  final Widget child;

  @override
  Widget build(BuildContext context) => _Written(
    presence: presence,
    swap: swap,
    direction: Directionality.of(context),
    roughness: SketchTheme.of(context).effects.line,
    child: child,
  );
}

class _Written extends SingleChildRenderObjectWidget {
  const _Written({
    required this.presence,
    required this.swap,
    required this.direction,
    required this.roughness,
    super.child,
  });

  final Animation<double> presence;
  final RawSwapDetails? swap;
  final TextDirection direction;
  final double roughness;

  @override
  _RenderWritten createRenderObject(BuildContext context) =>
      _RenderWritten(presence, swap, direction, roughness);

  @override
  void updateRenderObject(BuildContext context, _RenderWritten renderObject) =>
      renderObject
        ..presence = presence
        ..swap = swap
        ..direction = direction
        ..roughness = roughness;
}

class _RenderWritten extends RenderProxyBox {
  _RenderWritten(this._presence, this._swap, this._direction, this._roughness);

  Animation<double> _presence;
  set presence(Animation<double> value) {
    if (identical(value, _presence)) return;
    if (attached) _presence.removeListener(markNeedsPaint);
    _presence = value;
    if (attached) _presence.addListener(markNeedsPaint);
    markNeedsPaint();
  }

  RawSwapDetails? _swap;
  set swap(RawSwapDetails? value) {
    if (identical(value, _swap)) return;
    _swap = value;
    markNeedsPaint();
  }

  TextDirection _direction;
  set direction(TextDirection value) {
    if (value == _direction) return;
    _direction = value;
    markNeedsPaint();
  }

  double _roughness;
  set roughness(double value) {
    if (value == _roughness) return;
    _roughness = value;
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _presence.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _presence.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final swap = _swap;
    // The old piece stands until the pencil comes over it.
    final ahead = swap != null && !swap.isAhead;
    final t = (ahead ? swap.covered : _presence.value).clamp(0.0, 1.0);
    if (ahead ? t <= 0 : t >= 1) {
      layer = null;
      return super.paint(context, offset);
    }
    if (ahead ? t >= 1 : t <= 0) {
      layer = null;
      return;
    }
    final along = swap == null || swap.room.width <= 0
        ? size.width
        : swap.room.width;
    final box = Rect.fromLTWH(
      _direction == TextDirection.rtl ? size.width - along : 0,
      0,
      along,
      size.height,
    );
    layer = context.pushClipPath(
      needsCompositing,
      offset,
      box.inflate(3 * _past),
      sketchWrittenPart(
        box,
        t,
        direction: _direction,
        roughness: _roughness,
        ahead: ahead,
      ),
      super.paint,
      oldLayer: layer as ClipPathLayer?,
    );
  }
}
