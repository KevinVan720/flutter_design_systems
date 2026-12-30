# Page

## `StudioApp`

The app itself: the look in light and dark mode, page motion, toasts.

`StudioApp(…)`

- `GlobalKey<NavigatorState>? navigatorKey`
- `Widget? home`
- `StudioThemeData? theme`: The theme in light mode; null uses `StudioThemeData.light`.
- `StudioThemeData? darkTheme`: The theme in dark mode; null uses `StudioThemeData.dark`.
- `Brightness? brightness`: Whether it is in light or dark mode; null follows the platform.
- `StudioDensity? density`: The density for both themes; null keeps that of each.
- `Map<String, Widget Function(BuildContext)> routes = const <String, WidgetBuilder>{}`
- `String? initialRoute`
- `RouteFactory? onGenerateRoute`
- `InitialRouteListFactory? onGenerateInitialRoutes`
- `RouteFactory? onUnknownRoute`
- `NotificationListenerCallback<NavigationNotification>? onNavigationNotification`
- `List<NavigatorObserver> navigatorObservers = const <NavigatorObserver>[]`
- `TransitionBuilder? builder`: Builds something round all pages, inside `StudioTheme`.
- `String? title`
- `GenerateAppTitle? onGenerateTitle`
- `Color? color`: The app's colour in the platform's app switcher; null uses the light theme's `StudioColors.indicator`.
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
- `ScrollBehavior? scrollBehavior`: How the app's scroll views scroll; null uses `StudioScrollBehavior`.

`StudioApp.router(…)`: An app whose pages come from a `Router`, with a `routerConfig` or a `routerDelegate`. Also takes `RouteInformationProvider? routeInformationProvider`, `RouteInformationParser<Object>? routeInformationParser`, `RouterDelegate<Object>? routerDelegate`, `BackButtonDispatcher? backButtonDispatcher`, `RouterConfig<Object>? routerConfig`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers`.

## `StudioScreen`

One page: its bar, its scrolling body and its foot on one column.

`StudioScreen(…)`

- `required Widget body`: The content of the page.
- `Widget? topBar`: The bar at the top, usually a `StudioAppBar`; null has none.
- `Widget? footer`: What stands fixed at the bottom, usually the page's main action.
- `bool scroll = true`: Whether the page scrolls.
- `bool fullBleed = false`: Whether `body` fills the width, without the margins of the page.
- `ScrollController? scrollController`: The page's scroll controller.
- `double maxWidth = 1200`: The largest width of the content in a wide window.

## `StudioPageRoute`

Pushes a page.

`StudioPageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the page.
- `RouteSettings? settings`: The settings for this route.
- `bool fullscreenDialog = false`: Whether this page route is a full-screen dialog.

## `StudioDestination`

One place of the app shell.

`StudioDestination(…)`

- `required Widget icon`: The icon.
- `required Widget label`: The label.
- `Widget? selectedIcon`: The icon while selected; null uses `icon`.

## `StudioShellAction`

The app's one act beside its places.

`StudioShellAction(…)`

- `required Widget icon`: Its icon, usually an `Icon`, which gets the button's size and colour.
- `required void Function(BuildContext) onPressed`: Called when pressed, with a context below the app's navigator.
- `String? label`: Its name, for the tooltip and a screen reader; null says "New" in the user's language.
- `bool accent = true`: Whether it looks as the main button does.
