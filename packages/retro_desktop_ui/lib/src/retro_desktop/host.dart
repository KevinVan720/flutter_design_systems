// What an app's router and shell draw Retro Desktop's pages with: its pages and sheets, and the chrome's scope its
// pages read. The preview a gallery shows a page in, the shell's action and a generated app's tabs are the example's
// (preview.dart, design.shell).

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'parts/face.dart';
import 'parts/modal.dart';

import 'package:ui_core/ui_core.dart';

import 'theme.dart';
import 'desk.dart' show RetroDesktopDesk;
import 'behavior.dart';
import 'places.dart';

/// Gives the pages of an app its name, its navigation and its main action. A [RetroDesktopAppShell] adds it by itself.
///
/// ```dart
/// RetroDesktopChromeScope(brand: 'Workspace', nav: const [RetroDesktopNavItem(label: 'Files', short: 'Files', icon: Icon(RetroDesktopGlyphs.folder))], active: 0, child: const Text('Files'))
/// ```
class RetroDesktopChromeScope extends InheritedWidget {
  /// Around [child].
  const RetroDesktopChromeScope({
    super.key,
    required this.brand,
    required this.nav,
    required this.active,
    this.action,
    this.utility = const [],
    this.initials,
    this.shellDrawn = false,
    required super.child,
  });

  /// The app's name.
  final String brand;

  /// The pages of the app's navigation.
  final List<RetroDesktopNavItem> nav;

  /// The open page in [nav].
  final int active;

  /// The main action of the app.
  final RetroDesktopAppAction? action;

  /// Small facts at the end of the menu bar on a phone.
  final List<RetroDesktopUtility> utility;

  /// The initials of the user, at the end of the menu bar on a phone.
  final String? initials;

  /// Whether a [RetroDesktopAppShell] shows the menu bar on a wide window; the pages then don't.
  final bool shellDrawn;

  /// The nearest one, or null.
  static RetroDesktopChromeScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<RetroDesktopChromeScope>();
  @override
  bool updateShouldNotify(RetroDesktopChromeScope old) =>
      old.active != active ||
      old.brand != brand ||
      old.nav != nav ||
      old.action != action ||
      old.utility != utility ||
      old.initials != initials ||
      old.shellDrawn != shellDrawn;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('brand', brand))
      ..add(IterableProperty<RetroDesktopNavItem>('nav', nav))
      ..add(IntProperty('active', active))
      ..add(
        DiagnosticsProperty<RetroDesktopAppAction>(
          'action',
          action,
          defaultValue: null,
        ),
      )
      ..add(IterableProperty<RetroDesktopUtility>('utility', utility))
      ..add(StringProperty('initials', initials, defaultValue: null))
      ..add(
        FlagProperty('shellDrawn', value: shellDrawn, ifTrue: 'shell drawn'),
      );
  }
}

/// A page for a `Navigator` with a list of pages, or for a router.
class RetroDesktopPage<T> extends Page<T> {
  /// A page that shows [child].
  const RetroDesktopPage({super.key, super.name, required this.child});

  /// What it shows.
  final Widget child;
  @override
  Route<T> createRoute(BuildContext context) => _RetroDesktopPageRoute<T>(
    settings: this,
    motion: RetroDesktopMotion.of(context),
    pageBuilder: (context, animation, secondaryAnimation) {
      final page = ModalRoute.of(context)?.settings;
      return RetroDesktopDesk(
        child: page is RetroDesktopPage<T> ? page.child : child,
      );
    },
  );
}

class _RetroDesktopPageRoute<T> extends PageRouteBuilder<T> {
  _RetroDesktopPageRoute({
    required this.motion,
    required super.pageBuilder,
    super.settings,
    super.fullscreenDialog,
  }) : super(
         transitionDuration: motion.travel,
         reverseTransitionDuration: motion.leave,
       );
  final RetroDesktopTimings motion;
  CurvedAnimation? _curve;

  // A screen reader hears the page as a new screen, as on a MaterialPageRoute.
  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => Semantics(
    scopesRoute: true,
    explicitChildNodes: true,
    child: super.buildPage(context, animation, secondaryAnimation),
  );

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => FadeTransition(
    opacity: _curve ??= CurvedAnimation(
      parent: animation,
      curve: motion.travelCurve,
      reverseCurve: motion.leaveCurve,
    ),
    child: child,
  );
  @override
  void dispose() {
    _curve?.dispose();
    super.dispose();
  }
}

/// A sheet for a `Navigator` with a list of pages, or for a router: at the bottom of a phone, and a window in the
/// middle from 1024 wide.
///
/// Its close button comes by itself.
class RetroDesktopSheetPage<T> extends Page<T> {
  /// A sheet that shows [child].
  const RetroDesktopSheetPage({
    required this.child,
    this.drawer = false,
    this.fullScreen = false,
    super.key,
    super.name,
  });

  /// What it shows.
  final Widget child;

  /// Whether it is only as high as its content, and not most of the screen.
  final bool drawer;

  /// Whether it takes the whole screen.
  final bool fullScreen;
  @override
  Route<T> createRoute(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    // Read as it builds: a window that grows takes the sheet with it.
    double most(BuildContext sheetContext) =>
        MediaQuery.heightOf(sheetContext) * .9;
    Widget current(BuildContext sheetContext) {
      final page = ModalRoute.of(sheetContext)?.settings;
      return page is RetroDesktopSheetPage ? page.child : child;
    }

    // A sheet on a desktop is a phone-wide panel, so its parts lay out as they do on a phone: one column, phone type.
    Widget card(BuildContext sheetContext) {
      final media = MediaQuery.of(sheetContext);
      final currentTheme = RetroDesktopTheme.of(sheetContext);
      return MediaQuery(
        data: media.copyWith(
          size: Size(
            media.size.width < 560 ? media.size.width : 560,
            media.size.height,
          ),
        ),
        child: RawRoutePresentationScope(
          presentation: RawRoutePresentation.sheet,
          child: retroDesktopSurface(
            states: const {},
            component: currentTheme.sheetTheme,
            scale: RetroDesktopSurfaceScale.window,
            padding: EdgeInsets.zero,
            child: current(sheetContext),
          ),
        ),
      );
    }

    if (fullScreen) {
      return _RetroDesktopPageRoute<T>(
        settings: this,
        fullscreenDialog: true,
        motion: RetroDesktopMotion.of(context),
        pageBuilder: (sheetContext, _, _) => RawRoutePresentationScope(
          presentation: RawRoutePresentation.sheet,
          child: ColoredBox(
            color: RetroDesktopTheme.of(sheetContext).colors.platinum,
            child: current(sheetContext),
          ),
        ),
      );
    }
    final motion = RetroDesktopMotion.of(context);
    if (t.desk) {
      return _SheetWindowRoute<T>(
        settings: this,
        barrierLabel: RawWidgetsLocalizations.of(context).closeButtonLabel,
        time: motion.raise,
        builder: (sheetContext, _) => RawAboveKeyboard(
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
    // ui_core's sheet keeps the panel above the on-screen keyboard and follows a finger that drags it closed.
    return _SheetFootRoute<T>(
      settings: this,
      barrierLabel: RawWidgetsLocalizations.of(context).closeButtonLabel,
      time: motion.travel,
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

// A sheet page's window on a desk and its panel on a phone take the front from the window under them, on ui_core's
// routes: focus taken and given back, Tab kept inside, Escape and a press outside closing it. Each stands at once while
// the theme's time is zero (the default and Reduce Motion), else moves on ui_core's spring within it. Nothing behind
// is dimmed (the look's stacking law).
class _SheetWindowRoute<T> extends RawModalDialogRoute<T>
    with RetroDesktopModalRoute<T>, RetroDesktopRouteStill<T> {
  _SheetWindowRoute({
    required super.builder,
    required Duration time,
    super.settings,
    super.barrierLabel,
  }) : retroDesktopTime = time,
       super(
         barrierDismissible: true,
         barrierColor: const Color(0x00000000),
         motion: RawMotion.spring(
           dampingRatio: 1,
           stiffness: retroDesktopRouteStiffness(time),
         ),
       );

  @override
  final Duration retroDesktopTime;
}

class _SheetFootRoute<T> extends RawBottomSheetRoute<T>
    with RetroDesktopModalRoute<T>, RetroDesktopRouteStill<T> {
  _SheetFootRoute({
    required super.builder,
    required Duration time,
    super.settings,
    super.barrierLabel,
  }) : retroDesktopTime = time,
       super(
         // Over the navigation bar, as on every phone.
         coversNavigationBar: true,
         barrierColor: const Color(0x00000000),
         motion: RawMotion.spring(
           dampingRatio: 1,
           stiffness: retroDesktopRouteStiffness(time),
         ),
       );

  @override
  final Duration retroDesktopTime;
}
