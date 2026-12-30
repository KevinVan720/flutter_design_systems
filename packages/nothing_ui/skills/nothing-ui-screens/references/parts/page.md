# Page

## `NothingApp`

The app itself: the look in light and dark mode, page motion, toasts.

`NothingApp(…)`

- `GlobalKey<NavigatorState>? navigatorKey`: As `WidgetsApp.navigatorKey`.
- `Widget? home`: The first page.
- `Map<String, Widget Function(BuildContext)> routes = const {}`: The pages by name.
- `String? initialRoute`: The name of the first page.
- `RouteFactory? onGenerateRoute`: As `WidgetsApp.onGenerateRoute`.
- `InitialRouteListFactory? onGenerateInitialRoutes`: As `WidgetsApp.onGenerateInitialRoutes`.
- `RouteFactory? onUnknownRoute`: As `WidgetsApp.onUnknownRoute`.
- `NotificationListenerCallback<NavigationNotification>? onNavigationNotification`: As `WidgetsApp.onNavigationNotification`.
- `List<NavigatorObserver> navigatorObservers = const []`: As `WidgetsApp.navigatorObservers`.
- `TransitionBuilder? builder`: Builds what stands round every page, inside the theme.
- `String title = ''`: The app's name, for the system.
- `GenerateAppTitle? onGenerateTitle`: The app's name in the reader's language, in place of `title`.
- `Color? color`: The app's colour for the system; the light page's when null.
- `NothingThemeData? theme`: The light theme; `NothingThemeData.light` when null.
- `NothingThemeData? darkTheme`: The dark theme; `NothingThemeData.dark` when null.
- `Brightness? brightness`: Light or dark; null follows the platform.
- `Locale? locale`: The language; the system's when null.
- `Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates`: The app's own words, before ui_core's.
- `LocaleListResolutionCallback? localeListResolutionCallback`: As `WidgetsApp.localeListResolutionCallback`.
- `LocaleResolutionCallback? localeResolutionCallback`: As `WidgetsApp.localeResolutionCallback`.
- `Iterable<Locale> supportedLocales = const [Locale('en', 'US')]`: The languages the app has.
- `bool showPerformanceOverlay = false`: As `WidgetsApp.showPerformanceOverlay`.
- `bool showSemanticsDebugger = false`: As `WidgetsApp.showSemanticsDebugger`.
- `bool debugShowCheckedModeBanner = true`: As `WidgetsApp.debugShowCheckedModeBanner`.
- `Map<ShortcutActivator, Intent>? shortcuts`: As `WidgetsApp.shortcuts`.
- `Map<Type, Action<Intent>>? actions`: As `WidgetsApp.actions`.
- `String? restorationScopeId`: As `WidgetsApp.restorationScopeId`.
- `ScrollBehavior scrollBehavior = const NothingScrollBehavior()`: How the app's scroll views scroll.

`NothingApp.router(…)`: An app whose pages a router chooses: `routerConfig`, or a `routerDelegate` with what it needs. Also takes `RouterConfig<Object>? routerConfig`, `RouteInformationProvider? routeInformationProvider`, `RouteInformationParser<Object>? routeInformationParser`, `RouterDelegate<Object>? routerDelegate`, `BackButtonDispatcher? backButtonDispatcher`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers`.

## `NothingSliverAppBar`

The bar of a page that scrolls: the page's name stands large under it and shrinks into it.

`NothingSliverAppBar(…)`

- `required String title`: The page's name.
- `Widget? leading`: What stands before it, in place of the button back.
- `List<Widget> actions = const []`: Buttons at its end.
- `bool automaticallyImplyLeading = true`: Whether a page that can be left gets a button back.
- `double maxWidth = nothingPageWidth`: How far its name and its buttons stand apart at most: as wide as what the page holds, in the middle of the bar.

## `NothingSliverPage`

What stands under that bar: one column in the middle, at most 1200 wide.

`NothingSliverPage(…)`

- `required Widget sliver`
- `double maxWidth = nothingPageWidth`: How wide the column is at most, without its margins; give the bar over it the same.
- `EdgeInsetsGeometry? padding`: The room round it, in place of the page's margins and the room at its foot.

## `NothingSliverListGroup`

A group of hundreds of rows in a page that scrolls.

`NothingSliverListGroup(…)`

- `required int itemCount`: How many rows there are.
- `required IndexedWidgetBuilder itemBuilder`: Builds the row at an index.
- `int? Function(Key)? findChildIndexCallback`: Where the row with a key stands now, so that a row keeps its state when the list changes round it.

## `NothingPageRoute`

Pushes a page.

`NothingPageRoute<T>(…)`

- `required WidgetBuilder builder`
- `RouteSettings? settings`
- `bool maintainState = true`
- `bool fullscreenDialog = false`: Whether this page route is a full-screen dialog.
- `bool allowSnapshotting = true`
- `bool? requestFocus`

## `NothingDestination`

One place of the app shell.

`NothingDestination(…)`

- `required Widget icon`: Its icon.
- `required String label`: Its name.
- `String? badge`: A short count: after the name where the names stand beside the icons, a red dot on the icon where they don't.
