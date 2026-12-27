import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'light/program.dart';
import 'light/sight.dart';
import 'light/wall.dart';
import 'parts/scroll_behavior.dart';
import 'parts/toast.dart';
import 'theme/colors.dart';
import 'theme/effects.dart';
import 'theme/theme.dart';

/// An app in Backlit: a [WidgetsApp] with the look's light and dark
/// themes, its pages, its toasts and ui_core's words in the reader's
/// language.
///
/// ```dart
/// void main() => runApp(
///   const BacklitApp(title: 'Stint', home: Today()),
/// );
/// ```
///
/// {@category App}
class BacklitApp extends StatefulWidget {
  /// An app that opens on [home].
  const BacklitApp({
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
    this.effects,
    this.locale,
    this.localizationsDelegates,
    this.supportedLocales = const [Locale('en', 'US')],
    this.debugShowCheckedModeBanner = true,
    this.shortcuts,
    this.actions,
    this.restorationScopeId,
    this.scrollBehavior = const BacklitScrollBehavior(),
  }) : routerConfig = null;

  /// An app whose pages a router chooses.
  const BacklitApp.router({
    super.key,
    required RouterConfig<Object> this.routerConfig,
    this.builder,
    this.title = '',
    this.theme,
    this.darkTheme,
    this.brightness,
    this.effects,
    this.locale,
    this.localizationsDelegates,
    this.supportedLocales = const [Locale('en', 'US')],
    this.debugShowCheckedModeBanner = true,
    this.shortcuts,
    this.actions,
    this.restorationScopeId,
    this.scrollBehavior = const BacklitScrollBehavior(),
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

  /// The light theme; [BacklitThemeData.light] when null.
  final BacklitThemeData? theme;

  /// The dark theme; [BacklitThemeData.dark] when null.
  final BacklitThemeData? darkTheme;

  /// Light or dark; the system's when null.
  final Brightness? brightness;

  /// The levers of the light in both themes, in place of their own.
  final BacklitEffects? effects;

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
  State<BacklitApp> createState() => _BacklitAppState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('title', title))
      ..add(
        EnumProperty<Brightness>('brightness', brightness, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<BacklitEffects>(
          'effects',
          effects,
          defaultValue: null,
        ),
      );
  }
}

class _BacklitAppState extends State<BacklitApp> {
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
  void initState() {
    super.initState();
    backlitHoldFirstFrame();
    unawaited(warmUpBacklit());
  }

  @override
  void dispose() {
    _heroes.dispose();
    super.dispose();
  }

  BacklitThemeData _themeIn(BuildContext context) {
    final wanted =
        widget.brightness ?? MediaQuery.platformBrightnessOf(context);
    final data = wanted == Brightness.dark
        ? widget.darkTheme ?? BacklitThemeData.dark()
        : widget.theme ?? BacklitThemeData.light();
    return data.copyWith(effects: widget.effects);
  }

  Widget _host(BuildContext context, Widget? child) {
    final data = _themeIn(context);
    final builder = widget.builder;
    return BacklitTheme(
      data: data,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: _statusBarOver(data.colors.wall),
        child: ColoredBox(
          color: data.colors.wall,
          child: BacklitToaster(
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
    final color = BacklitColors.dark.wall;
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
          BacklitPageRoute<T>(settings: settings, builder: builder),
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

// The phone's status bar over [ground]: light signs over a dark page, dark
// ones over a light page.
SystemUiOverlayStyle _statusBarOver(Color ground) {
  final light = ground.computeLuminance() > .18;
  return SystemUiOverlayStyle(
    statusBarColor: const Color(0x00000000),
    statusBarBrightness: light ? Brightness.light : Brightness.dark,
    statusBarIconBrightness: light ? Brightness.dark : Brightness.light,
  );
}

/// A page of a [BacklitApp]: it slides in from the end of the line over the
/// one before it.
///
/// {@category App}
class BacklitPageRoute<T> extends PageRoute<T> {
  /// A page built by [builder].
  BacklitPageRoute({
    required this.builder,
    super.settings,
    this.maintainState = true,
  });

  /// Builds the page.
  final WidgetBuilder builder;

  @override
  final bool maintainState;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  Duration get transitionDuration => const Duration(milliseconds: 300);

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => BacklitSight(child: builder(context));

  // An iPhone's swipe back from the start edge round it.
  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    const change = _BacklitPageTransitions();
    final builder = RawPlatformScope.of(context) == TargetPlatform.iOS
        ? const SwipeBackPageTransitionsBuilder(change)
        : change;
    return builder.buildTransitions<T>(
      this,
      context,
      animation,
      secondaryAnimation,
      child,
    );
  }
}

class _BacklitPageTransitions extends PageTransitionsBuilder {
  const _BacklitPageTransitions();

  static final Animatable<double> _ease = CurveTween(
    curve: const Cubic(0.2, 0.7, 0.2, 1),
  );

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final page = BacklitWall(isBounded: false, child: child);
    if (rawReduceMotionOf(context)) return page;
    final direction = Directionality.of(context);
    return SlideTransition(
      position: animation
          .drive(_ease)
          .drive(Tween(begin: const Offset(1, 0), end: Offset.zero)),
      textDirection: direction,
      child: SlideTransition(
        position: secondaryAnimation
            .drive(_ease)
            .drive(Tween(begin: Offset.zero, end: const Offset(-0.25, 0))),
        textDirection: direction,
        child: page,
      ),
    );
  }
}
