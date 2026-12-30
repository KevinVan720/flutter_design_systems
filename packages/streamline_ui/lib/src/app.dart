import 'dart:async';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'material/ink.dart';
import 'material/part.dart';
import 'parts/toast.dart';
import 'theme/effects.dart';
import 'theme/theme.dart';

/// Gives an app Streamline: the theme for the platform's brightness (or
/// [brightness]), the page's enamel, the type and icon defaults, and
/// a toaster.
///
/// [StreamlineApp] puts one round every route; an app on another
/// `WidgetsApp` puts one in its builder.
///
/// {@category Theme}
class StreamlineHost extends StatelessWidget {
  /// Hosts [child] in [theme] in light mode and [darkTheme] in dark mode.
  const StreamlineHost({
    super.key,
    required this.child,
    this.theme,
    this.darkTheme,
    this.brightness,
    this.effects,
  });

  /// The app.
  final Widget child;

  /// The light theme; Streamline's own when null.
  final StreamlineThemeData? theme;

  /// The dark theme; Streamline's own when null.
  final StreamlineThemeData? darkTheme;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  /// The material's strength over the theme's own, when given.
  final StreamlineEffects? effects;

  @override
  Widget build(BuildContext context) {
    final wanted = brightness ?? MediaQuery.platformBrightnessOf(context);
    var data = wanted == Brightness.dark
        ? darkTheme ?? StreamlineThemeData.dark()
        : theme ?? StreamlineThemeData.light();
    final dial = effects;
    if (dial != null) data = data.copyWith(effects: dial);
    final themed = StreamlineTheme(
      data: data,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: _statusBarOver(data.colors.page),
        child: ColoredBox(
          color: data.colors.page,
          child: _InkLoader(
            child: DefaultTextStyle(
              style: data.textTheme.body,
              child: IconTheme(
                // A mark beside words grows with the reader's text, as they do.
                data: IconThemeData(
                  color: data.colors.ink,
                  size: 20,
                  applyTextScaling: true,
                ),
                child: StreamlineToaster(child: child),
              ),
            ),
          ),
        ),
      ),
    );
    // Streamline's floors, unless the app declared its own.
    return RawTapTargets.maybeOf(context) == null
        ? RawTapTargetScope(targets: StreamlineTheme.tapTargets, child: themed)
        : themed;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      EnumProperty<Brightness>('brightness', brightness, defaultValue: null),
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

/// An app in Streamline: a [WidgetsApp] with Streamline's theme, page
/// transitions and localizations.
///
/// ```dart
/// void main() => runApp(
///   StreamlineApp(
///     title: 'Stint',
///     theme: StreamlineThemeData.light(),
///     darkTheme: StreamlineThemeData.dark(),
///     home: const Today(),
///   ),
/// );
/// ```
///
/// {@category Theme}
class StreamlineApp extends StatefulWidget {
  /// An app navigated by routes.
  const StreamlineApp({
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
  }) : routerConfig = null;

  /// An app navigated by [routerConfig].
  const StreamlineApp.router({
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
  }) : navigatorKey = null,
       home = null,
       routes = const {},
       initialRoute = null,
       onGenerateRoute = null,
       onUnknownRoute = null,
       navigatorObservers = const [];

  /// The navigator's key.
  final GlobalKey<NavigatorState>? navigatorKey;

  /// The first route's page.
  final Widget? home;

  /// Named routes.
  final Map<String, WidgetBuilder> routes;

  /// The first route's name.
  final String? initialRoute;

  /// Builds a route not in [routes].
  final RouteFactory? onGenerateRoute;

  /// Builds a route nothing else does.
  final RouteFactory? onUnknownRoute;

  /// The navigator's observers.
  final List<NavigatorObserver> navigatorObservers;

  /// The router, for [StreamlineApp.router].
  final RouterConfig<Object>? routerConfig;

  /// Wraps the navigator, under the host.
  final TransitionBuilder? builder;

  /// The app's name for the platform.
  final String title;

  /// The light theme.
  final StreamlineThemeData? theme;

  /// The dark theme.
  final StreamlineThemeData? darkTheme;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  /// The material's strength over the themes' own.
  final StreamlineEffects? effects;

  /// The locale; the platform's when null.
  final Locale? locale;

  /// The app's localizations, before ui_core's.
  final Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates;

  /// The locales the app speaks.
  final Iterable<Locale> supportedLocales;

  /// Whether the debug banner shows.
  final bool debugShowCheckedModeBanner;

  /// Keyboard shortcuts over the defaults.
  final Map<ShortcutActivator, Intent>? shortcuts;

  /// Actions over the defaults.
  final Map<Type, Action<Intent>>? actions;

  /// The restoration scope's id.
  final String? restorationScopeId;

  @override
  State<StreamlineApp> createState() => _StreamlineAppState();
}

class _StreamlineAppState extends State<StreamlineApp> {
  // Tab brings the control it goes to into view, whichever way that is.
  final FocusTraversalPolicy _order = ReadingOrderTraversalPolicy(
    requestFocusCallback: rawFocusInView,
  );

  List<LocalizationsDelegate<dynamic>> get _delegates => [
    ...?widget.localizationsDelegates,
    ...RawWidgetsLocalizations.delegates,
  ];

  Widget _host(BuildContext context, Widget? child) {
    final builder = widget.builder;
    return StreamlineHost(
      theme: widget.theme,
      darkTheme: widget.darkTheme,
      brightness: widget.brightness,
      effects: widget.effects,
      child: FocusTraversalGroup(
        policy: _order,
        child: builder == null
            ? child ?? const SizedBox()
            : builder(context, child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wanted =
        widget.brightness ?? MediaQuery.platformBrightnessOf(context);
    final data =
        (wanted == Brightness.dark ? widget.darkTheme : widget.theme) ??
        (wanted == Brightness.dark
            ? StreamlineThemeData.dark()
            : StreamlineThemeData.light());
    final color = data.colors.accent;
    final config = widget.routerConfig;
    return config != null
        ? WidgetsApp.router(
            key: GlobalObjectKey(this),
            routerConfig: config,
            builder: _host,
            title: widget.title,
            color: color,
            locale: widget.locale,
            localizationsDelegates: _delegates,
            supportedLocales: widget.supportedLocales,
            debugShowCheckedModeBanner: widget.debugShowCheckedModeBanner,
            shortcuts: widget.shortcuts,
            actions: widget.actions,
            restorationScopeId: widget.restorationScopeId,
          )
        : WidgetsApp(
            key: GlobalObjectKey(this),
            navigatorKey: widget.navigatorKey,
            navigatorObservers: widget.navigatorObservers,
            pageRouteBuilder: <T>(
              RouteSettings settings,
              WidgetBuilder builder,
            ) => StreamlinePageRoute<T>(settings: settings, builder: builder),
            home: widget.home,
            routes: widget.routes,
            initialRoute: widget.initialRoute,
            onGenerateRoute: widget.onGenerateRoute,
            onUnknownRoute: widget.onUnknownRoute,
            builder: _host,
            title: widget.title,
            color: color,
            locale: widget.locale,
            localizationsDelegates: _delegates,
            supportedLocales: widget.supportedLocales,
            debugShowCheckedModeBanner: widget.debugShowCheckedModeBanner,
            shortcuts: widget.shortcuts,
            actions: widget.actions,
            restorationScopeId: widget.restorationScopeId,
          );
  }
}

/// A Streamline page: on its own enamel, it slides in from the end over the
/// page below, which gives way a little toward the start; going back, the
/// reverse. Nothing fades: a steel page slides, it does not dissolve.
/// With Reduce Motion it is simply there.
///
/// {@category Navigation}
class StreamlinePageRoute<T> extends PageRoute<T> with RawPageRouteTimes<T> {
  /// A route showing [builder]'s page.
  StreamlinePageRoute({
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
  bool get opaque => true;

  @override
  Duration get motionDuration => const Duration(milliseconds: 320);

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => RawStatusBarScrollToTop(child: builder(context));

  // An iPhone's swipe back from the start edge round it.
  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    const change = _StreamlinePageTransitions();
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

class _StreamlinePageTransitions extends PageTransitionsBuilder {
  const _StreamlinePageTransitions();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final page = ColoredBox(
      color: StreamlineTheme.of(context).colors.page,
      child: child,
    );
    if (rawReduceMotionOf(context)) return page;
    const ease = Cubic(0.2, 0.7, 0.25, 1);
    final direction = Directionality.of(context);
    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(1, 0),
        end: Offset.zero,
      ).animate(animation.drive(CurveTween(curve: ease))),
      textDirection: direction,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: Offset.zero,
          end: const Offset(-0.25, 0),
        ).animate(secondaryAnimation.drive(CurveTween(curve: ease))),
        textDirection: direction,
        child: page,
      ),
    );
  }
}

/// Loads the program the parts are drawn with; on the web, shows [child] once
/// it is there: a part drawn without it would have the renderer compile
/// programs of its own. The app's first frame waits for it too.
class _InkLoader extends StatefulWidget {
  const _InkLoader({required this.child});

  final Widget child;

  @override
  State<_InkLoader> createState() => _InkLoaderState();
}

class _InkLoaderState extends State<_InkLoader> {
  late bool _ready = InkProgram.isReady;

  // Whether the next frame is the first with the program.
  bool _first = false;

  @override
  void initState() {
    super.initState();
    // Off the web the first frame doesn't wait for it.
    unawaited(_ready ? InkProgram.load() : _load());
  }

  Future<void> _load() async {
    final binding = RendererBinding.instance..deferFirstFrame();
    await InkProgram.load();
    if (mounted) {
      setState(() => _ready = _first = true);
      binding.addPostFrameCallback((_) {
        if (mounted) setState(() => _first = false);
      });
    }
    binding.allowFirstFrame();
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: _first ? const _Drained() : null,
    child: Opacity(
      opacity: _ready ? 1 : 0,
      alwaysIncludeSemantics: true,
      child: widget.child,
    ),
  );
}

/// A dot too faint to see, drained as a part that takes no input is. That
/// takes a program of the renderer's own, so it is compiled for the first
/// frame, not as a date picker opens.
class _Drained extends CustomPainter {
  const _Drained();

  @override
  void paint(Canvas canvas, Size size) {
    const dot = Rect.fromLTWH(0, 0, 1, 1);
    canvas
      ..saveLayer(dot, Paint()..colorFilter = ColorFilter.matrix(unlit(1)))
      ..drawRect(dot, Paint()..color = const Color(0x01000000))
      ..restore();
  }

  @override
  bool shouldRepaint(_Drained old) => false;
}
