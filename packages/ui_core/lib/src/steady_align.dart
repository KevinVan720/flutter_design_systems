import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Stands [child] where [alignment] puts it as it opens, and keeps its top
/// there while its height changes: a command palette whose list gets shorter
/// as the reader types, its field staying where it was.
///
/// An [Align] moves the whole child to suit each new height. This one places
/// it by the height it opened with. It takes a new place only as the room
/// changes (the window, the on-screen keyboard), and a child that grows takes
/// the room under its top and no more.
///
/// It fills the room it is given, which must have a limit, as a route's page
/// does:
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
  /// Places [child] by [alignment] and keeps its top there.
  const RawSteadyAlign({
    super.key,
    this.alignment = Alignment.center,
    super.child,
  });

  /// Where the child stands in the room, at the height it opens with.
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
