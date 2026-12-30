/// Shows the right mouse cursor over a slider on the web with semantics on,
/// where an HTML input lies over it. Not exported.
library;

import 'package:flutter/foundation.dart';

import 'range_cursor_none.dart'
    if (dart.library.js_interop) 'range_cursor_page.dart'
    as page;

/// Adds the style for this to the page.
abstract final class RawRangeCursor {
  /// Whether the app runs in a browser; a test can set it.
  @visibleForTesting
  static bool onWeb = kIsWeb;

  /// Adds the style to the page; a test can replace it.
  @visibleForTesting
  static void Function() add = page.addRangeCursorRule;

  static bool _asked = false;

  /// Adds the style the first time it is called. Does nothing outside a
  /// browser.
  static void ensure() {
    if (_asked || !onWeb) return;
    _asked = true;
    add();
  }

  /// Lets [ensure] add the style again, for a test.
  @visibleForTesting
  static void reset() => _asked = false;
}
