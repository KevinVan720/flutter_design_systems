# Page

## `GlossApp`

The app itself: theme, dark theme, porcelain, toasts, page motion.

`GlossApp(…)`

- `GlobalKey<NavigatorState>? navigatorKey`: The navigator's key, as `WidgetsApp.navigatorKey`.
- `Widget? home`: The first page, as `WidgetsApp.home`.
- `Map<String, Widget Function(BuildContext)> routes = const <String, WidgetBuilder>{}`: The named pages, as `WidgetsApp.routes`: each pushed on a `GlossPageRoute`.
- `String? initialRoute`: The first route's name, as `WidgetsApp.initialRoute`.
- `RouteFactory? onGenerateRoute`: Builds a route `routes` does not name, as `WidgetsApp.onGenerateRoute`.
- `InitialRouteListFactory? onGenerateInitialRoutes`: The first routes, as `WidgetsApp.onGenerateInitialRoutes`.
- `RouteFactory? onUnknownRoute`: The route for a name nothing else builds, as `WidgetsApp.onUnknownRoute`.
- `NotificationListenerCallback<NavigationNotification>? onNavigationNotification`: Hears the navigator's notifications, as `WidgetsApp.onNavigationNotification`.
- `List<NavigatorObserver> navigatorObservers = const <NavigatorObserver>[]`: The navigator's observers, as `WidgetsApp.navigatorObservers`.
- `TransitionBuilder? builder`: What stands between Gloss and the app's navigator or router (a provider, a banner), as `WidgetsApp.builder`: built under the `GlossHost`, so it reads the theme.
- `String title = ''`: The app's name to the platform, as `WidgetsApp.title`.
- `GenerateAppTitle? onGenerateTitle`: Builds `title` in the app's language, as `WidgetsApp.onGenerateTitle`.
- `Color? color`: The app's colour to the platform (its task switcher); null is the theme's brand colour.
- `GlossThemeData? theme`: The theme in light mode; null is Gloss's own, jade (`GlossThemeData.light`).
- `GlossThemeData? darkTheme`: The theme in dark mode; null is jade's (`GlossThemeData.dark`).
- `Brightness? brightness`: Pins the appearance; null follows the platform's.
- `GlossDensity? density`: How tight the controls stand, as `GlossHost.density`.
- `Locale? locale`: The app's language, as `WidgetsApp.locale`; null follows the device.
- `Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates`: The app's own words, before the ones the app adds itself (ui_core's), as `WidgetsApp.localizationsDelegates`.
- `LocaleListResolutionCallback? localeListResolutionCallback`: Picks the language from the device's list, as `WidgetsApp.localeListResolutionCallback`.
- `LocaleResolutionCallback? localeResolutionCallback`: Picks the language, as `WidgetsApp.localeResolutionCallback`.
- `Iterable<Locale> supportedLocales = const <Locale>[Locale('en', 'US')]`: The languages the app speaks, as `WidgetsApp.supportedLocales`.
- `bool showPerformanceOverlay = false`: Shows the performance overlay, as `WidgetsApp.showPerformanceOverlay`.
- `bool showSemanticsDebugger = false`: Shows the semantics tree, as `WidgetsApp.showSemanticsDebugger`.
- `bool debugShowCheckedModeBanner = true`: Shows the debug banner in a debug build, as `WidgetsApp.debugShowCheckedModeBanner`.
- `Map<ShortcutActivator, Intent>? shortcuts`: The app's key bindings, as `WidgetsApp.shortcuts`.
- `Map<Type, Action<Intent>>? actions`: The app's actions, as `WidgetsApp.actions`.
- `String? restorationScopeId`: The restoration scope's id, as `WidgetsApp.restorationScopeId`.
- `ScrollBehavior? scrollBehavior`: How the app's scroll views scroll (their physics, the devices that drag them, their bar); null, Gloss's own: a fine bar in the theme's ink on a desktop, the page stretching at its end on Android.

`GlossApp.router(…)`: A Gloss app on a `Router` (`routerConfig`, or `routerDelegate` with its parser and provider), as `WidgetsApp.router` is. Also takes `RouteInformationProvider? routeInformationProvider`, `RouteInformationParser<Object>? routeInformationParser`, `RouterDelegate<Object>? routerDelegate`, `BackButtonDispatcher? backButtonDispatcher`, `RouterConfig<Object>? routerConfig`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers`.

## `GlossScreen`

Every page: its bar, its scrolling body, its footer.

`GlossScreen(…)`

- `required Widget body`: The page's content.
- `Widget? topBar`: The bar over it, usually a `GlossTopBar`; null on a root that opens on its own head.
- `Widget? footer`: What stands fixed at the foot: the page's one action, a gel key.
- `bool scroll = true`: Whether the page scrolls; false gives `body` the height left, to scroll itself.
- `bool fullBleed = false`: Whether `body` takes the whole width with no margins of the page's.
- `ScrollController? scrollController`: The page's scroll controller.

## `GlossPageRoute`

Pushes a page.

`GlossPageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the page.
- `RouteSettings? settings`
- `bool fullscreenDialog = false`: Whether this page route is a full-screen dialog.

## `GlossBrand`

The app's name at the head of its places.

`GlossBrand(name, …)`

- `String name`: The app's name.
- `double? maxTextScale = 1.5`: Largest text scale in this bar.

## `GlossActKey`

The one act of an app, in its GlossAppShell.

`GlossActKey(…)`

- `required Widget icon`: Its glyph: an `Icon` (sized and coloured by the key), an SVG, a painted mark.
- `required String label`: Its text: on the sidebar's key, else its tooltip and name.
- `required VoidCallback? onPressed`: Called when it is pressed; null puts it out of use.
- `bool accent = true`: Whether it is the jade gel (true) or pearl.
