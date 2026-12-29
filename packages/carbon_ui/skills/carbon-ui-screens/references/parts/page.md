# Page

## `CarbonApp`

The app itself: theme, dark theme, toasts, page motion.

`CarbonApp(…)`

- `GlobalKey<NavigatorState>? navigatorKey`
- `Widget? home`
- `CarbonThemeData? theme`: The theme in light mode; Carbon's own (`CarbonThemeData.light`) when null.
- `CarbonThemeData? darkTheme`: The theme in dark mode; Carbon's own (`CarbonThemeData.dark`) when null.
- `Brightness? brightness`: Light or dark, whatever the device says; the device's when null.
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
- `Color? color`: The app's colour in the platform's task switcher; the light theme's accent when null.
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
- `ScrollBehavior? scrollBehavior`: How the app's scroll views scroll; `CarbonScrollBehavior` when null.

`CarbonApp.router(…)`: An app whose pages a `Router` gives: `routerConfig`, or `routerDelegate` with the parts that go with it. Also takes `RouteInformationProvider? routeInformationProvider`, `RouteInformationParser<Object>? routeInformationParser`, `RouterDelegate<Object>? routerDelegate`, `BackButtonDispatcher? backButtonDispatcher`, `RouterConfig<Object>? routerConfig`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers`.

## `CarbonScreen`

Every page: its bar, its scrolling body, its footer.

`CarbonScreen(…)`

- `required Widget body`: The page's content.
- `Widget? topBar`: Its top bar.
- `Widget? footer`: Keys at its foot (a form's Save): on a phone fixed at the window's foot, one key as wide as the page; from 600 wide as wide as they are, at the column's end, right under the body (at the window's foot once the body is taller than the window).
- `bool scroll = true`: Whether the body scrolls.
- `bool fullBleed = false`: Whether the body runs edge to edge, with no margin.
- `double? maxWidth`: The widest the body stands; null: the style's `RawStyle.maximumSize` width, else `pageWidth`.
- `ScrollController? scrollController`: The body's scroll controller.

## `CarbonPageRoute`

Pushes a page.

`CarbonPageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the screen.
- `bool maintainState = true`
- `RouteSettings? settings`
- `bool fullscreenDialog = false`: Whether this page route is a full-screen dialog.
- `bool allowSnapshotting = true`
- `bool? requestFocus`
- `bool barrierDismissible = false`

## `CarbonLayer`

One step of grey for a region of your own; the parts on it follow.

`CarbonLayer(…)`

- `required int level`: How many layers up from the background.
- `required Widget child`: The widget below this widget in the tree.
