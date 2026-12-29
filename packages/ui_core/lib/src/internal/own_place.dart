// Whether what scrolls inside another list remembers its place by itself.
import 'package:flutter/widgets.dart';

/// Whether a scroll view built at [context] keeps its place in the page's
/// [PageStorage]: only where a [PageStorageKey] stands on it, or between it
/// and the list it is in.
///
/// Without one Flutter gives it the place of that list: a carousel in a list
/// with a [PageStorageKey] starts at the slide the list's offset names.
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

/// Scrolls a list that comes back to its own place ([keepsOwnPlace]).
///
/// The list may have got shorter while it was away. Flutter lays it out past its
/// end then and pulls it back; with this it stands at its end at once.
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
