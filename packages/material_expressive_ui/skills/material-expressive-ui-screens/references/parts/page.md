# Page

## `ExpressiveApp`

The app itself: the look in light and dark mode, page motion, snackbars.

`ExpressiveApp(…)`

- `GlobalKey<NavigatorState>? navigatorKey`: The navigator's key, as `WidgetsApp.navigatorKey`.
- `Widget? home`: The first page, as `WidgetsApp.home`.
- `Map<String, Widget Function(BuildContext)> routes = const <String, WidgetBuilder>{}`: The named pages, as `WidgetsApp.routes`: each pushed on an `ExpressivePageRoute`.
- `String? initialRoute`: The first route's name, as `WidgetsApp.initialRoute`.
- `RouteFactory? onGenerateRoute`: Builds a route `routes` does not name, as `WidgetsApp.onGenerateRoute`.
- `InitialRouteListFactory? onGenerateInitialRoutes`: The first routes, as `WidgetsApp.onGenerateInitialRoutes`.
- `RouteFactory? onUnknownRoute`: Builds a route for a name nothing else built, as `WidgetsApp.onUnknownRoute`.
- `NotificationListenerCallback<NavigationNotification>? onNavigationNotification`: Hears the navigator's notifications, as `WidgetsApp.onNavigationNotification`.
- `List<NavigatorObserver> navigatorObservers = const <NavigatorObserver>[]`: The navigator's observers, as `WidgetsApp.navigatorObservers`.
- `TransitionBuilder? builder`: Wraps the navigator (a scope over the whole app, a state provider, a banner), as `WidgetsApp.builder`: built under the `ExpressiveHost`, so it reads the theme.
- `String title = ''`: The app's name to the platform, as `WidgetsApp.title`.
- `GenerateAppTitle? onGenerateTitle`: Builds `title` in the app's language, as `WidgetsApp.onGenerateTitle`.
- `Color? color`: The app's colour to the platform (its task switcher); null is the light theme's primary.
- `ExpressiveThemeData? theme`: The theme in light mode; null is Baseline's.
- `ExpressiveThemeData? darkTheme`: The theme in dark mode; null is Baseline's.
- `ExpressiveThemeData? highContrastTheme`: The theme in light mode while the platform asks for high contrast, as `ExpressiveHost.highContrastTheme`.
- `ExpressiveThemeData? highContrastDarkTheme`: The theme in dark mode while the platform asks for high contrast, as `ExpressiveHost.highContrastDarkTheme`.
- `Brightness? brightness`: Pins the appearance; null follows the platform's.
- `TargetPlatform? platform`: The platform whose behaviour the app follows, as `ExpressiveHost.platform`; null follows the device's.
- `ExpressiveDensity? density`: How tight the controls stand, as `ExpressiveHost.density`.
- `Locale? locale`: The app's language, as `WidgetsApp.locale`; null follows the device.
- `Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates`: The app's own strings, before the ones the app adds itself (ui_core's, Expressive's and Material's), as `WidgetsApp.localizationsDelegates`.
- `LocaleListResolutionCallback? localeListResolutionCallback`: Picks the language from the device's list, as `WidgetsApp.localeListResolutionCallback`.
- `LocaleResolutionCallback? localeResolutionCallback`: Picks the language, as `WidgetsApp.localeResolutionCallback`.
- `Iterable<Locale> supportedLocales = const <Locale>[Locale('en', 'US')]`: The languages the app speaks, as `WidgetsApp.supportedLocales`.
- `bool showPerformanceOverlay = false`: Shows the performance overlay, as `WidgetsApp.showPerformanceOverlay`.
- `bool showSemanticsDebugger = false`: Shows the semantics tree, as `WidgetsApp.showSemanticsDebugger`.
- `bool debugShowCheckedModeBanner = true`: Shows the debug banner in a debug build, as `WidgetsApp.debugShowCheckedModeBanner`.
- `Map<ShortcutActivator, Intent>? shortcuts`: The app's key bindings, as `WidgetsApp.shortcuts`.
- `Map<Type, Action<Intent>>? actions`: The app's actions, as `WidgetsApp.actions`.
- `String? restorationScopeId`: The restoration scope's id, as `WidgetsApp.restorationScopeId`.
- `ScrollBehavior? scrollBehavior`: How the app's scroll views scroll (their physics, the devices that drag them, their bar and overscroll); null scrolls as Material does, in the theme's colours.

`ExpressiveApp.router(…)`: An Expressive app on a `Router` (`routerConfig`, or `routerDelegate` with its parser and provider), as `WidgetsApp.router` is. Also takes `RouteInformationProvider? routeInformationProvider`, `RouteInformationParser<Object>? routeInformationParser`, `RouterDelegate<Object>? routerDelegate`, `BackButtonDispatcher? backButtonDispatcher`, `RouterConfig<Object>? routerConfig`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers`.

## `ExpressivePageRoute`

Pushes a page.

`ExpressivePageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the page.
- `RouteSettings? settings`
- `bool fullscreenDialog = false`: Whether this page route is a full-screen dialog.

## `ExpressiveNavItem`

One place of the app shell.

`ExpressiveNavItem(icon, label, …)`

- `Widget icon`: The glyph: one of `ExpressiveSymbols`, which fills when selected.
- `Widget label`: The label under (or beside) the glyph.
- `Widget? selectedIcon`: The glyph while selected; null fills `icon` instead.
- `Widget? badge`: A badge on the glyph's top end corner: an `ExpressiveBadge`.
- `bool enabled = true`: Whether the item can be selected.

## `ExpressiveAppBarAction`

One action of an app bar; what has no room goes into its menu.

`ExpressiveAppBarAction(icon, …)`

- `Widget icon`: The glyph: one of `ExpressiveSymbols`.
- `required String label`: What the action is called: the button's label and tooltip, the overflow item's text.
- `required VoidCallback? onPressed`: What a tap does; null disables it.
- `FocusNode? focusNode`: The focus node of its press target; null lets the target keep its own.
- `bool autofocus = false`: Whether it takes focus when first built.

## Its pieces

`ExpressiveDensity(…)`

- `double horizontal = 0`: Horizontal four-pixel steps.
- `double vertical = 0`: Vertical four-pixel steps.
