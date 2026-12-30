// The page sheet as a [Page]: what an app's router raises a sheet with.
// Part of the host layer, exported from the host library, not the main one.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show RawRoutePresentation, RawRoutePresentationScope;

import '../theme.dart';
import 'routes.dart' show FrostedPageRoute;
import 'sheet.dart';

/// A page of a router in a sheet, over the whole app.
///
/// With [drawer] the sheet is only as high as its content, and with
/// [fullScreen] it covers the window. A [FrostedScaffold] in it has the close
/// button, or with [back] a back button.
///
/// ```dart
/// Navigator(pages: [FrostedSheetPage<void>(name: 'goal-new', drawer: true, child: NewGoalPage())], onDidRemovePage: (page) {})
/// ```
class FrostedSheetPage<T> extends Page<T> {
  /// A page in a sheet, with [child].
  const FrostedSheetPage({
    required this.child,
    this.drawer = false,
    this.fullScreen = false,
    this.back = false,
    super.key,
    super.name,
  });

  /// What is on the page, usually a [FrostedScaffold].
  final Widget child;

  /// Whether the sheet is as high as its content.
  final bool drawer;

  /// Whether it covers the whole window.
  final bool fullScreen;

  /// Whether it has a back button instead of a close button.
  final bool back;

  /// Whether the page at [context] is in a sheet with [back].
  static bool closesBack(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_BackExit>() != null;

  @override
  Route<T> createRoute(BuildContext context) {
    // Read off the route's CURRENT page, not this one: when the router updates
    // the page in place (same key, new child: a changed query parameter), the
    // route keeps its object and rebuilds with the new one.
    Widget current(BuildContext sheetContext) {
      final page = ModalRoute.of(sheetContext)?.settings;
      final shown = page is FrostedSheetPage ? page.child : child;
      return back ? _BackExit(child: shown) : shown;
    }

    if (fullScreen) {
      return FrostedPageRoute<T>(
        settings: this,
        fullscreenDialog: true,
        builder: (sheetContext) => RawRoutePresentationScope(
          presentation: RawRoutePresentation.sheet,
          child: ColoredBox(
            color: sheetContext.frostedTheme.colorScheme.background,
            child: current(sheetContext),
          ),
        ),
      );
    }
    return FrostedSheet.pageRoute<T>(
      context: context,
      settings: this,
      drawer: drawer,
      builder: current,
    );
  }
}

/// Marks what is in a sheet with a back button.
class _BackExit extends InheritedWidget {
  const _BackExit({required super.child});

  @override
  bool updateShouldNotify(_BackExit oldWidget) => false;
}
