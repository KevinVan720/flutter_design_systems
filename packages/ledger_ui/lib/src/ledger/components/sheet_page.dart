import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show RawRoutePresentation, RawRoutePresentationScope;

import 'app.dart' show LedgerPageRoute;
import 'sheet.dart';

/// A page for a declarative router, such as go_router, that opens as a sheet
/// over the page below.
///
/// ```dart
/// LedgerSheetPage<void>(name: 'goal-new', drawer: true, child: const NewGoalPage())
/// ```
class LedgerSheetPage<T> extends Page<T> {
  /// A sheet showing [child].
  const LedgerSheetPage({
    required this.child,
    this.drawer = false,
    this.confirm = false,
    this.fullScreen = false,
    this.back = false,
    super.key,
    super.name,
  });

  /// What the sheet shows, usually a [LedgerScreen].
  final Widget child;

  /// Whether the sheet is only as high as its content.
  final bool drawer;

  /// Whether the sheet is a question; its dialog is narrower.
  final bool confirm;

  /// Whether it covers the whole window instead.
  final bool fullScreen;

  /// Whether it has a back button in place of a close button.
  final bool back;

  /// Whether the sheet at [context] has a back button.
  static bool closesBack(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_BackExit>() != null;

  @override
  Route<T> createRoute(BuildContext context) {
    // Read off the route's CURRENT page, not this one: when the router updates
    // the page in place (same key, new child: a changed query parameter), the
    // route keeps its object and rebuilds with the new one.
    Widget current(BuildContext sheetContext) {
      final page = ModalRoute.of(sheetContext)?.settings;
      final shown = page is LedgerSheetPage ? page.child : child;
      return back ? _BackExit(child: shown) : shown;
    }

    if (fullScreen) {
      return LedgerPageRoute<T>(
        settings: this,
        fullscreenDialog: true,
        builder: (sheetContext) => RawRoutePresentationScope(
          presentation: RawRoutePresentation.sheet,
          child: current(sheetContext),
        ),
      );
    }
    return LedgerSheet.pageRoute<T>(
      context: context,
      settings: this,
      drawer: drawer,
      confirm: confirm,
      builder: current,
    );
  }
}

/// Marks a sheet with a back button.
class _BackExit extends InheritedWidget {
  const _BackExit({required super.child});

  @override
  bool updateShouldNotify(_BackExit oldWidget) => false;
}
