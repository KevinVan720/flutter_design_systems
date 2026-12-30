/// Lets Tab leave a Flutter app on a web page. Without it, the browser can go
/// to another element of the app and never leave. Inside ui_core; not exported.
library;

import 'package:flutter/foundation.dart';

import 'tab_way_out_none.dart'
    if (dart.library.js_interop) 'tab_way_out_page.dart'
    as page;

/// Lets Tab leave the app.
abstract final class RawTabWayOut {
  /// Whether the app runs in a browser. A test can set it.
  @visibleForTesting
  static bool onWeb = kIsWeb;

  /// Prepares the page. A test can replace it.
  @visibleForTesting
  static void Function() open = page.openTabWayOut;

  static bool _asked = false;

  /// Prepares the page the first time it is called. Does nothing outside a
  /// browser.
  static void ensure() {
    if (_asked || !onWeb) return;
    _asked = true;
    open();
  }

  /// Lets [ensure] prepare the page again, for a test.
  @visibleForTesting
  static void reset() => _asked = false;
}
