import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// Makes the tap target of small controls larger where a parent cuts it off,
/// such as a low row of pills. It changes neither the layout nor the picture.
///
/// Minimal's controls have a large enough target by themselves; you need this
/// only for your own.
///
/// ```dart
/// MinimalHitTarget(line: 28, child: Row(children: pills))
/// ```
class MinimalHitTarget extends SingleChildRenderObjectWidget {
  /// [child] with a tap target of at least the minimum size.
  const MinimalHitTarget({super.key, this.line, this.inset = 4, super.child});

  /// The height of one line of controls; the height of [child] when null.
  final double? line;

  /// How far inside the nearest edge a tap beside [child] counts.
  final double inset;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderHitTarget(line, inset, RawTapTargets.of(context).sizeOn().height);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderHitTarget)
      ..line = line
      ..inset = inset
      ..floor = RawTapTargets.of(context).sizeOn().height;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('line', line, defaultValue: null))
      ..add(DoubleProperty('inset', inset, defaultValue: 4));
  }
}

class _RenderHitTarget extends RenderProxyBox {
  _RenderHitTarget(this.line, this.inset, this.floor);

  double? line;
  double inset;
  double floor;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (size.contains(position)) {
      return super.hitTest(result, position: position);
    }
    final dx = ((floor - size.width) / 2).clamp(0.0, double.infinity);
    final dy = ((floor - (line ?? size.height)) / 2).clamp(
      0.0,
      double.infinity,
    );
    if (position.dx < -dx ||
        position.dy < -dy ||
        position.dx > size.width + dx ||
        position.dy > size.height + dy) {
      return false;
    }
    double into(double v, double extent) {
      final edge = inset < extent / 2 ? inset : extent / 2;
      return v.clamp(edge, extent - edge);
    }

    return super.hitTest(
      result,
      position: Offset(
        into(position.dx, size.width),
        into(position.dy, size.height),
      ),
    );
  }
}
