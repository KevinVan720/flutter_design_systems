# Page

## `CarbonApp`

The app itself: light and dark theme, toasts, page transitions.

`CarbonApp(…)`

- `GlobalKey<NavigatorState>? navigatorKey`
- `Widget? home`
- `CarbonThemeData? theme`: The theme in light mode; `CarbonThemeData.light` when null.
- `CarbonThemeData? darkTheme`: The theme in dark mode; `CarbonThemeData.dark` when null.
- `Brightness? brightness`: Light or dark; null follows the platform.
- `Map<String, Widget Function(BuildContext)> routes = const <String, WidgetBuilder>{}`
- `String? initialRoute`
- `RouteFactory? onGenerateRoute`
- `InitialRouteListFactory? onGenerateInitialRoutes`
- `RouteFactory? onUnknownRoute`
- `NotificationListenerCallback<NavigationNotification>? onNavigationNotification`
- `List<NavigatorObserver> navigatorObservers = const <NavigatorObserver>[]`
- `TransitionBuilder? builder`: Wraps all pages, below the theme.
- `String? title`
- `GenerateAppTitle? onGenerateTitle`
- `Color? color`: The app's colour in the list of open apps; the light theme's `CarbonColors.interactive` when null.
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
- `ScrollBehavior? scrollBehavior`: How scroll views behave; `CarbonScrollBehavior` when null.

`CarbonApp.router(…)`: An app with a `Router`, such as go_router. Also takes `RouteInformationProvider? routeInformationProvider`, `RouteInformationParser<Object>? routeInformationParser`, `RouterDelegate<Object>? routerDelegate`, `BackButtonDispatcher? backButtonDispatcher`, `RouterConfig<Object>? routerConfig`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers`.

## `CarbonScreen`

Every page: its bar, its scrolling body, its footer.

`CarbonScreen(…)`

- `required Widget body`: The content.
- `Widget? topBar`: The bar at the top, usually a `CarbonAppBar`.
- `Widget? footer`: The buttons of the page, such as "Save".
- `bool scroll = true`: Whether the body scrolls.
- `bool fullBleed = false`: Whether the body goes to the edges of the page, without margins.
- `double? maxWidth`: The greatest width of the body; null uses the style's, or `pageWidth`.
- `ScrollController? scrollController`: The scroll controller of the body.

## `CarbonPageRoute`

Pushes a page.

`CarbonPageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the page.
- `bool maintainState = true`: Whether the route should remain in memory when it is inactive.
- `RouteSettings? settings`: The settings for this route.
- `bool fullscreenDialog = false`: Whether this page route is a full-screen dialog.
- `bool allowSnapshotting = true`: Whether the route transition will prefer to animate a snapshot of the entering/exiting routes.
- `bool? requestFocus`: When the route state is updated, request focus if the current route is at the top.
- `bool barrierDismissible = false`: Whether you can dismiss this route by tapping the modal barrier.

## `CarbonLayer`

One step of grey for a section of your own; the components on it follow.

`CarbonLayer(…)`

- `required int level`: The number of layers above the page, which is 0.
- `required Widget child`: The widget below this widget in the tree.
