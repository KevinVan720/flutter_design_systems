import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'first_use.dart';
import 'page_route.dart';
import 'parts/message.dart';
import 'parts/modal.dart';
import 'parts/page_order.dart';
import 'parts/scroll_behavior.dart';
import 'theme/theme.dart';

/// An app in Ant Design: a [WidgetsApp] with the look's light and dark
/// themes, its pages, its messages and ui_core's words in the reader's
/// language.
///
/// ```dart
/// void main() => runApp(
///   const AntApp(title: 'Stint', home: Today()),
/// );
/// ```
///
/// {@category App}
class AntApp extends StatefulWidget {
  /// An app that opens on [home].
  const AntApp({
    super.key,
    this.navigatorKey,
    this.home,
    this.routes = const {},
    this.initialRoute,
    this.onGenerateRoute,
    this.onGenerateInitialRoutes,
    this.onUnknownRoute,
    this.onNavigationNotification,
    this.navigatorObservers = const [],
    this.builder,
    this.title = '',
    this.onGenerateTitle,
    this.color,
    this.theme,
    this.darkTheme,
    this.brightness,
    this.locale,
    this.localizationsDelegates,
    this.localeListResolutionCallback,
    this.localeResolutionCallback,
    this.supportedLocales = const [Locale('en', 'US')],
    this.showPerformanceOverlay = false,
    this.showSemanticsDebugger = false,
    this.debugShowCheckedModeBanner = true,
    this.shortcuts,
    this.actions,
    this.restorationScopeId,
    this.scrollBehavior = const AntScrollBehavior(),
  }) : routeInformationProvider = null,
       routeInformationParser = null,
       routerDelegate = null,
       backButtonDispatcher = null,
       routerConfig = null;

  /// An app whose pages a router chooses: [routerConfig], or a
  /// [routerDelegate] with what it needs.
  const AntApp.router({
    super.key,
    this.routerConfig,
    this.routeInformationProvider,
    this.routeInformationParser,
    this.routerDelegate,
    this.backButtonDispatcher,
    this.onNavigationNotification,
    this.builder,
    this.title = '',
    this.onGenerateTitle,
    this.color,
    this.theme,
    this.darkTheme,
    this.brightness,
    this.locale,
    this.localizationsDelegates,
    this.localeListResolutionCallback,
    this.localeResolutionCallback,
    this.supportedLocales = const [Locale('en', 'US')],
    this.showPerformanceOverlay = false,
    this.showSemanticsDebugger = false,
    this.debugShowCheckedModeBanner = true,
    this.shortcuts,
    this.actions,
    this.restorationScopeId,
    this.scrollBehavior = const AntScrollBehavior(),
  }) : assert(
         routerConfig != null || routerDelegate != null,
         'a router needs a routerConfig or a routerDelegate',
       ),
       navigatorKey = null,
       home = null,
       routes = const {},
       initialRoute = null,
       onGenerateRoute = null,
       onGenerateInitialRoutes = null,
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

  /// As [WidgetsApp.onGenerateInitialRoutes].
  final InitialRouteListFactory? onGenerateInitialRoutes;

  /// As [WidgetsApp.onUnknownRoute].
  final RouteFactory? onUnknownRoute;

  /// As [WidgetsApp.onNavigationNotification].
  final NotificationListenerCallback<NavigationNotification>?
  onNavigationNotification;

  /// As [WidgetsApp.navigatorObservers].
  final List<NavigatorObserver> navigatorObservers;

  /// As [WidgetsApp.routerConfig].
  final RouterConfig<Object>? routerConfig;

  /// As [WidgetsApp.routeInformationProvider].
  final RouteInformationProvider? routeInformationProvider;

  /// As [WidgetsApp.routeInformationParser].
  final RouteInformationParser<Object>? routeInformationParser;

  /// As [WidgetsApp.routerDelegate].
  final RouterDelegate<Object>? routerDelegate;

  /// As [WidgetsApp.backButtonDispatcher].
  final BackButtonDispatcher? backButtonDispatcher;

  /// Builds what stands round every page, inside the theme.
  final TransitionBuilder? builder;

  /// The app's name, for the system.
  final String title;

  /// The app's name in the reader's language, in place of [title].
  final GenerateAppTitle? onGenerateTitle;

  /// The app's colour for the system; the light page's when null.
  final Color? color;

  /// The light theme; [AntThemeData.light] when null.
  final AntThemeData? theme;

  /// The dark theme; [AntThemeData.dark] when null.
  final AntThemeData? darkTheme;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  /// The language; the system's when null.
  final Locale? locale;

  /// The app's own words, before ui_core's.
  final Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates;

  /// As [WidgetsApp.localeListResolutionCallback].
  final LocaleListResolutionCallback? localeListResolutionCallback;

  /// As [WidgetsApp.localeResolutionCallback].
  final LocaleResolutionCallback? localeResolutionCallback;

  /// The languages the app has.
  final Iterable<Locale> supportedLocales;

  /// As [WidgetsApp.showPerformanceOverlay].
  final bool showPerformanceOverlay;

  /// As [WidgetsApp.showSemanticsDebugger].
  final bool showSemanticsDebugger;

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
  State<AntApp> createState() => _AntAppState();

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

class _AntAppState extends State<AntApp> {
  final HeroController _heroes = HeroController();

  @override
  void dispose() {
    _heroes.dispose();
    super.dispose();
  }

  Widget _host(BuildContext context, Widget? child) {
    final builder = widget.builder;
    return AntHost(
      theme: widget.theme,
      darkTheme: widget.darkTheme,
      brightness: widget.brightness,
      scrollBehavior: widget.scrollBehavior,
      child: builder == null
          ? child ?? const SizedBox()
          : Builder(builder: (context) => builder(context, child)),
    );
  }

  @override
  Widget build(BuildContext context) =>
      HeroControllerScope(controller: _heroes, child: _app());

  Widget _app() {
    final delegates = [
      ...?widget.localizationsDelegates,
      ...RawWidgetsLocalizations.delegates,
    ];
    final color = widget.color ?? const Color(0xFFFFFFFF);
    if (widget.routerConfig != null || widget.routerDelegate != null) {
      return WidgetsApp.router(
        key: GlobalObjectKey(this),
        routerConfig: widget.routerConfig,
        routeInformationProvider: widget.routeInformationProvider,
        routeInformationParser: widget.routeInformationParser,
        routerDelegate: widget.routerDelegate,
        backButtonDispatcher: widget.backButtonDispatcher,
        onNavigationNotification: widget.onNavigationNotification,
        builder: _host,
        title: widget.title,
        onGenerateTitle: widget.onGenerateTitle,
        color: color,
        locale: widget.locale,
        localizationsDelegates: delegates,
        localeListResolutionCallback: widget.localeListResolutionCallback,
        localeResolutionCallback: widget.localeResolutionCallback,
        supportedLocales: widget.supportedLocales,
        showPerformanceOverlay: widget.showPerformanceOverlay,
        showSemanticsDebugger: widget.showSemanticsDebugger,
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
          AntPageRoute<T>(settings: settings, builder: builder),
      home: widget.home,
      routes: widget.routes,
      initialRoute: widget.initialRoute,
      onGenerateRoute: widget.onGenerateRoute,
      onGenerateInitialRoutes: widget.onGenerateInitialRoutes,
      onUnknownRoute: widget.onUnknownRoute,
      onNavigationNotification: widget.onNavigationNotification,
      builder: _host,
      title: widget.title,
      onGenerateTitle: widget.onGenerateTitle,
      color: color,
      locale: widget.locale,
      localizationsDelegates: delegates,
      localeListResolutionCallback: widget.localeListResolutionCallback,
      localeResolutionCallback: widget.localeResolutionCallback,
      supportedLocales: widget.supportedLocales,
      showPerformanceOverlay: widget.showPerformanceOverlay,
      showSemanticsDebugger: widget.showSemanticsDebugger,
      debugShowCheckedModeBanner: widget.debugShowCheckedModeBanner,
      shortcuts: widget.shortcuts,
      actions: widget.actions,
      restorationScopeId: widget.restorationScopeId,
    );
  }
}

/// Gives an app that stands on another app widget all that an [AntApp]
/// gives its pages: the theme, the page's colour, the status bar, the messages,
/// the thin scroll bar, and the keyboard's focus kept in view.
///
/// One goes round every page, in the app's builder:
///
/// ```dart
/// WidgetsApp(
///   color: const Color(0xFFFFFFFF),
///   localizationsDelegates: RawWidgetsLocalizations.delegates,
///   pageRouteBuilder: <T>(settings, builder) =>
///       AntPageRoute<T>(settings: settings, builder: builder),
///   builder: (context, page) => AntHost(child: page!),
///   home: const Today(),
/// )
/// ```
///
/// The parts speak the reader's language when the app has
/// [RawWidgetsLocalizations.delegates] among its own, and English otherwise.
///
/// {@category App}
class AntHost extends StatefulWidget {
  /// Ant Design round [child].
  const AntHost({
    super.key,
    required this.child,
    this.theme,
    this.darkTheme,
    this.brightness,
    this.scrollBehavior = const AntScrollBehavior(),
  });

  /// The app's pages.
  final Widget child;

  /// The light theme; [AntThemeData.light] when null.
  final AntThemeData? theme;

  /// The dark theme; [AntThemeData.dark] when null.
  final AntThemeData? darkTheme;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  /// How the scroll views in it scroll.
  final ScrollBehavior scrollBehavior;

  @override
  State<AntHost> createState() => _AntHostState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      EnumProperty<Brightness>('brightness', brightness, defaultValue: null),
    );
  }
}

class _AntHostState extends State<AntHost> {
  // Tab brings the control it goes to into view, whichever way that is.
  final FocusTraversalPolicy _order = AntTraversalPolicy();

  AntThemeData _themeIn(BuildContext context) {
    final wanted =
        widget.brightness ?? MediaQuery.platformBrightnessOf(context);
    return wanted == Brightness.dark
        ? widget.darkTheme ?? AntThemeData.dark()
        : widget.theme ?? AntThemeData.light();
  }

  @override
  Widget build(BuildContext context) {
    final data = _themeIn(context);
    return ScrollConfiguration(
      behavior: widget.scrollBehavior,
      child: AntTheme(
        data: data,
        // The signs of a phone's status bar stand out from the page.
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle(
            statusBarColor: const Color(0x00000000),
            statusBarBrightness: data.colors.brightness,
            statusBarIconBrightness: data.colors.isDark
                ? Brightness.light
                : Brightness.dark,
          ),
          child: ColoredBox(
            color: data.colors.layout,
            child: RawDrawAhead(
              pieces: antDrawnAhead,
              windowPieces: antDrawnOnWindow,
              child: AntMessenger(
                child: AntPressPlace(
                  child: FocusTraversalGroup(
                    policy: _order,
                    child: widget.child,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
