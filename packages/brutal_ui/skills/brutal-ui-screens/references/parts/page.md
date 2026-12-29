# Page

## `BrutalApp`

The app itself: theme, dark theme, paper, toasts, page motion.

`BrutalApp(…)`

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
- `BrutalThemeData? theme`: The theme in light mode; null, `palette` in light mode.
- `BrutalThemeData? darkTheme`: The theme in dark mode; null, `palette` in dark mode.
- `RawNamedPalette? palette`: The palette in light and dark mode where `theme` or `darkTheme` is null: the app's own (built with `RawNamedPalette`); null, Brutal's own.
- `Brightness? brightness`: The brightness to draw in; null follows the device.
- `BrutalDensity? density`: How tight the controls stand, in light and dark mode; null keeps the theme's own.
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
- `ScrollBehavior? scrollBehavior`: How the app's scroll views scroll; null, `BrutalScrollBehavior`: Brutal's thin bar on a desktop, the stretch on Android.

`BrutalApp.router(…)`: An app on a `Router`: `routerConfig` (a go_router's, say), or `routerDelegate` with `routeInformationParser` and `routeInformationProvider`. Also takes `RouteInformationProvider? routeInformationProvider`, `RouteInformationParser<Object>? routeInformationParser`, `RouterDelegate<Object>? routerDelegate`, `BackButtonDispatcher? backButtonDispatcher`, `RouterConfig<Object>? routerConfig`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers`.

## `BrutalScreen`

Every page: its bar, its scrolling body, its footer with the main act.

`BrutalScreen(…)`

- `required Widget body`: The page's content.
- `Widget? topBar`: The bar over it, usually a `BrutalAppBar`; null on a root that opens on its own head.
- `Widget? footer`: What stands fixed at the foot, on a rule: the page's one action.
- `bool scroll = true`: Whether the page scrolls; false gives `body` the height left, to scroll itself.
- `bool fullBleed = false`: Whether `body` takes the whole width with no margins of the page's.
- `ScrollController? scrollController`: The page's scroll controller.

## `BrutalPageRoute`

Pushes a page.

`BrutalPageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the page.
- `RouteSettings? settings`
- `bool fullscreenDialog = false`: Whether this page route is a full-screen dialog.

## `BrutalBrand`

The app's name over its places.

`BrutalBrand(name)`

- `String name`: The app's name.

## `BrutalAppBarAction`

A cell with an icon at the end of a BrutalAppBar.

`BrutalAppBarAction(…)`

- `required Widget icon`: The glyph, 24 px.
- `required String semanticLabel`: What a screen reader calls it.
- `required VoidCallback? onPressed`: Called when pressed; null disables it.

## `BrutalShellAction`

The app's one act beside its places.

`BrutalShellAction(…)`

- `required Widget icon`: Its glyph, usually an `Icon`.
- `required void Function(BuildContext) onPressed`: Called with a context under the app's navigator when it is pressed.
- `String? tooltip`: What it does ("New book"), shown in its tooltip and said by a screen reader, its only name; null says `BrutalLocalizations.newActionTooltip` ("New").
- `bool accent = true`: Whether it is the app's standing invitation, the signal square; else a white one.
