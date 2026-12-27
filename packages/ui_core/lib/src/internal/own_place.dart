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
