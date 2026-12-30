# Page

## `BrutalApp`

The app itself: theme, dark theme, paper, toasts, page motion.

`BrutalApp(…)`

- `GlobalKey<NavigatorState>? navigatorKey`
- `Widget? home`
- `Map<String, Widget Function(BuildContext)> routes = const <String, WidgetBuilder>{}`: The pages of the app by their names.
- `String? initialRoute`
- `RouteFactory? onGenerateRoute`
- `InitialRouteListFactory? onGenerateInitialRoutes`
- `RouteFactory? onUnknownRoute`
- `NotificationListenerCallback<NavigationNotification>? onNavigationNotification`
- `List<NavigatorObserver> navigatorObservers = const <NavigatorObserver>[]`
- `TransitionBuilder? builder`: Builds something around all pages, below the theme and the toasts.
- `String? title`
- `GenerateAppTitle? onGenerateTitle`
- `Color? color`: The colour of the app in the list of open apps; null uses the accent colour of light mode.
- `BrutalThemeData? theme`: The theme for light mode; null uses `palette`.
- `BrutalThemeData? darkTheme`: The theme for dark mode; null uses `palette`.
- `RawNamedPalette? palette`: The colours when `theme` or `darkTheme` is null; null uses Brutalism's own.
- `Brightness? brightness`: Light or dark; null follows the device.
- `BrutalDensity? density`: How close the controls are, for both themes; null keeps that of each theme.
- `Locale? locale`
- `Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates`: Your own delegates, which come before Brutalism's.
- `LocaleListResolutionCallback? localeListResolutionCallback`
- `LocaleResolutionCallback? localeResolutionCallback`: Chooses the language from the first one of the device when `localeListResolutionCallback` is null or chooses none, as `WidgetsApp.localeResolutionCallback`.
- `Iterable<Locale> supportedLocales = const <Locale>[Locale('en', 'US')]`: The languages of the app.
- `bool showPerformanceOverlay = false`: Whether Flutter's performance graphs are shown over the app, as with `WidgetsApp.showPerformanceOverlay`.
- `bool showSemanticsDebugger = false`: Whether the app shows what a screen reader gets instead of itself, as with `WidgetsApp.showSemanticsDebugger`.
- `bool debugShowCheckedModeBanner = true`
- `Map<ShortcutActivator, Intent>? shortcuts`
- `Map<Type, Action<Intent>>? actions`
- `String? restorationScopeId`
- `ScrollBehavior? scrollBehavior`: How scroll views look and scroll; null uses `BrutalScrollBehavior`.

`BrutalApp.router(…)`: An app with a `Router`, as from go_router: with a `routerConfig`, or a `routerDelegate` and what belongs to it. Also takes `RouteInformationProvider? routeInformationProvider`, `RouteInformationParser<Object>? routeInformationParser`, `RouterDelegate<Object>? routerDelegate`, `BackButtonDispatcher? backButtonDispatcher`, `RouterConfig<Object>? routerConfig`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers`.

## `BrutalScreen`

Every page: its bar, its scrolling body, its footer with the main act.

`BrutalScreen(…)`

- `required Widget body`: The content.
- `Widget? topBar`: The bar at the top, usually a `BrutalAppBar`; null for none.
- `Widget? footer`: What stays at the bottom below a line, such as the page's main button.
- `bool scroll = true`: Whether the page scrolls.
- `bool fullBleed = false`: Whether `body` goes from side to side without space.
- `ScrollController? scrollController`: The page's scroll controller.

## `BrutalPageRoute`

Pushes a page.

`BrutalPageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the page.
- `RouteSettings? settings`: The settings for this route.
- `bool fullscreenDialog = false`: Whether this page route is a full-screen dialog.

## `BrutalBrand`

The app's name over its places.

`BrutalBrand(name)`

- `String name`: The name.

## `BrutalAppBarAction`

A cell with an icon at the end of a BrutalAppBar.

`BrutalAppBarAction(…)`

- `required Widget icon`: The icon.
- `required String semanticLabel`: The name for a screen reader.
- `required VoidCallback? onPressed`: Called on a tap; null disables the button.

## `BrutalShellAction`

The app's one act beside its places.

`BrutalShellAction(…)`

- `required Widget icon`: The icon.
- `required void Function(BuildContext) onPressed`: Called on a tap, with a context below the navigator of the app.
- `String? tooltip`: What the button does, such as "New book", for its tooltip and a screen reader; null uses `BrutalLocalizations.newActionTooltip`.
- `bool accent = true`: Whether the button has the accent colour; else it is white.
