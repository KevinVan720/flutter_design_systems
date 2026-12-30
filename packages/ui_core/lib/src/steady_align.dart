import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Aligns [child] as an [Align] does, but keeps its top in place when its
/// height changes, such as for a list that gets shorter while the user types.
///
/// It needs a limited width and height.
///
/// ```dart
/// RawAboveKeyboard(
///   child: SafeArea(
///     child: RawSteadyAlign(alignment: Alignment(0, -0.6), child: SizedBox()),
///   ),
/// )
/// ```
///
/// {@category Overlays & routes}
class RawSteadyAlign extends SingleChildRenderObjectWidget {
  /// Aligns [child] by its first height.
  const RawSteadyAlign({
    super.key,
    this.alignment = Alignment.center,
    super.child,
  });

  /// Where the child is, with the height it has at first.
  final AlignmentGeometry alignment;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderSteadyAlign(
    alignment: alignment,
    textDirection: Directionality.maybeOf(context),
  );

  @override
  void updateRenderObject(
    BuildContext context,
    covariant RenderAligningShiftedBox renderObject,
  ) {
    renderObject
      ..alignment = alignment
      ..textDirection = Directionality.maybeOf(context);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<AlignmentGeometry>('alignment', alignment),
    );
  }
}

class _RenderSteadyAlign extends RenderAligningShiftedBox {
  _RenderSteadyAlign({required super.alignment, required super.textDirection});

  // The room the child was last placed in, its height then, and the height
  // its place is reckoned by.
  Size? _room;
  double _height = 0;
  double _whole = 0;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.biggest;

  double _topOf(double height) => resolvedAlignment
      .alongOffset(Offset(0, size.height - math.min(height, size.height)))
      .dy;

  @override
  void performLayout() {
    assert(
      constraints.hasBoundedWidth && constraints.hasBoundedHeight,
      'A RawSteadyAlign fills the room it is given, so that must have a limit.',
    );
    size = constraints.biggest;
    final child = this.child;
    if (child == null) return;
    final loose = constraints.loosen();
    if (size == _room) {
      child.layout(
        loose.copyWith(maxHeight: size.height - _topOf(_whole)),
        parentUsesSize: true,
      );
    } else {
      child.layout(loose, parentUsesSize: true);
      final height = child.size.height;
      // One that had got shorter, or that the room now squeezes, keeps the
      // place of the height it had whole.
      final whole = _height >= _whole && height < size.height;
      _whole = whole ? height : math.max(_whole, height);
      _room = size;
    }
    _height = child.size.height;
    final childParentData = child.parentData! as BoxParentData;
    childParentData.offset = Offset(
      resolvedAlignment
          .alongOffset(Offset(size.width - child.size.width, 0))
          .dx,
      _topOf(_whole),
    );
  }
}
