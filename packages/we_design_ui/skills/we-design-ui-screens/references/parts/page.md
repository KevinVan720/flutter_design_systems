# Page

## `WeApp`

The app itself: the look in light and dark mode, page motion, toasts.

`WeApp(…)`

- `GlobalKey<NavigatorState>? navigatorKey`: As `WidgetsApp.navigatorKey`.
- `Widget? home`: The first page.
- `Map<String, Widget Function(BuildContext)> routes = const {}`: The pages by their name.
- `String? initialRoute`: The name of the first page.
- `RouteFactory? onGenerateRoute`: As `WidgetsApp.onGenerateRoute`.
- `InitialRouteListFactory? onGenerateInitialRoutes`: As `WidgetsApp.onGenerateInitialRoutes`.
- `RouteFactory? onUnknownRoute`: As `WidgetsApp.onUnknownRoute`.
- `NotificationListenerCallback<NavigationNotification>? onNavigationNotification`: As `WidgetsApp.onNavigationNotification`.
- `List<NavigatorObserver> navigatorObservers = const []`: As `WidgetsApp.navigatorObservers`.
- `TransitionBuilder? builder`: Builds something around every page, inside the theme.
- `String title = ''`: The name of the app, for the system.
- `GenerateAppTitle? onGenerateTitle`: The name of the app in its language, instead of `title`.
- `Color? color`: The app's colour for the system; white when null.
- `WeThemeData? theme`: The light theme; `WeThemeData.light` when null.
- `WeThemeData? darkTheme`: The dark theme; `WeThemeData.dark` when null.
- `Brightness? brightness`: Light or dark; when null, as on the device.
- `Locale? locale`: The language; the device's when null.
- `Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates`: The app's own translations, used before those of ui_core.
- `LocaleListResolutionCallback? localeListResolutionCallback`: As `WidgetsApp.localeListResolutionCallback`.
- `LocaleResolutionCallback? localeResolutionCallback`: As `WidgetsApp.localeResolutionCallback`.
- `Iterable<Locale> supportedLocales = const [Locale('en', 'US')]`: The languages of the app.
- `bool showPerformanceOverlay = false`: As `WidgetsApp.showPerformanceOverlay`.
- `bool showSemanticsDebugger = false`: As `WidgetsApp.showSemanticsDebugger`.
- `bool debugShowCheckedModeBanner = true`: As `WidgetsApp.debugShowCheckedModeBanner`.
- `Map<ShortcutActivator, Intent>? shortcuts`: As `WidgetsApp.shortcuts`.
- `Map<Type, Action<Intent>>? actions`: As `WidgetsApp.actions`.
- `String? restorationScopeId`: As `WidgetsApp.restorationScopeId`.
- `ScrollBehavior scrollBehavior = const WeScrollBehavior()`: How the scroll views in the app scroll.

`WeApp.router(…)`: An app whose pages come from a router: give `routerConfig`, or `routerDelegate` and what it needs. Also takes `RouterConfig<Object>? routerConfig`, `RouteInformationProvider? routeInformationProvider`, `RouteInformationParser<Object>? routeInformationParser`, `RouterDelegate<Object>? routerDelegate`, `BackButtonDispatcher? backButtonDispatcher`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers`.

## `WeSliverAppBar`

The bar of a page that scrolls, with a large name under it if wanted.

`WeSliverAppBar(…)`

- `required String title`: The title of the page.
- `bool largeTitle = false`: Whether the title is large below the bar.
- `Widget? leading`: Something before the title, instead of the back button.
- `List<Widget> actions = const []`: Buttons at the end.
- `bool automaticallyImplyLeading = true`: Whether it has a back button when there is a page to go back to.
- `double maxWidth = wePageWidth`: The greatest width of the content of the bar.

## `WeSliverPage`

What a page holds, in the middle of a wide window.

`WeSliverPage(…)`

- `required Widget sliver`
- `double maxWidth = wePageWidth`: The greatest width of the content, without the space at its sides.
- `EdgeInsetsGeometry? padding`: The space around the content.

## `WeSliverListGroup`

A group for hundreds of rows.

`WeSliverListGroup(…)`

- `required int itemCount`: The number of rows.
- `required IndexedWidgetBuilder itemBuilder`: Builds a row.
- `int? Function(Key)? findChildIndexCallback`: Returns the current index of the row with a key, so that rows keep their state when the list changes.
- `bool? inset`: Whether it has space around it and round corners.

## `WePageRoute`

Pushes a page.

`WePageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the page.
- `RouteSettings? settings`: The settings for this route.
- `bool maintainState = true`: Whether the route should remain in memory when it is inactive.
- `bool fullscreenDialog = false`: Whether this page route is a full-screen dialog.
- `bool allowSnapshotting = true`: Whether the route transition will prefer to animate a snapshot of the entering/exiting routes.
- `bool? requestFocus`: When the route state is updated, request focus if the current route is at the top.

## `WeDestination`

One place of the app shell.

`WeDestination(…)`

- `required Widget icon`: The icon, usually an outlined one.
- `Widget? selectedIcon`: The icon when it is selected, usually the filled one; `icon` when null.
- `required String label`: The label.
- `String? badge`: A short count on the icon; an empty text shows a dot, and null shows nothing.
- `String? badgeLabel`: What a screen reader says for `badge`, such as "3 questions"; a count itself when null.

## `WeIcon`

An icon, outlined or filled.

`WeIcon(icon, …)`

- `WeIconData icon`: The icon.
- `double? size`: Its size; the `IconTheme`'s when null.
- `Color? color`: Its colour; the `IconTheme`'s when null.
- `String? semanticLabel`: The name for a screen reader.
- `bool? applyTextScaling`: Whether it grows with the user's text size.

## Its pieces

`WeIconData(path, …)`

- `String path`: The SVG path data.
- `bool directional = false`: Whether it points along the reading direction, and is mirrored from right to left.

`WeIconData.lines(…)`: An icon with the SVG path data `path`, drawn as thin lines.
