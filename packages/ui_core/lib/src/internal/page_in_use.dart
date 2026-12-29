/// Whether something has opened over the pages round a page, for what goes as
/// that happens. Inside ui_core; not exported.
library;

import 'package:flutter/widgets.dart';

/// Whether a route stands over a page that the `Navigator` round [context] is
/// in, or over one further out: a dialog on the app's own navigator, over the
/// page of a tab with a navigator to itself. The page [context] is on stays the
/// current one of its navigator then, and `ModalRoute` tells it nothing.
///
/// Nothing is listened to: ask after a frame.
bool isCoveredOutside(BuildContext context) {
  var inner = Navigator.maybeOf(context);
  while (inner != null) {
    final outer = inner.context.findAncestorStateOfType<NavigatorState>();
    if (outer == null) return false;
    Route<dynamic>? front;
    // The first one asked about is the one in front; none is popped.
    outer.popUntil((route) {
      front = route;
      return true;
    });
    if (front case final route? when !_holds(route, inner.context, outer)) {
      return true;
    }
    inner = outer;
  }
  return false;
}

// Whether [context], somewhere in [navigator], is on the page of [route].
bool _holds(
  Route<dynamic> route,
  BuildContext context,
  NavigatorState navigator,
) {
  final page = route is ModalRoute ? route.subtreeContext : null;
  if (page == null) return false;
  var found = false;
  context.visitAncestorElements((element) {
    found = identical(element, page);
    return !found && !identical(element, navigator.context);
  });
  return found;
}
