import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Keeps the lines between the rows of a list in their place while a row is
/// swiped.
class ComicSwipeRuleAnchor extends StatelessWidget {
  /// Keeps the lines in [child] in their place.
  const ComicSwipeRuleAnchor({super.key, required this.child});

  /// The row that is swiped.
  final Widget child;

  /// Whether [context] is in a row that can be swiped.
  static bool on(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_SwipeRuleScope>() != null;

  @override
  Widget build(BuildContext context) =>
      _SwipeRuleBox(child: _SwipeRuleScope(child: child));
}

class _SwipeRuleScope extends InheritedWidget {
  const _SwipeRuleScope({required super.child});

  @override
  bool updateShouldNotify(_SwipeRuleScope oldWidget) => false;
}

class _SwipeRuleBox extends SingleChildRenderObjectWidget {
  const _SwipeRuleBox({required super.child});

  @override
  RenderProxyBox createRenderObject(BuildContext context) => _RenderSwipeRule();
}

class _RenderSwipeRule extends RenderProxyBox {}

/// How far the row around [ruled] is swiped; 0 when it can't be.
double comicSwipeSlideOf(RenderObject ruled) {
  var dx = 0.0;
  RenderObject child = ruled;
  var node = ruled.parent;
  while (node != null && node is! _RenderSwipeRule) {
    if (node is RenderTransform && child is RenderBox) {
      final m = Matrix4.identity();
      node.applyPaintTransform(child, m);
      dx = m.getTranslation().x;
    }
    child = node;
    node = node.parent;
  }
  return node == null ? 0 : dx;
}
