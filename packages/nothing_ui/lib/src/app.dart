import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'first_use.dart';
import 'page_route.dart';
import 'parts/scroll_behavior.dart';
import 'parts/toast.dart';
import 'theme/colors.dart';
import 'theme/theme.dart';

/// An app in Nothing: a [WidgetsApp] with the look's light and dark
/// themes, its pages, its toasts and ui_core's words in the reader's
/// language.
///
/// ```dart
/// void main() => runApp(
///   const NothingApp(title: 'Stint', home: Today()),
/// );
/// ```
///
/// {@category App}
class NothingApp extends StatefulWidget {
  /// An app that opens on [home].
  const NothingApp({
    super.key,
    this.navigatorKey,
    this.home,
    this.routes = const {},
    this.initialRoute,
    this.onGenerateRoute,
    this.onUnknownRoute,
    this.navigatorObservers = const [],
    this.builder,
    this.title = '',
    this.theme,
    this.darkTheme,
    this.brightness,
    this.locale,
    this.localizationsDelegates,
    this.supportedLocales = const [Locale('en', 'US')],
    this.debugShowCheckedModeBanner = true,
    this.shortcuts,
    this.actions,
    this.restorationScopeId,
    this.scrollBehavior = const NothingScrollBehavior(),
  }) : routerConfig = null;

  /// An app whose pages a router chooses.
  const NothingApp.router({
    super.key,
    required RouterConfig<Object> this.routerConfig,
    this.builder,
    this.title = '',
    this.theme,
    this.darkTheme,
    this.brightness,
    this.locale,
    this.localizationsDelegates,
    this.supportedLocales = const [Locale('en', 'US')],
    this.debugShowCheckedModeBanner = true,
    this.shortcuts,
    this.actions,
    this.restorationScopeId,
    this.scrollBehavior = const NothingScrollBehavior(),
  }) : navigatorKey = null,
       home = null,
       routes = const {},
       initialRoute = null,
       onGenerateRoute = null,
       onUnknownRoute = null,
       navigatorObservers = const [];

  /// As [WidgetsApp.navigatorKey].
  final GlobalKey<NavigatorState>? navigatorKey;

  /// The first page.
  final Widget? home;

  /// The pages by name.
  final Map<String, WidgetBuilder> routes;

  /// The name of the first page.
  final String? initialRoute;

  /// As [WidgetsApp.onGenerateRoute].
  final RouteFactory? onGenerateRoute;

  /// As [WidgetsApp.onUnknownRoute].
  final RouteFactory? onUnknownRoute;

  /// As [WidgetsApp.navigatorObservers].
  final List<NavigatorObserver> navigatorObservers;

  /// As [WidgetsApp.routerConfig].
  final RouterConfig<Object>? routerConfig;

  /// Builds what stands round every page, inside the theme.
  final TransitionBuilder? builder;

  /// The app's name, for the system.
  final String title;

  /// The light theme; [NothingThemeData.light] when null.
  final NothingThemeData? theme;

  /// The dark theme; [NothingThemeData.dark] when null.
  final NothingThemeData? darkTheme;

  /// Light or dark; the system's when null.
  final Brightness? brightness;

  /// The language; the system's when null.
  final Locale? locale;

  /// The app's own words, before ui_core's.
  final Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates;

  /// The languages the app has.
  final Iterable<Locale> supportedLocales;

  /// As [WidgetsApp.debugShowCheckedModeBanner].
  final bool debugShowCheckedModeBanner;

  /// As [WidgetsApp.shortcuts].
  final Map<ShortcutActivator, Intent>? shortcuts;

  /// As [WidgetsApp.actions].
  final Map<Type, Action<Intent>>? actions;

  /// As [WidgetsApp.restorationScopeId].
  final String? restorationScopeId;

  /// How the app's scroll views scroll.
  final ScrollBehavior scrollBehavior;

  @override
  State<NothingApp> createState() => _NothingAppState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('title', title))
      ..add(
        EnumProperty<Brightness>('brightness', brightness, defaultValue: null),
      );
  }
}

class _NothingAppState extends State<NothingApp> {
  final HeroController _heroes = HeroController();
  final FocusTraversalPolicy _order = ReadingOrderTraversalPolicy(
    requestFocusCallback: _focusInView,
  );

  // Flutter scrolls only the way the keyboard goes, so Tab would leave the
  // focus out of sight on what a scrolled page holds above its view.
  static void _focusInView(
    FocusNode node, {
    ScrollPositionAlignmentPolicy? alignmentPolicy,
    double? alignment,
    Duration? duration,
    Curve? curve,
  }) {
    FocusTraversalPolicy.defaultTraversalRequestFocusCallback(
      node,
      alignmentPolicy: alignmentPolicy,
      alignment: alignment,
      duration: duration,
      curve: curve,
    );
    final other = switch (alignmentPolicy) {
      ScrollPositionAlignmentPolicy.keepVisibleAtEnd =>
        ScrollPositionAlignmentPolicy.keepVisibleAtStart,
      ScrollPositionAlignmentPolicy.keepVisibleAtStart =>
        ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      _ => null,
    };
    if (other != null) {
      Scrollable.ensureVisible(node.context!, alignmentPolicy: other);
    }
  }

  @override
  void dispose() {
    _heroes.dispose();
    super.dispose();
  }

  NothingThemeData _themeIn(BuildContext context) {
    final wanted =
        widget.brightness ?? MediaQuery.platformBrightnessOf(context);
    return wanted == Brightness.dark
        ? widget.darkTheme ?? NothingThemeData.dark()
        : widget.theme ?? NothingThemeData.light();
  }

  Widget _host(BuildContext context, Widget? child) {
    final data = _themeIn(context);
    final builder = widget.builder;
    return NothingTheme(
      data: data,
      child: ColoredBox(
        color: data.colors.page,
        child: RawDrawAhead(
          pieces: nothingDrawnAhead,
          windowPieces: nothingDrawnAheadOnWindow,
          child: NothingToaster(
            child: FocusTraversalGroup(
              policy: _order,
              child: builder == null
                  ? child ?? const SizedBox()
                  : Builder(builder: (context) => builder(context, child)),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ScrollConfiguration(
    behavior: widget.scrollBehavior,
    child: HeroControllerScope(controller: _heroes, child: _app()),
  );

  Widget _app() {
    final delegates = [
      ...?widget.localizationsDelegates,
      ...RawWidgetsLocalizations.delegates,
    ];
    final color = NothingColors.light.page;
    final config = widget.routerConfig;
    if (config != null) {
      return WidgetsApp.router(
        key: GlobalObjectKey(this),
        routerConfig: config,
        builder: _host,
        title: widget.title,
        color: color,
        locale: widget.locale,
        localizationsDelegates: delegates,
        supportedLocales: widget.supportedLocales,
        debugShowCheckedModeBanner: widget.debugShowCheckedModeBanner,
        shortcuts: widget.shortcuts,
        actions: widget.actions,
        restorationScopeId: widget.restorationScopeId,
      );
    }
    return WidgetsApp(
      key: GlobalObjectKey(this),
      navigatorKey: widget.navigatorKey,
      navigatorObservers: widget.navigatorObservers,
      pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) =>
          NothingPageRoute<T>(settings: settings, builder: builder),
      home: widget.home,
      routes: widget.routes,
      initialRoute: widget.initialRoute,
      onGenerateRoute: widget.onGenerateRoute,
      onUnknownRoute: widget.onUnknownRoute,
      builder: _host,
      title: widget.title,
      color: color,
      locale: widget.locale,
      localizationsDelegates: delegates,
      supportedLocales: widget.supportedLocales,
      debugShowCheckedModeBanner: widget.debugShowCheckedModeBanner,
      shortcuts: widget.shortcuts,
      actions: widget.actions,
      restorationScopeId: widget.restorationScopeId,
    );
  }
}
