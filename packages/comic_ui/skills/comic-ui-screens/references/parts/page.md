# Page

## `ComicApp`

The app itself: theme, dark theme, paper, toasts, the page's turn.

`ComicApp(…)`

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
- `Color? color`: The app's colour in the operating system's task switcher; null, the act's colour in light mode.
- `ComicThemeData? theme`: The theme in light mode; null, `palette` in light mode.
- `ComicThemeData? darkTheme`: The theme in dark mode; null, `palette` in dark mode.
- `RawNamedPalette? palette`: The palette in light and dark mode where `theme` or `darkTheme` is null: the app's own (built with `RawNamedPalette`); null, Comic's own.
- `Brightness? brightness`: The brightness to draw in; null follows the device.
- `ComicDensity? density`: How tight the controls stand, in light and dark mode; null keeps the theme's own.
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
- `ScrollBehavior? scrollBehavior`: How the app's scroll views scroll; null, `ComicScrollBehavior`: Comic's thin bar on a desktop, the stretch on Android.

`ComicApp.router(…)`: An app on a `Router`: `routerConfig` (a go_router's, say), or `routerDelegate` with `routeInformationParser` and `routeInformationProvider`. Also takes `RouteInformationProvider? routeInformationProvider`, `RouteInformationParser<Object>? routeInformationParser`, `RouterDelegate<Object>? routerDelegate`, `BackButtonDispatcher? backButtonDispatcher`, `RouterConfig<Object>? routerConfig`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers`.

## `ComicScaffold`

Every page: its bar, its scrolling body, its footer.

`ComicScaffold(…)`

- `required Widget body`: The main content of the page or section.
- `Widget? topBar`: Usually `ComicAppBar`: a pushed page's way back and title.
- `Widget? footer`: What stands fixed at a pushed page's foot (the one action): as wide as the page on a phone, from 600 wide as wide as its words, at the end of the page's column.
- `bool scroll = true`: False: `body` takes the height left and scrolls itself.
- `bool fullBleed = false`: `body` takes the page's whole width, with no column and no inset.
- `double maxWidth = readableWidth`: The widest the page's content stands, inside its gutters: on a wide window its column keeps the masthead's start keyline and ends here, and the page's title, its actions and its footer's act end with it.
- `ScrollController? scrollController`: The caller-owned scroll controller.

## `ComicPageRoute`

Pushes a page.

`ComicPageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the page.
- `RouteSettings? settings`
- `bool fullscreenDialog = false`: Whether this page route is a full-screen dialog.

## `ComicNavItem`

A place of the app in its shell.

`ComicNavItem(…)`

- `Widget? labelWidget`: The label as a widget, drawn in its place: a `Text` is lettered as the string is; any other widget is laid out as given.
- `required String label`: The destination's name in the masthead, the rail and the drawer.
- `required String short`: The destination's shorter name under its icon in the tab bar.
- `required Widget icon`: Its icon (an `Icon` or any widget), drawn at the place's glyph size in its colour.
- `Widget? selectedIcon`: Its icon while it is the place shown; null keeps `icon`.
- `VoidCallback? onPressed`
- `String? badge`: The count printed on the destination, or an empty string for a dot; null prints none.
- `String? badgeLabel`: What a screen reader hears for the badge, spoken with the destination.

## Its pieces

`ComicDensity(…)`

- `double horizontal = 0`: The horizontal step, from -4 to 4: each step adds 2 to a control's padding at either side.
- `double vertical = 0`: The vertical step, from -4 to 4: each step adds 4 to a control's height.
