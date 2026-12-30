import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'face/light.dart';
import 'first_use.dart';
import 'page_route.dart';
import 'parts/scroll_behavior.dart';
import 'parts/toast.dart';
import 'theme/colors.dart';
import 'theme/feel.dart';
import 'theme/theme.dart';

/// An app in Hyper: a [WidgetsApp] with the look's light and dark
/// themes, its pages, its toasts and ui_core's words in the reader's
/// language.
///
/// ```dart
/// void main() => runApp(
///   const HyperApp(title: 'Stint', home: Today()),
/// );
/// ```
///
/// {@category App}
class HyperApp extends StatefulWidget {
  /// An app that opens on [home].
  const HyperApp({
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
    this.feel,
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
    this.scrollBehavior = const HyperScrollBehavior(),
  }) : routeInformationProvider = null,
       routeInformationParser = null,
       routerDelegate = null,
       backButtonDispatcher = null,
       routerConfig = null;

  /// An app whose pages a router chooses: [routerConfig], or a
  /// [routerDelegate] with what it needs.
  const HyperApp.router({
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
    this.feel,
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
    this.scrollBehavior = const HyperScrollBehavior(),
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

  /// The app's colour for the system; the look's blue when null.
  final Color? color;

  /// The light theme; [HyperThemeData.light] when null.
  final HyperThemeData? theme;

  /// The dark theme; [HyperThemeData.dark] when null.
  final HyperThemeData? darkTheme;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  /// The look's feel in both themes, in place of their own.
  final HyperFeel? feel;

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
  State<HyperApp> createState() => _HyperAppState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('title', title))
      ..add(
        EnumProperty<Brightness>('brightness', brightness, defaultValue: null),
      )
      ..add(DiagnosticsProperty<HyperFeel>('feel', feel, defaultValue: null));
  }
}

class _HyperAppState extends State<HyperApp> {
  final HeroController _heroes = HeroController();

  @override
  void dispose() {
    _heroes.dispose();
    super.dispose();
  }

  Widget _host(BuildContext context, Widget? child) {
    final builder = widget.builder;
    return HyperHost(
      theme: widget.theme,
      darkTheme: widget.darkTheme,
      brightness: widget.brightness,
      feel: widget.feel,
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
    final color = widget.color ?? HyperColors.light.accent;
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
          HyperPageRoute<T>(settings: settings, builder: builder),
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

/// Gives an app that stands on another app widget all that a [HyperApp] gives
/// its pages: the theme, the page's grey, the toasts, the thin scroll bar, and
/// the keyboard's focus kept in view.
///
/// One goes round every page, in the app's builder:
///
/// ```dart
/// WidgetsApp(
///   color: const Color(0xFFF3F3F3),
///   localizationsDelegates: RawWidgetsLocalizations.delegates,
///   pageRouteBuilder: <T>(settings, builder) =>
///       HyperPageRoute<T>(settings: settings, builder: builder),
///   builder: (context, page) => HyperHost(child: page!),
///   home: const Today(),
/// )
/// ```
///
/// The parts speak the reader's language when the app has
/// [RawWidgetsLocalizations.delegates] among its own, and English otherwise.
///
/// {@category App}
class HyperHost extends StatefulWidget {
  /// HyperOS round [child].
  const HyperHost({
    super.key,
    required this.child,
    this.theme,
    this.darkTheme,
    this.brightness,
    this.feel,
    this.scrollBehavior = const HyperScrollBehavior(),
  });

  /// The app's pages.
  final Widget child;

  /// The light theme; [HyperThemeData.light] when null.
  final HyperThemeData? theme;

  /// The dark theme; [HyperThemeData.dark] when null.
  final HyperThemeData? darkTheme;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  /// The look's feel in both themes, in place of their own.
  final HyperFeel? feel;

  /// How the scroll views in it scroll.
  final ScrollBehavior scrollBehavior;

  @override
  State<HyperHost> createState() => _HyperHostState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        EnumProperty<Brightness>('brightness', brightness, defaultValue: null),
      )
      ..add(DiagnosticsProperty<HyperFeel>('feel', feel, defaultValue: null));
  }
}

class _HyperHostState extends State<HyperHost> {
  final FocusTraversalPolicy _order = ReadingOrderTraversalPolicy(
    requestFocusCallback: _focusInView,
  );

  // Brings the control Tab goes to into view, clear of the bar that floats over
  // the page's foot.
  static void _focusInView(
    FocusNode node, {
    ScrollPositionAlignmentPolicy? alignmentPolicy,
    double? alignment,
    Duration? duration,
    Curve? curve,
  }) {
    rawFocusInView(
      node,
      alignmentPolicy: alignmentPolicy,
      alignment: alignment,
      duration: duration,
      curve: curve,
    );
    final box = node.context?.findRenderObject();
    final scrollable = Scrollable.maybeOf(node.context!, axis: Axis.vertical);
    final view = scrollable?.context.findRenderObject();
    final viewport = RenderAbstractViewport.maybeOf(box);
    if (box == null ||
        viewport == null ||
        view is! RenderBox ||
        !scrollable!.position.hasContentDimensions) {
      return;
    }
    final window = MediaQuery.of(scrollable.context);
    final covered =
        view.localToGlobal(Offset(0, view.size.height)).dy -
        (window.size.height - window.padding.bottom);
    if (window.padding.bottom == 0 || covered <= 0) return;
    double toReveal(double alignment) =>
        viewport.getOffsetToReveal(box, alignment, axis: Axis.vertical).offset;
    final position = scrollable.position;
    final to = math.min(toReveal(1) + covered + 12, toReveal(0) - 12);
    if (position.pixels >= to) return;
    unawaited(
      position.moveTo(
        to.clamp(position.minScrollExtent, position.maxScrollExtent),
        duration: duration,
        curve: curve ?? Curves.ease,
      ),
    );
  }

  HyperThemeData _themeIn(BuildContext context) {
    final wanted =
        widget.brightness ?? MediaQuery.platformBrightnessOf(context);
    final data = wanted == Brightness.dark
        ? widget.darkTheme ?? HyperThemeData.dark()
        : widget.theme ?? HyperThemeData.light();
    final feel = widget.feel;
    return feel == null ? data : data.copyWith(feel: data.feel.merge(feel));
  }

  @override
  Widget build(BuildContext context) {
    final data = _themeIn(context);
    return ScrollConfiguration(
      behavior: widget.scrollBehavior,
      child: HyperTheme(
        data: data,
        child: HyperFirstUse(
          child: RawBackdropScope(
            color: data.colors.page,
            child: HyperLightScope(
              child: HyperToaster(
                child: FocusTraversalGroup(policy: _order, child: widget.child),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
