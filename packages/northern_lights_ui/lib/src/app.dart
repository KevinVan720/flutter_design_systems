import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'light/program.dart';
import 'light/sight.dart';
import 'parts/scroll_behavior.dart';
import 'parts/toast.dart';
import 'theme/colors.dart';
import 'theme/effects.dart';
import 'theme/theme.dart';

/// An app in Northern Lights: a [WidgetsApp] with the look's light and dark
/// themes, its pages, its toasts and ui_core's words in the reader's
/// language.
///
/// ```dart
/// void main() => runApp(
///   const AuroraApp(title: 'Stint', home: Today()),
/// );
/// ```
///
/// {@category App}
class AuroraApp extends StatefulWidget {
  /// An app that opens on [home].
  const AuroraApp({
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
    this.effects,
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
    this.scrollBehavior = const AuroraScrollBehavior(),
  }) : routeInformationProvider = null,
       routeInformationParser = null,
       routerDelegate = null,
       backButtonDispatcher = null,
       routerConfig = null;

  /// An app whose pages a router chooses: [routerConfig], or a
  /// [routerDelegate] with what it needs.
  const AuroraApp.router({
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
    this.effects,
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
    this.scrollBehavior = const AuroraScrollBehavior(),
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

  /// The app's colour for the system; the dark look's ground when null.
  final Color? color;

  /// The light theme; [AuroraThemeData.light] when null.
  final AuroraThemeData? theme;

  /// The dark theme; [AuroraThemeData.dark] when null.
  final AuroraThemeData? darkTheme;

  /// Light or dark; the system's when null.
  final Brightness? brightness;

  /// The levers of the light in both themes, in place of their own.
  final AuroraEffects? effects;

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
  State<AuroraApp> createState() => _AuroraAppState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('title', title))
      ..add(
        EnumProperty<Brightness>('brightness', brightness, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<AuroraEffects>(
          'effects',
          effects,
          defaultValue: null,
        ),
      );
  }
}

class _AuroraAppState extends State<AuroraApp> {
  final HeroController _heroes = HeroController();

  @override
  void initState() {
    super.initState();
    auroraHoldFirstFrame();
  }

  @override
  void dispose() {
    _heroes.dispose();
    super.dispose();
  }

  Widget _host(BuildContext context, Widget? child) {
    final builder = widget.builder;
    return AuroraHost(
      theme: widget.theme,
      darkTheme: widget.darkTheme,
      brightness: widget.brightness,
      effects: widget.effects,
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
    final color = widget.color ?? AuroraColors.dark.ground;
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
          AuroraPageRoute<T>(settings: settings, builder: builder),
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

/// Gives an app that stands on another app widget all that an [AuroraApp]
/// gives its pages: the theme, the grey ground, the toasts, the thin scroll
/// bar, and the keyboard's focus kept in view.
///
/// One goes round every page, in the app's builder:
///
/// ```dart
/// WidgetsApp(
///   color: const Color(0xFF111111),
///   localizationsDelegates: RawWidgetsLocalizations.delegates,
///   pageRouteBuilder: <T>(settings, builder) =>
///       AuroraPageRoute<T>(settings: settings, builder: builder),
///   builder: (context, page) => AuroraHost(child: page!),
///   home: const Today(),
/// )
/// ```
///
/// The parts speak the reader's language when the app has
/// [RawWidgetsLocalizations.delegates] among its own, and English otherwise.
///
/// {@category App}
class AuroraHost extends StatefulWidget {
  /// Northern Lights round [child].
  const AuroraHost({
    super.key,
    required this.child,
    this.theme,
    this.darkTheme,
    this.brightness,
    this.effects,
    this.scrollBehavior = const AuroraScrollBehavior(),
  });

  /// The app's pages.
  final Widget child;

  /// The light theme; [AuroraThemeData.light] when null.
  final AuroraThemeData? theme;

  /// The dark theme; [AuroraThemeData.dark] when null.
  final AuroraThemeData? darkTheme;

  /// Light or dark; the system's when null.
  final Brightness? brightness;

  /// The levers of the light in both themes, in place of their own.
  final AuroraEffects? effects;

  /// How the scroll views in it scroll.
  final ScrollBehavior scrollBehavior;

  @override
  State<AuroraHost> createState() => _AuroraHostState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        EnumProperty<Brightness>('brightness', brightness, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<AuroraEffects>(
          'effects',
          effects,
          defaultValue: null,
        ),
      );
  }
}

class _AuroraHostState extends State<AuroraHost> {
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
  void initState() {
    super.initState();
    auroraHoldFirstFrame();
    unawaited(warmUpNorthernLights());
  }

  AuroraThemeData _themeIn(BuildContext context) {
    final wanted =
        widget.brightness ?? MediaQuery.platformBrightnessOf(context);
    final data = wanted == Brightness.dark
        ? widget.darkTheme ?? AuroraThemeData.dark()
        : widget.theme ?? AuroraThemeData.light();
    return data.copyWith(effects: widget.effects);
  }

  @override
  Widget build(BuildContext context) {
    final data = _themeIn(context);
    return ScrollConfiguration(
      behavior: widget.scrollBehavior,
      child: AuroraTheme(
        data: data,
        child: ColoredBox(
          color: data.colors.ground,
          child: AuroraToaster(
            child: FocusTraversalGroup(policy: _order, child: widget.child),
          ),
        ),
      ),
    );
  }
}

/// How a page of an [AuroraApp] comes and goes: from the end of the line over
/// the one before it, and a full-screen dialog from below.
///
/// {@category App}
class AuroraPageTransitionsBuilder extends PageTransitionsBuilder {
  /// The look's own way.
  const AuroraPageTransitionsBuilder();

  static final Animatable<double> _ease = CurveTween(
    curve: const Cubic(0.2, 0.7, 0.2, 1),
  );

  @override
  Duration get transitionDuration => const Duration(milliseconds: 300);

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final direction = Directionality.of(context);
    return SlideTransition(
      position: animation
          .drive(_ease)
          .drive(
            Tween(
              begin: route.fullscreenDialog
                  ? const Offset(0, 1)
                  : const Offset(1, 0),
              end: Offset.zero,
            ),
          ),
      textDirection: direction,
      child: SlideTransition(
        position: secondaryAnimation
            .drive(_ease)
            .drive(Tween(begin: Offset.zero, end: const Offset(-0.25, 0))),
        textDirection: direction,
        child: child,
      ),
    );
  }
}

/// A page of an [AuroraApp], opened with [Navigator.push]: it slides in from
/// the end of the line over the one before it, and on iOS a swipe from the
/// screen's edge goes back.
///
/// ```dart
/// Navigator.push(
///   context,
///   AuroraPageRoute<void>(builder: (context) => const TaskPage()),
/// );
/// ```
///
/// {@category App}
class AuroraPageRoute<T> extends RawPageRoute<T> {
  /// A page built by [builder].
  ///
  /// With [fullscreenDialog] it comes from below, and no swipe closes it.
  AuroraPageRoute({
    required WidgetBuilder builder,
    super.settings,
    super.maintainState,
    super.fullscreenDialog,
    super.allowSnapshotting,
    super.requestFocus,
  }) : super(
         builder: (context) => _Ground(child: builder(context)),
         transitionsBuilder: const AuroraPageTransitionsBuilder(),
       );
}

/// A page of an [AuroraApp] in a router's list of pages, which comes and goes
/// as an [AuroraPageRoute] does.
///
/// ```dart
/// Navigator(
///   pages: [
///     const AuroraPage<void>(child: Tasks()),
///     if (open != null) AuroraPage<void>(child: TaskPage(open!)),
///   ],
///   onDidRemovePage: (page) => close(),
/// )
/// ```
///
/// {@category App}
class AuroraPage<T> extends RawPage<T> {
  /// A page that shows [child].
  const AuroraPage({
    required super.child,
    super.maintainState,
    super.fullscreenDialog,
    super.allowSnapshotting,
    super.key,
    super.canPop,
    super.onPopInvoked,
    super.name,
    super.arguments,
    super.restorationId,
  }) : super(transitionsBuilder: const AuroraPageTransitionsBuilder());

  @override
  Widget get child => _Ground(child: super.child);
}

// A page on the ground of the look, still while another covers it.
class _Ground extends StatelessWidget {
  const _Ground({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: AuroraTheme.of(context).colors.ground,
    child: AuroraSight(child: child),
  );
}
