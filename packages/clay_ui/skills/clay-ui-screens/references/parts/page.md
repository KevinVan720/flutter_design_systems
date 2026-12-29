# Page

## `ClayApp`

The app itself: theme, dark theme, ground, toasts, page motion.

`ClayApp(…)`

- `GlobalKey<NavigatorState>? navigatorKey`
- `Widget? home`
- `Map<String, Widget Function(BuildContext)> routes = const <String, WidgetBuilder>{}`
- `String? initialRoute`
- `RouteFactory? onGenerateRoute`
- `InitialRouteListFactory? onGenerateInitialRoutes`
- `RouteFactory? onUnknownRoute`
- `NotificationListenerCallback<NavigationNotification>? onNavigationNotification`
- `List<NavigatorObserver> navigatorObservers = const <NavigatorObserver>[]`
- `TransitionBuilder? builder`
- `String? title`
- `GenerateAppTitle? onGenerateTitle`
- `Color? color`: The app's colour in the operating system's task switcher; null, the accent in light mode.
- `ClayThemeData? theme`: The theme in light mode; null, `palette` in light mode.
- `ClayThemeData? darkTheme`: The theme in dark mode; null, `palette` in dark mode.
- `RawNamedPalette? palette`: The palette in light and dark mode where `theme` or `darkTheme` is null: the app's own (built with `RawNamedPalette`); null, Clay's own.
- `Brightness? brightness`: The brightness to draw in; null follows the device.
- `ClayDensity? density`: How tight the controls stand, in light and dark mode; null keeps the theme's own.
- `Locale? locale`
- `Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates`
- `LocaleListResolutionCallback? localeListResolutionCallback`
- `LocaleResolutionCallback? localeResolutionCallback`: Picks the app's locale from the device's first one when `localeListResolutionCallback` is null or gives none, as `WidgetsApp.localeResolutionCallback` does.
- `Iterable<Locale> supportedLocales = const <Locale>[Locale('en', 'US')]`
- `bool showPerformanceOverlay = false`: Whether a performance overlay stands over the app, as `WidgetsApp.showPerformanceOverlay` shows it.
- `bool showSemanticsDebugger = false`: Whether the app shows what the semantics tree reports instead of itself, as `WidgetsApp.showSemanticsDebugger` does.
- `bool debugShowCheckedModeBanner = true`
- `Map<ShortcutActivator, Intent>? shortcuts`
- `Map<Type, Action<Intent>>? actions`
- `String? restorationScopeId`
- `ScrollBehavior? scrollBehavior`: How the app's scroll views scroll; null, `ClayScrollBehavior`: Clay's thin bar on a desktop, the stretch on Android.

`ClayApp.router(…)`: An app on a `Router`: `routerConfig` (a go_router's, say), or `routerDelegate` with `routeInformationParser` and `routeInformationProvider`. Also takes `RouteInformationProvider? routeInformationProvider`, `RouteInformationParser<Object>? routeInformationParser`, `RouterDelegate<Object>? routerDelegate`, `BackButtonDispatcher? backButtonDispatcher`, `RouterConfig<Object>? routerConfig`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers`.

## `ClayScreen`

Every page: its bar, its scrolling body, its footer with the coral key.

`ClayScreen(…)`

- `required Widget body`: The page's content.
- `Widget? topBar`: The bar over it, usually a `ClayTopBar`; null on a root that opens on its own head.
- `Widget? footer`: The page's one action, a coral key.
- `bool scroll = true`: Whether the page scrolls; false gives `body` the height left, to scroll itself.
- `bool fullBleed = false`: Whether `body` takes the whole width with no margins of the page's.
- `ScrollController? scrollController`: The page's scroll controller.
- `double? maxWidth`: The widest the page's own column stands, inside its margins, at the start of the page's column: `ClayMetrics.readingWidth` for a list or a form a reader follows down the page.

## `ClayPageRoute`

Pushes a page.

`ClayPageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the page.
- `RouteSettings? settings`
- `bool fullscreenDialog = false`: Whether this page route is a full-screen dialog.

## `ClayIconTile`

An icon on a small piece of coloured clay.

`ClayIconTile(…)`

- `required Widget child`: The glyph.
- `ClayTint? tint`
- `Color? color`: A colour of its own instead of `tint`.
- `double size = 36`: Its side.

## Its pieces

`ClayTint`: `peach`, `butter`, `mint`, `sky`, `lilac`, `rose`
