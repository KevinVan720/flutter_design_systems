/// The page transitions for the `ThemeData` of an app.
library;

import 'package:flutter/foundation.dart' show TargetPlatform;
import 'package:flutter/widgets.dart' show PageTransitionsBuilder;
import 'package:ui_core/ui_core.dart' show SwipeBackPageTransitionsBuilder;

import '../internal/flutter/cupertino_page_transition.dart'
    show CupertinoSlidePageTransitionsBuilder;
import '../internal/flutter/predictive_back.dart'
    show SharedElementPredictiveBackBuilder;
import 'page.dart' show ExpressivePage, ExpressivePageTransitionsBuilder;

/// The page transition for each platform, for an app that uses `MaterialApp`:
/// `PageTransitionsTheme(builders: expressivePageTransitions)`.
///
/// An `ExpressiveApp` and an [ExpressivePage] have them already. On iOS,
/// swiping back from the edge works.
///
/// ```dart
/// MaterialApp(
///   theme: ThemeData(
///     pageTransitionsTheme: const PageTransitionsTheme(
///       builders: expressivePageTransitions,
///     ),
///   ),
///   builder: (context, child) => ExpressiveTheme(
///     data: ExpressiveThemeData.baseline(),
///     child: child!,
///   ),
/// )
/// ```
const Map<TargetPlatform, PageTransitionsBuilder> expressivePageTransitions =
    <TargetPlatform, PageTransitionsBuilder>{
      TargetPlatform.android: SharedElementPredictiveBackBuilder(
        ExpressivePageTransitionsBuilder(),
      ),
      TargetPlatform.iOS: SwipeBackPageTransitionsBuilder(
        CupertinoSlidePageTransitionsBuilder(),
      ),
      TargetPlatform.macOS: ExpressivePageTransitionsBuilder(),
      TargetPlatform.windows: ExpressivePageTransitionsBuilder(),
      TargetPlatform.linux: ExpressivePageTransitionsBuilder(),
      TargetPlatform.fuchsia: ExpressivePageTransitionsBuilder(),
    };
