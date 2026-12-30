# Page

## `ApplianceApp`

The app itself: theme, dark theme, housing, toasts, page motion.

`ApplianceApp(…)`

- `GlobalKey<NavigatorState>? navigatorKey`
- `Widget? home`
- `Map<String, Widget Function(BuildContext)> routes = const <String, WidgetBuilder>{}`: The named routes, each with Appliance's page transition.
- `String? initialRoute`
- `RouteFactory? onGenerateRoute`
- `InitialRouteListFactory? onGenerateInitialRoutes`
- `RouteFactory? onUnknownRoute`
- `NotificationListenerCallback<NavigationNotification>? onNavigationNotification`
- `List<NavigatorObserver> navigatorObservers = const <NavigatorObserver>[]`
- `TransitionBuilder? builder`: Builds what stands over the navigator.
- `String? title`
- `GenerateAppTitle? onGenerateTitle`
- `Color? color`: The app's colour in the task switcher; null uses the accent colour.
- `ApplianceThemeData? theme`: The theme in light mode; null makes it from `palette`.
- `ApplianceThemeData? darkTheme`: The theme in dark mode; null makes it from `palette`.
- `RawNamedPalette? palette`: The colours of the app, for both modes, where `theme` or `darkTheme` is null; null uses `ApplianceThemeData.defaultPalette`.
- `Brightness? brightness`: Light or dark; null follows the platform.
- `RawDensity? density`: How close the controls are, in both modes; null keeps that of the theme.
- `Locale? locale`
- `Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates`: The app's own delegates.
- `LocaleListResolutionCallback? localeListResolutionCallback`
- `LocaleResolutionCallback? localeResolutionCallback`: Picks the app's language from the first one of the device, as `WidgetsApp.localeResolutionCallback`.
- `Iterable<Locale> supportedLocales = const <Locale>[Locale('en', 'US')]`: The languages of the app.
- `bool showPerformanceOverlay = false`: Whether Flutter's performance overlay shows, as `WidgetsApp.showPerformanceOverlay`.
- `bool showSemanticsDebugger = false`: Whether the app shows what a screen reader gets, as `WidgetsApp.showSemanticsDebugger`.
- `bool debugShowCheckedModeBanner = true`
- `Map<ShortcutActivator, Intent>? shortcuts`
- `Map<Type, Action<Intent>>? actions`
- `String? restorationScopeId`
- `ScrollBehavior? scrollBehavior`: How the app's pages scroll; null uses `ApplianceScrollBehavior`.

`ApplianceApp.router(…)`: An app with a `Router`, as of go_router. Also takes `RouteInformationProvider? routeInformationProvider`, `RouteInformationParser<Object>? routeInformationParser`, `RouterDelegate<Object>? routerDelegate`, `BackButtonDispatcher? backButtonDispatcher`, `RouterConfig<Object>? routerConfig`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers`.

## `ApplianceScreen`

Every page: its bar, its scrolling body, its footer with the main key.

`ApplianceScreen(…)`

- `required Widget body`: The content.
- `Widget? topBar`: The bar at the top, as an `ApplianceAppBar`.
- `Widget? footer`: A widget that stays at the bottom, as a total with a button.
- `bool scroll = true`: Whether the content scrolls.
- `bool fullBleed = false`: Whether the content takes the whole width, without space at the sides.
- `double maxWidth = _pageWidth`: The largest width of the content, 1200 by default.
- `ScrollController? scrollController`: The controller for scrolling the content.

## `AppliancePageRoute`

Pushes a page.

`AppliancePageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the page.
- `RouteSettings? settings`: The settings for this route.
- `bool fullscreenDialog = false`: Whether this page route is a full-screen dialog.

## `ApplianceHost`

Round every page of an app that stands on another app widget.

`ApplianceHost(…)`

- `required Widget child`: The app.
- `RawNamedPalette? palette`: The colours of the app, for both modes; null uses `ApplianceThemeData.defaultPalette`.
- `ApplianceThemeData? light`: The theme in light mode; null makes it from `palette`.
- `ApplianceThemeData? dark`: The theme in dark mode; null makes it from `palette`.
- `Brightness? brightness`: Light or dark; null follows the platform.
- `RawDensity? density`: How close the controls are, in both modes; null keeps that of the theme, which follows the platform.
