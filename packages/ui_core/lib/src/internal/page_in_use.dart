/// Finds out whether something is open over a page. Inside ui_core; not
/// exported.
library;

import 'package:flutter/widgets.dart';

/// Whether a route of an outer [Navigator] covers the page of [context], such
/// as a dialog of the app over a page in a tab. Call it after a frame; it
/// doesn't rebuild [context].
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
