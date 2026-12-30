import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Whether a part of [box] is visible, and not scrolled away.
bool spectrumInView(RenderBox box) {
  if (!box.attached || !box.hasSize) return false;
  var rect = Offset.zero & box.size;
  RenderObject child = box;
  for (
    RenderObject? parent = box.parent;
    parent != null;
    child = parent, parent = parent.parent
  ) {
    if (parent is RenderView) return rect.overlaps(Offset.zero & parent.size);
    if (!parent.paintsChild(child)) return false;
    final toParent = Matrix4.identity();
    parent.applyPaintTransform(child, toParent);
    rect = MatrixUtils.transformRect(toParent, rect);
    final clip = parent.describeApproximatePaintClip(child);
    if (clip != null) {
      rect = rect.intersect(clip);
      if (rect.isEmpty) return false;
    }
  }
  return true;
}

/// Whether the page around something is the current one. It is false under
/// another page, a dialog or a sheet, where nothing should move.
class SpectrumSight extends StatelessWidget {
  /// Tells [child] whether its page is the current one.
  const SpectrumSight({super.key, required this.child});

  /// The page.
  final Widget child;

  /// Whether the page around [context] is the current one.
  static bool of(BuildContext context) =>
      (context.dependOnInheritedWidgetOfExactType<_Sight>()?.current ?? true) &&
      (ModalRoute.isCurrentOf(context) ?? true);

  @override
  Widget build(BuildContext context) =>
      _Sight(current: of(context), child: child);
}

class _Sight extends InheritedWidget {
  const _Sight({required this.current, required super.child});

  final bool current;

  @override
  bool updateShouldNotify(_Sight old) => old.current != current;
}
