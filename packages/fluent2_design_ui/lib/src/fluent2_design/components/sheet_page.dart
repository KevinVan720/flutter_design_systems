// The go_router page a sheet route is: host vocabulary (the package exports
// it from its host library, beside ui_core's host).
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show RawRoutePresentation, RawRoutePresentationScope;

import '../theme.dart';
import 'app.dart' show Fluent2PageRoute;
import 'sheet.dart';

/// A page for a router such as go_router that opens as a sheet over the whole
/// app.
///
/// With [drawer] it is as tall as its content on a phone and a side drawer on
/// the desktop. With [fullScreen] it covers the screen.
///
/// ```dart
/// Fluent2SheetPage<void>(drawer: true, child: const SharePage())
/// ```
class Fluent2SheetPage<T> extends Page<T> {
  /// A sheet with [child].
  const Fluent2SheetPage({
    required this.child,
    this.drawer = false,
    this.fullScreen = false,
    this.back = false,
    super.key,
    super.name,
  });

  /// The content.
  final Widget child;

  /// Whether it is as tall as its content on a phone and a drawer at the end on
  /// the desktop.
  final bool drawer;

  /// Whether it covers the whole screen.
  final bool fullScreen;

  /// Whether it shows a back button instead of a close button.
  final bool back;

  /// Whether the sheet around [context] shows a back button.
  static bool closesBack(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_BackExit>() != null;

  @override
  Route<T> createRoute(BuildContext context) {
    Widget current(BuildContext sheetContext) {
      final page = ModalRoute.of(sheetContext)?.settings;
      final shown = page is Fluent2SheetPage ? page.child : child;
      return back ? _BackExit(child: shown) : shown;
    }

    if (fullScreen) {
      return Fluent2PageRoute<T>(
        settings: this,
        fullscreenDialog: true,
        builder: (sheetContext) => RawRoutePresentationScope(
          presentation: RawRoutePresentation.sheet,
          child: ColoredBox(
            color: sheetContext.fluent2Theme.background,
            child: current(sheetContext),
          ),
        ),
      );
    }
    return Fluent2Sheet.pageRoute<T>(
      context: context,
      settings: this,
      drawer: drawer,
      builder: current,
    );
  }
}

class _BackExit extends InheritedWidget {
  const _BackExit({required super.child});

  @override
  bool updateShouldNotify(_BackExit oldWidget) => false;
}
