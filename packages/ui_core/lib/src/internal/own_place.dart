// Whether what scrolls inside another list remembers its place by itself.
import 'package:flutter/widgets.dart';

/// Whether a scroll view at [context] saves its scroll position itself: only if there is a [PageStorageKey] on it or
/// between it and the next scroll view.
bool keepsOwnPlace(BuildContext context) {
  if (context.widget.key is PageStorageKey) return true;
  var keeps = false;
  context.visitAncestorElements((element) {
    keeps = element.widget.key is PageStorageKey;
    return !keeps &&
        element.widget is! Scrollable &&
        element.widget is! PageStorage;
  });
  return keeps;
}

/// A controller for a scroll view that saves its position. If the list has become shorter, it goes to the end without
/// an animation.
class OwnPlaceController extends ScrollController {
  @override
  ScrollPosition createScrollPosition(
    ScrollPhysics physics,
    ScrollContext context,
    ScrollPosition? oldPosition,
  ) => _OwnPlacePosition(
    physics: physics,
    context: context,
    oldPosition: oldPosition,
    debugLabel: debugLabel,
  );
}

class _OwnPlacePosition extends ScrollPositionWithSingleContext {
  _OwnPlacePosition({
    required super.physics,
    required super.context,
    super.oldPosition,
    super.debugLabel,
  });

  @override
  bool applyContentDimensions(double minScrollExtent, double maxScrollExtent) {
    // The first time it is laid out it is at the place it remembers.
    if (!haveDimensions && pixels > maxScrollExtent) {
      correctPixels(maxScrollExtent);
      return false;
    }
    return super.applyContentDimensions(minScrollExtent, maxScrollExtent);
  }
}
