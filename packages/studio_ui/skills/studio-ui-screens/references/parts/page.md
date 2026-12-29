# Page

## `StudioApp`

The app itself: the look in light and dark mode, page motion, toasts.

`StudioApp(…)`

- `GlobalKey<NavigatorState>? navigatorKey`
- `Widget? home`
- `StudioThemeData? theme`: The theme in light mode; Studio's own (`StudioThemeData.light`) when null.
- `StudioThemeData? darkTheme`: The theme in dark mode; Studio's own (`StudioThemeData.dark`) when null.
- `Brightness? brightness`: Light or dark, whatever the device says; the device's when null.
- `StudioDensity? density`: How tight the controls stand, in light and dark mode alike; each theme's own when null.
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
- `Color? color`: The app's colour in the platform's task switcher; the light theme's indicator when null.
- `Locale? locale`
- `Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates`
- `LocaleListResolutionCallback? localeListResolutionCallback`
- `LocaleResolutionCallback? localeResolutionCallback`
- `Iterable<Locale> supportedLocales = const <Locale>[Locale('en', 'US')]`
- `bool showPerformanceOverlay = false`: Turns on a performance overlay.
- `bool showSemanticsDebugger = false`: Turns on an overlay that shows the accessibility information the framework reports.
- `bool debugShowCheckedModeBanner = true`
- `Map<ShortcutActivator, Intent>? shortcuts`
- `Map<Type, Action<Intent>>? actions`
- `String? restorationScopeId`
- `ScrollBehavior? scrollBehavior`: How the app's scroll views scroll; `StudioScrollBehavior` when null.

`StudioApp.router(…)`: An app whose pages a `Router` gives: `routerConfig`, or `routerDelegate` with the parts that go with it. Also takes `RouteInformationProvider? routeInformationProvider`, `RouteInformationParser<Object>? routeInformationParser`, `RouterDelegate<Object>? routerDelegate`, `BackButtonDispatcher? backButtonDispatcher`, `RouterConfig<Object>? routerConfig`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers`.

## `StudioScreen`

One page: its bar, its scrolling body and its foot on one column.

`StudioScreen(…)`

- `required Widget body`: The page's content.
- `Widget? topBar`: The bar over it, usually a `StudioAppBar`; null on a root that opens on its own head.
- `Widget? footer`: What stands fixed at the foot: the page's one action.
- `bool scroll = true`: Whether the page scrolls; false gives `body` the height left, to scroll itself.
- `bool fullBleed = false`: Whether `body` takes the whole width with no margins of the page's.
- `ScrollController? scrollController`: The page's scroll controller.
- `double maxWidth = 1200`: The page's measure: the widest its column stands on a wide window, the bar's title and actions, the body and the footer's action on it.

## `StudioPageRoute`

Pushes a page.

`StudioPageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the page.
- `RouteSettings? settings`
- `bool fullscreenDialog = false`: Whether this page route is a full-screen dialog.

## `StudioDestination`

One place of the app shell.

`StudioDestination(…)`

- `required Widget icon`: Its glyph.
- `required Widget label`: Its name, sentence case.
- `Widget? selectedIcon`: Its glyph while chosen; `icon` when null.

## `StudioShellAction`

The app's one act beside its places.

`StudioShellAction(…)`

- `required Widget icon`: The glyph it wears: a Widget, usually an `Icon` (Studio's own glyphs are `LucideIcons`), sized and coloured by the key's `IconTheme`.
- `required void Function(BuildContext) onPressed`: What it does, run with a context under the app's navigator.
- `String? label`: Its text, its tooltip and its spoken name; null says "New".
- `bool accent = true`: Whether it is the app's standing invitation: the graphite key, lit.
