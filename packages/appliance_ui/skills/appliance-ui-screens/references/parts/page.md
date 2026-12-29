# Page

## `ApplianceApp`

The app itself: theme, dark theme, housing, toasts, page motion.

`ApplianceApp(…)`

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
- `ApplianceThemeData? theme`: The theme in light mode; null, `palette` in light mode.
- `ApplianceThemeData? darkTheme`: The theme in dark mode; null, `palette` in dark mode.
- `RawNamedPalette? palette`: The palette in light and dark mode where `theme` or `darkTheme` is null: the app's own (built with `RawNamedPalette`); null, Appliance's own.
- `Brightness? brightness`: The brightness to draw in; null follows the device.
- `RawDensity? density`: How tight the controls stand, in light and dark mode; null keeps the theme's own.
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
- `ScrollBehavior? scrollBehavior`: How the app's scroll views scroll; null, `ApplianceScrollBehavior`: Appliance's thin bar on a desktop, the stretch on Android.

`ApplianceApp.router(…)`: An app on a `Router`: `routerConfig` (a go_router's, say), or `routerDelegate` with `routeInformationParser` and `routeInformationProvider`. Also takes `RouteInformationProvider? routeInformationProvider`, `RouteInformationParser<Object>? routeInformationParser`, `RouterDelegate<Object>? routerDelegate`, `BackButtonDispatcher? backButtonDispatcher`, `RouterConfig<Object>? routerConfig`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers`.

## `ApplianceScreen`

Every page: its bar, its scrolling body, its footer with the main key.

`ApplianceScreen(…)`

- `required Widget body`: The page's content.
- `Widget? topBar`: Its top bar.
- `Widget? footer`: What stands fixed at its foot (a checkout's total and its key).
- `bool scroll = true`: Whether the body scrolls; true unless set.
- `bool fullBleed = false`: Whether the body takes the page's whole width, with no margins.
- `double maxWidth = _pageWidth`: The widest the content stands, inside its margins: 1200 unless given.
- `ScrollController? scrollController`: The body's scroll controller.

## `AppliancePageRoute`

Pushes a page.

`AppliancePageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the page.
- `RouteSettings? settings`
- `bool fullscreenDialog = false`: Whether this page route is a full-screen dialog.

## `ApplianceHost`

Round every page of an app that stands on another app widget.

`ApplianceHost(…)`

- `required Widget child`: The app.
- `RawNamedPalette? palette`: The palette both brightnesses are built from: an app's own (`ApplianceThemeData.fromPalette`); null, Appliance's own (`ApplianceThemeData.defaultPalette`).
- `ApplianceThemeData? light`: The theme in light mode; null builds `palette`'s.
- `ApplianceThemeData? dark`: The theme in dark mode; null builds `palette`'s.
- `Brightness? brightness`: Light or dark; a preview frame's, else the platform's, when null.
- `RawDensity? density`: The density of both brightnesses, at every window width; null keeps the theme's own (the platform's, unless `light` or `dark` sets one).
