/// How a thing comes and goes in Appliance: a legend moves on by one place, and a
/// counter's digits turn over as the flaps of a clock radio.
library;

import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// [child] going in the first half of a change and coming in the second, so that
/// one of two pieces is there to read at a time.
class ApplianceShown extends StatelessWidget {
  /// [child], there as far as [presence].
  const ApplianceShown({
    super.key,
    required this.presence,
    this.covered,
    this.from = 4,
    required this.child,
  });

  /// How far it is there, 0 to 1.
  final Animation<double> presence;

  /// How far a newer piece has come over it, 0 to 1.
  final ValueGetter<double>? covered;

  /// How far below its place it comes from, or goes to.
  final double from;

  /// What comes or goes.
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: presence,
    builder: (context, child) {
      final there = math.min(presence.value, 1 - (covered?.call() ?? 0.0));
      final shown = (there * 2 - 1).clamp(0.0, 1.0);
      return Opacity(
        opacity: shown,
        child: Transform.translate(
          offset: Offset(0, from * (1 - shown)),
          child: child,
        ),
      );
    },
    child: child,
  );
}

/// A digit on the two halves of a flap. The upper half of the old one falls
/// before the new one, then the lower half of the new one before the old.
class ApplianceFlap extends SingleChildRenderObjectWidget {
  /// [child], there as far as [presence].
  const ApplianceFlap({
    super.key,
    required this.presence,
    required this.isAhead,
    required this.covered,
    required Widget super.child,
  });

  /// How far it is there, 0 to 1.
  final Animation<double> presence;

  /// Whether it is the one that comes.
  final bool isAhead;

  /// How far a newer piece has come over it, 0 to 1.
  final ValueGetter<double> covered;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderFlap(presence, isAhead, covered);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderFlap)
        ..presence = presence
        ..isAhead = isAhead
        ..covered = covered;
}

class _RenderFlap extends RenderProxyBox {
  _RenderFlap(this._presence, this._isAhead, this.covered);

  Animation<double> _presence;
  set presence(Animation<double> value) {
    if (value == _presence) return;
    if (attached) _presence.removeListener(markNeedsPaint);
    _presence = value;
    if (attached) _presence.addListener(markNeedsPaint);
    markNeedsPaint();
  }

  bool _isAhead;
  set isAhead(bool value) {
    if (value == _isAhead) return;
    _isAhead = value;
    markNeedsPaint();
  }

  ValueGetter<double> covered;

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
    final turned =
        (_isAhead ? _presence.value : math.max(1 - _presence.value, covered()))
            .clamp(0.0, 1.0);
    if (_isAhead && turned == 1 || !_isAhead && turned == 0) {
      return super.paint(context, offset);
    }
    final half = size.height / 2;
    // The flap falls over the upper half, then over the lower one.
    final upper = math.max(0.0, math.cos(turned * math.pi));
    final lower = math.max(0.0, -math.cos(turned * math.pi));
    // From [top] to [bottom] of the digit, [tall] of its height about the axle.
    void part(double top, double bottom, double tall) {
      if (bottom <= top || tall <= 0) return;
      context.pushTransform(
        needsCompositing,
        offset,
        Matrix4.identity()
          ..translateByDouble(0, half, 0, 1)
          ..scaleByDouble(1, tall, 1, 1)
          ..translateByDouble(0, -half, 0, 1),
        (context, offset) => context.pushClipRect(
          needsCompositing,
          offset,
          Rect.fromLTRB(-size.width, top, size.width * 2, bottom),
          super.paint,
        ),
      );
    }

    if (_isAhead) {
      part(0, half * (1 - upper), 1);
      part(half, size.height, lower);
    } else {
      part(0, half, upper);
      part(half * (1 + lower), size.height, 1);
    }
  }
}
