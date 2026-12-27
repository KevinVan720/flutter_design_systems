import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'page.dart' show MovingPageLayer;

/// [child] is a page that moves as a whole over what lies beneath it: the soft edges under its bars go along with it as they are, instead of
/// being drawn anew at each step.
class MovingPage extends SingleChildRenderObjectWidget {
  /// The page is [away] from its place.
  const MovingPage({
    super.key,
    required this.away,
    required Widget super.child,
  });

  /// How far it is from its place now, or null while it rests there. Asked in every frame.
  final Offset? Function(Size size) away;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderMoving(away);

  @override
  void updateRenderObject(BuildContext context, _RenderMoving renderObject) =>
      renderObject.away = away;
}

class _RenderMoving extends RenderProxyBox {
  _RenderMoving(this.away);

  Offset? Function(Size size) away;

  // So that where it is stands on its layer alone, and what is on that stays the same.
  @override
  bool get isRepaintBoundary => true;

  Offset? _away() => away(size);

  @override
  OffsetLayer updateCompositedLayer({
    required covariant MovingPageLayer? oldLayer,
  }) => (oldLayer ?? MovingPageLayer())
    ..size = size
    ..away = _away;
}
