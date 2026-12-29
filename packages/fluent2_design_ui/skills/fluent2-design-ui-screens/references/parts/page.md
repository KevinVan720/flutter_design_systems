# Page

## `Fluent2App`

The app itself: light, dark, density, toasts, page motion.

`Fluent2App(…)`

- `GlobalKey<NavigatorState>? navigatorKey`: The navigator's key, as `WidgetsApp.navigatorKey`.
- `Widget? home`: The first page, as `WidgetsApp.home`.
- `Map<String, Widget Function(BuildContext)> routes = const <String, WidgetBuilder>{}`: The named pages, as `WidgetsApp.routes`: each pushed on a `Fluent2PageRoute`.
- `String? initialRoute`: The first route's name, as `WidgetsApp.initialRoute`.
- `RouteFactory? onGenerateRoute`: Builds a route `routes` does not name, as `WidgetsApp.onGenerateRoute`.
- `InitialRouteListFactory? onGenerateInitialRoutes`: The first routes, as `WidgetsApp.onGenerateInitialRoutes`.
- `RouteFactory? onUnknownRoute`: The route for a name nothing else builds, as `WidgetsApp.onUnknownRoute`.
- `NotificationListenerCallback<NavigationNotification>? onNavigationNotification`: Hears the navigator's notifications, as `WidgetsApp.onNavigationNotification`.
- `List<NavigatorObserver> navigatorObservers = const <NavigatorObserver>[]`: The navigator's observers, as `WidgetsApp.navigatorObservers`.
- `TransitionBuilder? builder`: What stands between Fluent 2 and the app's navigator or router (a provider, a banner), as `WidgetsApp.builder`: built under the `Fluent2Host`, so it reads the theme.
- `String title = ''`: The app's name to the platform, as `WidgetsApp.title`.
- `GenerateAppTitle? onGenerateTitle`: Builds `title` in the app's language, as `WidgetsApp.onGenerateTitle`.
- `Color? color`: The app's colour to the platform (its task switcher); null is the theme's brand colour.
- `Fluent2ThemeData? light`: The theme in light mode; null is Fluent 2's own (`Fluent2ThemeData.lapis`).
- `Fluent2ThemeData? dark`: The theme in dark mode; null is Fluent 2's own (`Fluent2ThemeData.lapis`).
- `Brightness? brightness`: Pins the appearance; null follows the platform's.
- `TargetPlatform? platform`: The platform whose behaviour the app follows, as `Fluent2Host.platform`; null follows the ambient one.
- `Fluent2Density? density`: How compact the controls stand, as `Fluent2Host.density`.
- `Fluent2Flavor? flavor`: Which Fluent 2 the themes draw, as `Fluent2Host.flavor`.
- `Fluent2ThemeData Function(Fluent2ThemeData)? customize`: What the app changes in both appearances' themes (its own corners, its typeface), as `Fluent2Host.customize`.
- `Locale? locale`: The app's language, as `WidgetsApp.locale`; null follows the device.
- `Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates`: The app's own words, before the ones the app adds itself (ui_core's, Fluent's), as `WidgetsApp.localizationsDelegates`.
- `LocaleListResolutionCallback? localeListResolutionCallback`: Picks the language from the device's list, as `WidgetsApp.localeListResolutionCallback`.
- `LocaleResolutionCallback? localeResolutionCallback`: Picks the language, as `WidgetsApp.localeResolutionCallback`.
- `Iterable<Locale> supportedLocales = const <Locale>[Locale('en', 'US')]`: The languages the app speaks, as `WidgetsApp.supportedLocales`.
- `bool showPerformanceOverlay = false`: Shows the performance overlay, as `WidgetsApp.showPerformanceOverlay`.
- `bool showSemanticsDebugger = false`: Shows the semantics tree, as `WidgetsApp.showSemanticsDebugger`.
- `bool debugShowCheckedModeBanner = true`: Shows the debug banner in a debug build, as `WidgetsApp.debugShowCheckedModeBanner`.
- `Map<ShortcutActivator, Intent>? shortcuts`: The app's key bindings, as `WidgetsApp.shortcuts`.
- `Map<Type, Action<Intent>>? actions`: The app's actions, as `WidgetsApp.actions`.
- `String? restorationScopeId`: The restoration scope's id, as `WidgetsApp.restorationScopeId`.
- `ScrollBehavior? scrollBehavior`: How the app's scroll views scroll and show their bar; null is the host's, `Fluent2ScrollBehavior`.

`Fluent2App.router(…)`: A Fluent 2 app on a `Router` (`routerConfig`, or `routerDelegate` with its parser and provider), as `WidgetsApp.router` is. Also takes `RouteInformationProvider? routeInformationProvider`, `RouteInformationParser<Object>? routeInformationParser`, `RouterDelegate<Object>? routerDelegate`, `BackButtonDispatcher? backButtonDispatcher`, `RouterConfig<Object>? routerConfig`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers`.

## `Fluent2Scaffold`

Every page: its bar, its scrolling body, its footer.

`Fluent2Scaffold(…)`

- `required Widget body`: The page's content.
- `Widget? topBar`: Usually a `Fluent2AppBar`; unset derives the route's own (see above).
- `Widget? footer`: Pinned above the bottom edge: the page's acts.
- `bool scroll = true`: Wrap the page in a scroll view: a page of sections scrolls as one.
- `EdgeInsetsGeometry? padding`: Override the page's space round its content.

## `Fluent2PageRoute`

Pushes a page.

`Fluent2PageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the page.
- `RouteSettings? settings`
- `bool maintainState = true`
- `bool fullscreenDialog = false`: Whether this page route is a full-screen dialog.
- `bool allowSnapshotting = true`
- `bool barrierDismissible = false`

## `Fluent2ShellAction`

The one act of an app, in its Fluent2AppShell.

`Fluent2ShellAction(…)`

- `Widget? labelWidget`: `label` as a widget of the app's own, drawn in its place; `label` still names it (for a screen reader, search and type-ahead).
- `required Widget icon`: The glyph it wears.
- `required void Function(BuildContext) onPressed`: What it does, run with a context under the app's navigator.
- `String? label`: Its text; null says the localized "Create".
- `bool accent = false`: Whether it wears the brand (the primary button) rather than the secondary one.

## `Fluent2IconTile`

An icon on a small coloured square.

`Fluent2IconTile(icon, …)`

- `Widget icon`: The glyph on the tile.
- `Fluent2Hue hue = Fluent2Hue.brand`: The tile's colour.
- `double size = 40`: Its side, 24 to 48.
- `String? semanticLabel`: What a screen reader hears; null is silent.

## `Fluent2CardHeader`

The head of a Fluent2Card: a picture, a name, a line, an act.

`Fluent2CardHeader(…)`

- `required Widget header`: What the card is about.
- `Widget? description`: The quiet line under it (who, when, where).
- `Widget? image`: What stands before the text.
- `Widget? action`: What stands at the end (a "More options" icon button).

## `Fluent2LabelBadge`

A word that says how something stands.

`Fluent2LabelBadge(…)`

- `Widget? label`: The text; null draws the glyph alone (or the dot).
- `Widget? icon`: A glyph beside the text, on the side `iconPosition` says.
- `Fluent2IconPosition iconPosition = Fluent2IconPosition.before`: Which side of the text `icon` stands on.
- `Fluent2BadgeAppearance appearance = Fluent2BadgeAppearance.filled`: Fluent's `appearance`: which of its surfaces it wears.
- `Fluent2BadgeColor color = Fluent2BadgeColor.brand`: Fluent's `color`.
- `Fluent2BadgeSize size = Fluent2BadgeSize.medium`: Fluent's `size`: how large it is drawn.
- `Fluent2BadgeShape shape = Fluent2BadgeShape.circular`: Fluent's `shape`: its corners.
- `String? semanticLabel`: What a screen reader says; null says `label`.

## Its pieces

`Fluent2BadgeAppearance`: `filled`, `ghost`, `outline`, `tint`

`Fluent2BadgeColor`: `brand`, `danger`, `important`, `informative`, `severe`, `subtle`, `success`, `warning`

`Fluent2BadgeShape`: `circular`, `rounded`, `square`

`Fluent2BadgeSize`: `tiny`, `extraSmall`, `small`, `medium`, `large`, `extraLarge`

`Fluent2Density(…)`

- `double horizontal = 0`: The horizontal step.
- `double vertical = 0`: The vertical step.

`Fluent2Flavor`: `web`, `windows`

`Fluent2Hue`: `brand`, `neutral`, `darkRed`, `cranberry`, `red`, `pumpkin`, `peach`, `marigold`, `gold`, `brass`, `brown`, `forest`, `seafoam`, `darkGreen`, `lightTeal`, `teal`, `steel`, `blue`, `royalBlue`, `cornflower`, `navy`, `lavender`, `purple`, `grape`, `lilac`, `pink`, `magenta`, `plum`, `beige`, `mink`, `platinum`, `anchor`

`Fluent2IconPosition`: `before`, `after`
