// Comic's router pages and sheets, the shell's act and the scope its chrome reads: an app's, in the main library. The
// preview (one page alone, as the app stands it) is the example's (preview.dart, design.shell).
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'app.dart' show ComicPageRoute;
import 'chrome.dart';
import 'nav.dart';
import 'parts/sheet_text.dart';
import 'raised.dart' show ComicBottomSheetRoute, ComicDialogRoute;
import 'theme.dart';

/// The main action of an app, such as to add something. [ComicAppShell] shows
/// it in the middle of the bar on a phone and at the end of the top bar on a
/// desktop.
@immutable
class ComicShellAction {
  /// An action with [icon].
  const ComicShellAction({
    required this.icon,
    required this.onPressed,
    this.label,
    this.accent = true,
    this.key,
  });

  /// The icon.
  final IconData icon;

  /// Called when pressed, with a context below the app's navigator or router.
  final void Function(BuildContext context) onPressed;

  /// The label, shown beside the icon on a desktop and read by a screen reader
  /// everywhere.
  final String? label;

  /// Whether the button is filled.
  final bool accent;

  /// The key of the button; null for none.
  final Key? key;
}

/// The name and the destinations of the app, for the bars of all pages below.
/// [ComicAppShell] sets it.
///
/// ```dart
/// ComicChromeScope(brand: const ComicBrand(name: 'The Issue'), nav: const [], active: 0, child: page)
/// ```
class ComicChromeScope extends InheritedWidget {
  /// Creates a [ComicChromeScope].
  const ComicChromeScope({
    super.key,
    required this.brand,
    required this.nav,
    required this.active,
    this.action,
    this.shellDrawn = false,
    required super.child,
  });

  /// The name of the app and its logo.
  final ComicBrand brand;

  /// The destinations, in order.
  final List<ComicNavItem> nav;

  /// The index of the current destination.
  final int active;

  /// The main action of the app.
  final ComicShellAction? action;

  /// Whether the navigation around the page shows the destinations and the
  /// action. The top bar of a page then leaves them out.
  final bool shellDrawn;

  /// The nearest scope, or null when there is none.
  static ComicChromeScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ComicChromeScope>();
  @override
  bool updateShouldNotify(ComicChromeScope old) =>
      old.active != active ||
      old.brand != brand ||
      old.nav != nav ||
      old.action != action ||
      old.shellDrawn != shellDrawn;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicBrand>('brand', brand))
      ..add(IterableProperty<ComicNavItem>('nav', nav))
      ..add(IntProperty('active', active))
      ..add(
        DiagnosticsProperty<ComicShellAction>(
          'action',
          action,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'shellDrawn',
          value: shellDrawn,
          ifTrue: 'drawn by the app shell',
          defaultValue: false,
        ),
      );
  }
}

/// A page for a router, with Comic's transition and, on iOS, swiping back.
/// Return it from a go_router route's `pageBuilder` with `state.pageKey`.
class ComicPage<T> extends Page<T> {
  /// A page with [child].
  const ComicPage({required this.child, super.key, super.name});

  /// The page's content.
  final Widget child;
  @override
  Route<T> createRoute(BuildContext context) {
    return ComicPageRoute<T>(
      settings: this,
      builder: (context) {
        final current = ModalRoute.of(context)?.settings;
        final page = current is ComicPage<T> ? current : this;
        return page.child;
      },
    );
  }
}

/// A page for a router that opens as a sheet: from the bottom on a phone and as
/// a card in the middle on a desktop.
///
/// Give a go_router route's `pageBuilder` one with `state.pageKey`.
class ComicSheetPage<T> extends Page<T> {
  /// A sheet with [child].
  const ComicSheetPage({
    required this.child,
    this.drawer = false,
    this.fullScreen = false,
    super.key,
    super.name,
  });

  /// The content of the sheet.
  final Widget child;

  /// Whether it is as high as its content, instead of most of the screen.
  final bool drawer;

  /// Whether it covers the whole screen.
  final bool fullScreen;
  @override
  Route<T> createRoute(BuildContext context) {
    final t = ComicTheme.of(context);
    // Read as it builds: a window that grows takes the sheet with it.
    double most(BuildContext sheetContext) =>
        MediaQuery.sizeOf(sheetContext).height * .9;
    Widget current(BuildContext sheetContext) {
      final page = ModalRoute.of(sheetContext)?.settings;
      return page is ComicSheetPage ? page.child : child;
    }

    // A sheet on a desktop is a phone-wide panel, so its parts lay out as they do on a phone: one column, phone type.
    Widget card(BuildContext sheetContext) {
      final media = MediaQuery.of(sheetContext);
      final t = ComicTheme.of(sheetContext);
      return MediaQuery(
        data: media.copyWith(
          size: Size(
            media.size.width < 560 ? media.size.width : 560,
            media.size.height,
          ),
        ),
        child: RawRoutePresentationScope(
          presentation: RawRoutePresentation.sheet,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: t.colors.card,
              shape: t.shapes.large.copyWith(
                side: BorderSide(
                  color: t.colors.darkModeLine,
                  width: t.borderWidth(3),
                ),
              ),
            ),
            child: DefaultTextStyle(
              style: comicSheetTextStyle(t),
              child: current(sheetContext),
            ),
          ),
        ),
      );
    }

    if (fullScreen) {
      return ComicPageRoute<T>(
        settings: this,
        fullscreenDialog: true,
        builder: (sheetContext) => RawRoutePresentationScope(
          presentation: RawRoutePresentation.sheet,
          child: current(sheetContext),
        ),
      );
    }
    if (t.desk) {
      return ComicDialogRoute<T>(
        screenColor: t.colors.scrim,
        settings: this,
        barrierDismissible: true,
        barrierLabel: RawWidgetsLocalizations.of(context).closeButtonLabel,
        builder: (sheetContext) => RawAboveKeyboard(
          child: Builder(
            builder: (sheetContext) => Center(
              child: SizedBox(
                width: 560,
                height: drawer ? null : most(sheetContext),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: most(sheetContext)),
                  child: card(sheetContext),
                ),
              ),
            ),
          ),
        ),
      );
    }
    // The route stands the panel above the keyboard.
    return ComicBottomSheetRoute<T>(
      screenColor: t.colors.scrim,
      settings: this,
      builder: (sheetContext, _) => ConstrainedBox(
        constraints: BoxConstraints(maxHeight: most(sheetContext)),
        child: SizedBox(
          height: drawer ? null : most(sheetContext),
          child: card(sheetContext),
        ),
      ),
    );
  }
}
