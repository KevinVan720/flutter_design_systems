# Page

## `ComicApp`

The app itself: theme, dark theme, paper, toasts, the page's turn.

`ComicApp(…)`

- `GlobalKey<NavigatorState>? navigatorKey`
- `Widget? home`
- `Map<String, Widget Function(BuildContext)> routes = const <String, WidgetBuilder>{}`: The pages by their name.
- `String? initialRoute`
- `RouteFactory? onGenerateRoute`
- `InitialRouteListFactory? onGenerateInitialRoutes`
- `RouteFactory? onUnknownRoute`
- `NotificationListenerCallback<NavigationNotification>? onNavigationNotification`
- `List<NavigatorObserver> navigatorObservers = const <NavigatorObserver>[]`
- `TransitionBuilder? builder`: Builds something around every page, inside the theme.
- `String? title`
- `GenerateAppTitle? onGenerateTitle`
- `Color? color`: The app's colour for the system; the accent colour in light mode when null.
- `ComicThemeData? theme`: The theme in light mode; the one of `palette` when null.
- `ComicThemeData? darkTheme`: The theme in dark mode; the one of `palette` when null.
- `RawNamedPalette? palette`: The colours for a theme that is null; Comic's own when null.
- `Brightness? brightness`: Light or dark; null follows the platform.
- `ComicDensity? density`: The density in both modes; null keeps each theme's own.
- `Locale? locale`
- `Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates`: The app's own translations, used before those of ui_core and `ComicLocalizations`.
- `LocaleListResolutionCallback? localeListResolutionCallback`
- `LocaleResolutionCallback? localeResolutionCallback`: As `WidgetsApp.localeResolutionCallback`.
- `Iterable<Locale> supportedLocales = const <Locale>[Locale('en', 'US')]`: The languages of the app, only American English by default.
- `bool showPerformanceOverlay = false`: As `WidgetsApp.showPerformanceOverlay`.
- `bool showSemanticsDebugger = false`: As `WidgetsApp.showSemanticsDebugger`.
- `bool debugShowCheckedModeBanner = true`
- `Map<ShortcutActivator, Intent>? shortcuts`
- `Map<Type, Action<Intent>>? actions`
- `String? restorationScopeId`
- `ScrollBehavior? scrollBehavior`: How the scroll views in the app scroll; `ComicScrollBehavior` when null.

`ComicApp.router(…)`: An app whose pages come from a router: give `routerConfig`, or `routerDelegate` and what it needs. Also takes `RouteInformationProvider? routeInformationProvider`, `RouteInformationParser<Object>? routeInformationParser`, `RouterDelegate<Object>? routerDelegate`, `BackButtonDispatcher? backButtonDispatcher`, `RouterConfig<Object>? routerConfig`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers`.

## `ComicScaffold`

Every page: its bar, its scrolling body, its footer.

`ComicScaffold(…)`

- `required Widget body`: The page's content.
- `Widget? topBar`: The bar at the top, usually a `ComicAppBar`.
- `Widget? footer`: Something that stays at the bottom, such as the main button.
- `bool scroll = true`: Whether `body` scrolls.
- `bool fullBleed = false`: Whether `body` fills the page, without margins.
- `double maxWidth = readableWidth`: The most the content can be wide.
- `ScrollController? scrollController`: The scroll controller of the page.

## `ComicPageRoute`

Pushes a page.

`ComicPageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the page.
- `RouteSettings? settings`: The settings for this route.
- `bool fullscreenDialog = false`: Whether this page route is a full-screen dialog.

## `ComicNavItem`

A place of the app in its shell.

`ComicNavItem(…)`

- `Widget? labelWidget`: The label as a widget, shown in place of `label`.
- `required String label`: The label in the rail, in the drawer and at the top of a desktop.
- `required String short`: A shorter label for the bar at the bottom of a phone.
- `required Widget icon`: The icon.
- `Widget? selectedIcon`: The icon while it is selected; `icon` when null.
- `VoidCallback? onPressed`: Called when pressed; null disables it.
- `String? badge`: A number on the icon, or an empty text for a dot; null for none.
- `String? badgeLabel`: The number for a screen reader, such as "3 new".

## Its pieces

`ComicDensity(…)`

- `double horizontal = 0`: The step for the padding at the sides, from -4 to 4.
- `double vertical = 0`: The step for the height, from -4 to 4.
