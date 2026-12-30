# Page

## `HyperApp`

The app itself: theme, dark theme, toasts, page motion.

`HyperApp(…)`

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
- `Color? color`: The app's colour for the system; the look's blue when null.
- `HyperThemeData? theme`: The light theme; `HyperThemeData.light` when null.
- `HyperThemeData? darkTheme`: The dark theme; `HyperThemeData.dark` when null.
- `Brightness? brightness`: Light or dark; null follows the platform.
- `HyperFeel? feel`: The look's feel in both themes, in place of their own.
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
- `ScrollBehavior scrollBehavior = const HyperScrollBehavior()`: How the app's scroll views scroll.

`HyperApp.router(…)`: An app whose pages a router chooses: `routerConfig`, or a `routerDelegate` with what it needs. Also takes `RouterConfig<Object>? routerConfig`, `RouteInformationProvider? routeInformationProvider`, `RouteInformationParser<Object>? routeInformationParser`, `RouterDelegate<Object>? routerDelegate`, `BackButtonDispatcher? backButtonDispatcher`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers`.

## `HyperSliverPage`

What a page holds under its bar: the margins, the width, room for what floats.

`HyperSliverPage(…)`

- `required Widget sliver`: What the column holds.
- `double maxWidth = hyperPageWidth`: How wide the column is at most, without its margins.
- `EdgeInsetsGeometry? padding`: The room around it, in place of the page's margins and the room at its foot.

## `HyperPageRoute`

Pushes a page.

`HyperPageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the page.
- `RouteSettings? settings`
- `bool fullscreenDialog = false`: Whether this page route is a full-screen dialog.
- `bool allowSnapshotting = true`
- `bool? requestFocus`
- `bool maintainState = true`

## `HyperPage`

A page in a router's list.

`HyperPage<T>(…)`

- `required Widget child`: What it shows.
- `bool maintainState = true`: As `ModalRoute.maintainState`.
- `bool fullscreenDialog = false`: As `PageRoute.fullscreenDialog`.
- `bool allowSnapshotting = true`: As `TransitionRoute.allowSnapshotting`.
- `bool canPop = true`: When false, blocks the associated route from being popped.
- `PopInvokedWithResultCallback<T> onPopInvoked = _defaultPopInvokedHandler`: Called after a pop on the associated route was handled.
- `String? name`: The name of the route (e.g., "/settings").
- `Object? arguments`: The arguments passed to this route.

## `HyperHost`

The look in a MaterialApp or another app widget, in its builder.

`HyperHost(…)`

- `required Widget child`: The app's pages.
- `HyperThemeData? theme`: The light theme; `HyperThemeData.light` when null.
- `HyperThemeData? darkTheme`: The dark theme; `HyperThemeData.dark` when null.
- `Brightness? brightness`: Light or dark; null follows the platform.
- `HyperFeel? feel`: The look's feel in both themes, in place of their own.
- `ScrollBehavior scrollBehavior = const HyperScrollBehavior()`: How the scroll views in it scroll.

## `HyperScene`

A page on a picture; all parts on it are glass.

`HyperScene(…)`

- `required HyperBackdrop? backdrop`: The ground; null for the look's plain page.
- `required Widget child`: The page.

## `HyperBackdrop`

The picture and the deep colour of a HyperScene.

`HyperBackdrop(…)`

- `Color? shade`: A deep colour out of the picture, on which white words are read.
- `Widget? picture`: What fills the page: an image, a gradient, a painter of the app's own.

## `HyperFeel`

The accent, the corners, the press, the shadows and the glass, for the app or for one part.

`HyperFeel(…)`

- `Color? accent`: What is on, what is chosen and the main action; the theme's `HyperColors.accent` when null.
- `Color? onAccent`: Words and icons on `accent`; when null, the theme's on its own accent, and on one given here white or black, whichever shows better.
- `double? corners`: How round the corners are, as a multiple of the look's own: 0 is square.
- `double? smooth`: How smoothly the corners of buttons, fields, tiles and dialogs run into their sides: 1 as designed, 0 a plain quarter circle.
- `HyperGive? give`: How a card that is pressed gives way.
- `double? press`: How much darker (in the dark look, lighter) a part gets under a finger or a pointer, as a multiple of the look's own; 0 leaves it as it is.
- `double? lift`: How strong the shadows of what floats are, as a multiple of the look's own; 0 for none.
- `HyperGlass? glass`: The glass of what floats; `HyperGlass.off` makes it solid.

## Its pieces

`HyperGive`: `both`, `sink`, `tilt`, `none`

`HyperGlass(…)`

- `Color? color`: The colour the glass is tinted with; each piece's own when null.
- `double? tint`: How much of that colour covers what lies behind: 0 is clear, and from about 2 on nothing shows through.
- `double? blur`: How far what lies behind is blurred.
- `double? vividness`: How strong the colours behind it come through; at 0 they are grey.
- `double? rim`: How bright the thin rim is.
- `double? light`: How bright the light is that wells up under a finger.
- `double? bend`: How far the edge of a clear piece bends the picture behind it, as a card does on a page with a picture; 0 for a flat edge.
- `double? bendDepth`: How wide that edge is.
