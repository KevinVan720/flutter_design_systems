import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Tells snack bars and toasts where the bar at the bottom of a page is, so
/// that they stay above it.
class ComicFooterClear extends InheritedWidget {
  /// [footer] is the bar at the bottom of the page in [child].
  const ComicFooterClear({
    super.key,
    required this.footer,
    required super.child,
  });

  /// The key of the bar.
  final GlobalKey footer;

  /// How far above the bottom of [overlay] something must be so that it doesn't
  /// cover the bars at [context]; 0 without a bar.
  static double of(BuildContext context, OverlayState overlay) {
    final host = overlay.context.findRenderObject();
    if (host is! RenderBox || !host.attached || !host.hasSize) return 0;
    final hostTop = host.localToGlobal(Offset.zero).dy;
    final safe = MediaQuery.maybeViewPaddingOf(overlay.context)?.bottom ?? 0;
    var most = 0.0;
    Element? scope = context
        .getElementForInheritedWidgetOfExactType<ComicFooterClear>();
    while (scope != null) {
      final footer = (scope.widget as ComicFooterClear).footer;
      final box = footer.currentContext?.findRenderObject();
      if (box is RenderBox && box.attached && box.hasSize) {
        final top = box.localToGlobal(Offset.zero).dy - hostTop;
        most = math.max(most, host.size.height - top - safe);
      }
      Element? parent;
      scope.visitAncestorElements((element) {
        parent = element;
        return false;
      });
      scope = parent
          ?.getElementForInheritedWidgetOfExactType<ComicFooterClear>();
    }
    return most;
  }

  @override
  bool updateShouldNotify(ComicFooterClear oldWidget) =>
      oldWidget.footer != footer;
}
