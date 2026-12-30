# Page

## `KeycapApp`

The app itself: theme, dark theme, the case, toasts, page motion.

`KeycapApp(…)`

- `GlobalKey<NavigatorState>? navigatorKey`: The navigator's key, as `WidgetsApp.navigatorKey`.
- `Widget? home`: The first page, as `WidgetsApp.home`.
- `Map<String, Widget Function(BuildContext)> routes = const <String, WidgetBuilder>{}`: The named pages, as `WidgetsApp.routes`: each pushed on a `KeycapPageRoute`.
- `String? initialRoute`: The first route's name, as `WidgetsApp.initialRoute`.
- `RouteFactory? onGenerateRoute`: Builds a route `routes` does not name, as `WidgetsApp.onGenerateRoute`.
- `InitialRouteListFactory? onGenerateInitialRoutes`: The first routes, as `WidgetsApp.onGenerateInitialRoutes`.
- `RouteFactory? onUnknownRoute`: The route for a name nothing else builds, as `WidgetsApp.onUnknownRoute`.
- `NotificationListenerCallback<NavigationNotification>? onNavigationNotification`: Hears the navigator's notifications, as `WidgetsApp.onNavigationNotification`.
- `List<NavigatorObserver> navigatorObservers = const <NavigatorObserver>[]`: The navigator's observers, as `WidgetsApp.navigatorObservers`.
- `TransitionBuilder? builder`: What stands between Keycap and the app's navigator or router (a provider, a banner), as `WidgetsApp.builder`: built under the `KeycapHost`, so it reads the theme.
- `String title = ''`: The app's name to the platform, as `WidgetsApp.title`.
- `GenerateAppTitle? onGenerateTitle`: Builds `title` in the app's language, as `WidgetsApp.onGenerateTitle`.
- `Color? color`: The app's colour to the platform (its task switcher); null is the theme's accent key.
- `KeycapThemeData? theme`: The theme in light mode; null is Keycap's own, classic (`KeycapThemeData.light`).
- `KeycapThemeData? darkTheme`: The theme in dark mode; null is classic's (`KeycapThemeData.dark`).
- `Brightness? brightness`: Light or dark; null follows the platform.
- `KeycapDensity? density`: How tight the controls stand, as `KeycapHost.density`.
- `Locale? locale`: The app's language, as `WidgetsApp.locale`; null follows the device.
- `Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates`: The app's own text, before the ones the app adds itself (ui_core's), as `WidgetsApp.localizationsDelegates`.
- `LocaleListResolutionCallback? localeListResolutionCallback`: Picks the language from the device's list, as `WidgetsApp.localeListResolutionCallback`.
- `LocaleResolutionCallback? localeResolutionCallback`: Picks the language, as `WidgetsApp.localeResolutionCallback`.
- `Iterable<Locale> supportedLocales = const <Locale>[Locale('en', 'US')]`: The languages the app speaks, as `WidgetsApp.supportedLocales`.
- `bool showPerformanceOverlay = false`: Shows the performance overlay, as `WidgetsApp.showPerformanceOverlay`.
- `bool showSemanticsDebugger = false`: Shows the semantics tree, as `WidgetsApp.showSemanticsDebugger`.
- `bool debugShowCheckedModeBanner = true`: Shows the debug banner in a debug build, as `WidgetsApp.debugShowCheckedModeBanner`.
- `Map<ShortcutActivator, Intent>? shortcuts`: The app's key bindings, as `WidgetsApp.shortcuts`.
- `Map<Type, Action<Intent>>? actions`: The app's actions, as `WidgetsApp.actions`.
- `String? restorationScopeId`: The restoration scope's id, as `WidgetsApp.restorationScopeId`.
- `ScrollBehavior? scrollBehavior`: How the app's scroll views scroll (their physics, the devices that drag them, their bar); null, Keycap's own: a fine bar in the theme's ink on a desktop, the page stretching at its end on Android.

`KeycapApp.router(…)`: A Keycap app on a `Router` (`routerConfig`, or `routerDelegate` with its parser and provider), as `WidgetsApp.router` is. Also takes `RouteInformationProvider? routeInformationProvider`, `RouteInformationParser<Object>? routeInformationParser`, `RouterDelegate<Object>? routerDelegate`, `BackButtonDispatcher? backButtonDispatcher`, `RouterConfig<Object>? routerConfig`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers`.

## `KeycapScreen`

Every page: its bar, its scrolling body, its footer.

`KeycapScreen(…)`

- `required Widget body`: The page's content.
- `Widget? topBar`: Its top bar.
- `Widget? footer`: Keys at its foot (a form's Save): on a phone as wide as the page, from 600 wide as wide as they are, at the end of the page's column.
- `bool scroll = true`: Whether the body scrolls.
- `bool fullBleed = false`: Whether the body runs edge to edge, with no margin.
- `double maxWidth = pageWidth`: The widest the body stands.
- `AlignmentGeometry alignment = Alignment.topCenter`: Where the page's column stands in a window wider than it, its top bar's title and keys and its `footer` with it: in the middle by default, `AlignmentDirectional.topStart` at the start.
- `ScrollController? scrollController`: The body's scroll controller.

## `KeycapPageRoute`

Pushes a page.

`KeycapPageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the page.
- `RouteSettings? settings`
- `bool fullscreenDialog = false`: Whether this page route is a full-screen dialog.

## `KeycapLegendKey`

A tall key that leads into a place, with a name and a count.

`KeycapLegendKey(…)`

- `required Widget legend`: The main legend: a `Text`, or any widget laid out as given.
- `required VoidCallback? onPressed`: Called when the key is pressed; null turns it off.
- `Widget? icon`: A glyph before the main legend.
- `Widget? subLegend`: The second legend, at the bottom end.
- `String? semanticLabel`: What a screen reader says; the legends when null.
- `bool modifier = false`: Whether it is moulded as a modifier rather than an alpha.
- `FocusNode? focusNode`: The focus node; null creates one.

## `KeycapWell`

A hollow of your own in the case.

`KeycapWell(…)`

- `Widget? child`: What sits in the well.
- `BorderRadiusGeometry? radius`: The well's corners; the theme's medium step (`KeycapThemeData.shapeScheme`, 12) when null.
- `Color? backgroundColor`: The background's colour; the theme's well when null.
- `Color? borderColor`: A band inside the well's edge (a focused field's), or none.
- `double borderWidth = 2`: The band's width.
- `RawStyleOf? outlineStyle`: The enclosing control's style and states for its outline.
- `EdgeInsetsGeometry padding = EdgeInsets.zero`: The space between the well's edge and `child`.
- `bool clip = true`: Whether `child` is clipped to the well's corners.
- `bool page = false`: Whether it is a page: a large well that is read or written in (a group of rows, a card, a table, a note's text), on `KeycapColors.page`.
