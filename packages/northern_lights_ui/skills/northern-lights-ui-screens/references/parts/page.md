# Page

## `AuroraApp`

The whole app, with light and dark mode, page transitions and toasts.

`AuroraApp(…)`

- `GlobalKey<NavigatorState>? navigatorKey`: As `WidgetsApp.navigatorKey`.
- `Widget? home`: The first page.
- `Map<String, Widget Function(BuildContext)> routes = const {}`: The pages by name.
- `String? initialRoute`: The name of the first page.
- `RouteFactory? onGenerateRoute`: As `WidgetsApp.onGenerateRoute`.
- `InitialRouteListFactory? onGenerateInitialRoutes`: As `WidgetsApp.onGenerateInitialRoutes`.
- `RouteFactory? onUnknownRoute`: As `WidgetsApp.onUnknownRoute`.
- `NotificationListenerCallback<NavigationNotification>? onNavigationNotification`: As `WidgetsApp.onNavigationNotification`.
- `List<NavigatorObserver> navigatorObservers = const []`: As `WidgetsApp.navigatorObservers`.
- `TransitionBuilder? builder`: Builds what is around every page, inside the theme.
- `String title = ''`: The app's name for the system, such as in the list of open apps.
- `GenerateAppTitle? onGenerateTitle`: The app's name in the app's language, in place of `title`.
- `Color? color`: The app's colour for the system; null takes the page's in dark mode.
- `AuroraThemeData? theme`: The light theme; null takes `AuroraThemeData.light`.
- `AuroraThemeData? darkTheme`: The dark theme; null takes `AuroraThemeData.dark`.
- `Brightness? brightness`: Whether the app is light or dark; null follows the device.
- `AuroraEffects? effects`: The settings of the light in both themes, in place of their own.
- `Locale? locale`: The language; null takes the device's.
- `Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates`: The texts of the app, before ui_core's.
- `LocaleListResolutionCallback? localeListResolutionCallback`: As `WidgetsApp.localeListResolutionCallback`.
- `LocaleResolutionCallback? localeResolutionCallback`: As `WidgetsApp.localeResolutionCallback`.
- `Iterable<Locale> supportedLocales = const [Locale('en', 'US')]`: The languages the app has.
- `bool showPerformanceOverlay = false`: As `WidgetsApp.showPerformanceOverlay`.
- `bool showSemanticsDebugger = false`: As `WidgetsApp.showSemanticsDebugger`.
- `bool debugShowCheckedModeBanner = true`: As `WidgetsApp.debugShowCheckedModeBanner`.
- `Map<ShortcutActivator, Intent>? shortcuts`: As `WidgetsApp.shortcuts`.
- `Map<Type, Action<Intent>>? actions`: As `WidgetsApp.actions`.
- `String? restorationScopeId`: As `WidgetsApp.restorationScopeId`.
- `ScrollBehavior scrollBehavior = const AuroraScrollBehavior()`: How the app's scroll views scroll.

`AuroraApp.router(…)`: An app whose pages a router chooses: `routerConfig`, or a `routerDelegate` with what it needs. Also takes `RouterConfig<Object>? routerConfig`, `RouteInformationProvider? routeInformationProvider`, `RouteInformationParser<Object>? routeInformationParser`, `RouterDelegate<Object>? routerDelegate`, `BackButtonDispatcher? backButtonDispatcher`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers`.

## `AuroraPageRoute`

Opens a page with the `Navigator`.

`AuroraPageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the page.
- `RouteSettings? settings`: The settings for this route.
- `bool maintainState = true`: Whether the route should remain in memory when it is inactive.
- `bool fullscreenDialog = false`: Whether this page route is a full-screen dialog.
- `bool allowSnapshotting = true`: Whether the route transition will prefer to animate a snapshot of the entering/exiting routes.
- `bool? requestFocus`: When the route state is updated, request focus if the current route is at the top.

## `AuroraDestination`

A page of the app's navigation.

`AuroraDestination(…)`

- `required Widget icon`: The icon.
- `required String label`: The label.
- `String? badge`: A short number after the label.

Used with it: [`AuroraEffects`](light.md).
