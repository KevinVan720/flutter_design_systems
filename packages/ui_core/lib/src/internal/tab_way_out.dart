/// Tab's way out of a Flutter page, on the web with semantics on.
///
/// At an app's last stop Flutter lets the key go, for the browser to take the
/// focus on: to its own bar, or to what stands round the page. The browser goes
/// on from the element that has the focus. With semantics on that is one of the
/// engine's, in the order a screen reader reads, and Tab's order can differ from
/// it (a column of a page is one group for Tab). Where the last stop isn't the
/// last element, the browser's next is another of the app's own. Tab then went
/// round a part of the page for ever, or to and fro between two rows, and who
/// has only a keyboard couldn't leave it.
///
/// So a Tab that Flutter lets go begins behind the app, and Shift and Tab before
/// it. Elsewhere there is no page and nothing to add. Inside ui_core; not
/// exported.
library;

import 'package:flutter/foundation.dart';

import 'tab_way_out_none.dart'
    if (dart.library.js_interop) 'tab_way_out_page.dart'
    as page;

/// The way out, asked for by each part that shows the keyboard's focus.
abstract final class RawTabWayOut {
  /// Whether the app runs in a browser; a test sets it.
  @visibleForTesting
  static bool onWeb = kIsWeb;

  /// Opens the way in the page; a test swaps it.
  @visibleForTesting
  static void Function() open = page.openTabWayOut;

  static bool _asked = false;

  /// Opens it the first time a part asks; nothing after that, and nothing off
  /// the web.
  static void ensure() {
    if (_asked || !onWeb) return;
    _asked = true;
    open();
  }

  /// Forgets that a part asked, for a test.
  @visibleForTesting
  static void reset() => _asked = false;
}
