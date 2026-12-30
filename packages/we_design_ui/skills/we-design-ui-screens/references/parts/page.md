# Page

## `WeApp`

The app itself: the look in light and dark mode, page motion, toasts.

`WeApp(…)`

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
- `WeThemeData? theme`: The light theme; `WeThemeData.light` when null.
- `WeThemeData? darkTheme`: The dark theme; `WeThemeData.dark` when null.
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
- `ScrollBehavior scrollBehavior = const WeScrollBehavior()`: How the app's scroll views scroll.

`WeApp.router(…)`: An app whose pages a router chooses: `routerConfig`, or a `routerDelegate` with what it needs. Also takes `RouterConfig<Object>? routerConfig`, `RouteInformationProvider? routeInformationProvider`, `RouteInformationParser<Object>? routeInformationParser`, `RouterDelegate<Object>? routerDelegate`, `BackButtonDispatcher? backButtonDispatcher`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers`.

## `WeSliverAppBar`

The bar of a page that scrolls, with a large name under it if wanted.

`WeSliverAppBar(…)`

- `required String title`: The page's name.
- `bool largeTitle = false`: Whether the name stands large on the page.
- `Widget? leading`: What stands before it, in place of the button back.
- `List<Widget> actions = const []`: Buttons at its end.
- `bool automaticallyImplyLeading = true`: Whether a page that can be left gets a button back.
- `double maxWidth = wePageWidth`: How far its buttons stand apart at most: as wide as what the page holds, in the middle of the bar.

## `WeSliverPage`

What a page holds, in the middle of a wide window.

`WeSliverPage(…)`

- `required Widget sliver`
- `double maxWidth = wePageWidth`: How wide the column is at most, without its margins; give the bar over it the same.
- `EdgeInsetsGeometry? padding`: The room round it, in place of the page's margins and the room at its foot.

## `WeSliverListGroup`

A group for hundreds of rows.

`WeSliverListGroup(…)`

- `required int itemCount`: How many rows there are.
- `required IndexedWidgetBuilder itemBuilder`: Builds the row at an index.
- `int? Function(Key)? findChildIndexCallback`: Where the row with a key stands now, so that a row keeps its state when the list changes round it.
- `bool? inset`: Whether it is a block with round corners rather than white from edge to edge; when null, by the window's width.

## `WePageRoute`

Pushes a page.

`WePageRoute<T>(…)`

- `required WidgetBuilder builder`
- `RouteSettings? settings`
- `bool maintainState = true`
- `bool fullscreenDialog = false`: Whether this page route is a full-screen dialog.
- `bool allowSnapshotting = true`
- `bool? requestFocus`

## `WeDestination`

One place of the app shell.

`WeDestination(…)`

- `required Widget icon`: Its icon, an outlined one.
- `Widget? selectedIcon`: The icon while the place is open, the filled one; `icon` when null.
- `required String label`: Its name.
- `String? badge`: A short count on the icon, white on red; an empty string for a dot.
- `String? badgeLabel`: What a screen reader says for `badge`, such as "3 questions"; a count itself when null.

## `WeIcon`

An icon, outlined or filled.

`WeIcon(icon, …)`

- `WeIconData icon`: The icon.
- `double? size`: Its size; the `IconTheme`'s when null.
- `Color? color`: Its colour; the `IconTheme`'s when null.
- `String? semanticLabel`: The name for a screen reader.
- `bool? applyTextScaling`: Whether it grows with the reader's text size; the `IconTheme`'s when null (in WeUI's own theme, it does).

## Its pieces

`WeIconData(path, …)`

- `String path`: The SVG path data.
- `bool directional = false`: Whether it points along the reading direction, and is mirrored from right to left.

`WeIconData.lines(…)`: The SVG path data `path`, drawn as lines as thin as those of WeUI's outlined icons.
