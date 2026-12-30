/// Pages for a router that open as a sheet or as a dialog over the whole
/// screen.
library;

import 'package:flutter/widgets.dart';

import '../component_themes.dart';
import '../theme.dart';
import 'sheet.dart' show expressiveSheetPageRoute;

/// A page for a router that opens as a sheet from the bottom, or with [drawer]
/// as a dialog over the whole screen.
///
/// Give its route the root navigator as `parentNavigatorKey`, so that it covers
/// the bar at the bottom too.
class ExpressiveSheetPage<T> extends Page<T> {
  /// A page with [child].
  const ExpressiveSheetPage({
    required this.child,
    this.drawer = false,
    this.skipPartiallyExpanded = false,
    this.theme,
    this.themeListenable,
    this.style,
    super.key,
    super.name,
    super.arguments,
    super.restorationId,
  });

  /// The style of the sheet, over [ExpressiveThemeData.bottomSheetTheme].
  final ExpressiveComponentThemeData? style;

  /// The content, usually an `ExpressiveScaffold`.
  final Widget child;

  /// The theme of the whole sheet, such as one with the colours of a picture;
  /// when null, that of the app.
  ///
  /// With [drawer] it isn't used.
  final ExpressiveThemeData Function(BuildContext context)? theme;

  /// Calls [theme] again when it changes.
  final Listenable? themeListenable;

  /// Whether it is a dialog over the whole screen and not a sheet.
  final bool drawer;

  /// Whether the sheet can't be half open.
  final bool skipPartiallyExpanded;

  @override
  Route<T> createRoute(BuildContext context) => expressiveSheetPageRoute<T>(
    context,
    this,
    drawer: drawer,
    skipPartiallyExpanded: skipPartiallyExpanded,
  );
}

/// A page for a router that opens as a dialog over the whole screen, for a task
/// that is finished or cancelled.
class ExpressiveFullScreenDialogPage<T> extends ExpressiveSheetPage<T> {
  /// A page with [child].
  const ExpressiveFullScreenDialogPage({
    required super.child,
    super.key,
    super.name,
    super.arguments,
    super.restorationId,
  }) : super(drawer: true);
}
