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
    this.onUnknownRoute,
    this.navigatorObservers = const [],
    this.builder,
    this.title = '',
    this.theme,
    this.darkTheme,
    this.brightness,
    this.feel,
    this.locale,
    this.localizationsDelegates,
    this.supportedLocales = const [Locale('en', 'US')],
    this.debugShowCheckedModeBanner = true,
    this.shortcuts,
    this.actions,
    this.restorationScopeId,
    this.scrollBehavior = const HyperScrollBehavior(),
  }) : routerConfig = null;

  /// An app whose pages a router chooses.
  const HyperApp.router({
    super.key,
    required RouterConfig<Object> this.routerConfig,
    this.builder,
    this.title = '',
    this.theme,
    this.darkTheme,
    this.brightness,
    this.feel,
    this.locale,
    this.localizationsDelegates,
    this.supportedLocales = const [Locale('en', 'US')],
    this.debugShowCheckedModeBanner = true,
    this.shortcuts,
    this.actions,
    this.restorationScopeId,
    this.scrollBehavior = const HyperScrollBehavior(),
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

  /// The light theme; [HyperThemeData.light] when null.
  final HyperThemeData? theme;

  /// The dark theme; [HyperThemeData.dark] when null.
  final HyperThemeData? darkTheme;

  /// Light or dark; the system's when null.
  final Brightness? brightness;

  /// The look's levers in both themes, in place of their own.
  final HyperFeel? feel;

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

  @override
  void dispose() {
    _heroes.dispose();
    super.dispose();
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

  Widget _host(BuildContext context, Widget? child) {
    final data = _themeIn(context);
    final builder = widget.builder;
    return HyperTheme(
      data: data,
      child: HyperFirstUse(
        child: ColoredBox(
          color: data.colors.page,
          child: HyperLightScope(
            child: HyperToaster(
              child: FocusTraversalGroup(
                policy: _order,
                child: builder == null
                    ? child ?? const SizedBox()
                    : Builder(builder: (context) => builder(context, child)),
              ),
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
    final color = HyperColors.light.accent;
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
          HyperPageRoute<T>(settings: settings, builder: builder),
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
