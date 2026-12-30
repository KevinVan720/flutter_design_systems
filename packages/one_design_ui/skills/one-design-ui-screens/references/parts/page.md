# Page

## `OneApp`

The app itself: the look in light and dark mode, page motion, toasts.

`OneApp(…)`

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
- `OneThemeData? theme`: The light theme; `OneThemeData.light` when null.
- `OneThemeData? darkTheme`: The dark theme; `OneThemeData.dark` when null.
- `Brightness? brightness`: Light or dark; null follows the platform.
- `OneFeel? feel`: The look's feel in both themes, in place of their own.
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
- `ScrollBehavior scrollBehavior = const OneScrollBehavior()`: How the app's scroll views scroll.

`OneApp.router(…)`: An app whose pages a router chooses: `routerConfig`, or a `routerDelegate` with what it needs. Also takes `RouterConfig<Object>? routerConfig`, `RouteInformationProvider? routeInformationProvider`, `RouteInformationParser<Object>? routeInformationParser`, `RouterDelegate<Object>? routerDelegate`, `BackButtonDispatcher? backButtonDispatcher`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers`.

## `OneScreen`

One page: its bar, what is on it, and what floats at its foot.

`OneScreen(…)`

- `Widget? appBar`: The page's bar: a `OneSliverAppBar`.
- `required List<Widget> slivers`: What is on the page, from the top.
- `Widget? foot`: What floats in the middle of the page's foot: a search field, a field to write in (`OneTextField.isFloating`), a floating `OneToolbar` or `OneFootButtons`.
- `OneGlow? glow`: The soft colour behind the page; null for a plain one.
- `double maxWidth = cards`: How wide the content gets, without the room beside it; `double.infinity` for the whole width.
- `EdgeInsetsGeometry? padding`: The room round the content; when null 10 at a phone's sides, 20 in a wide window, and 24 under it.
- `ScrollController? controller`: Its scrolling; its own when null.

`OneScreen.custom(…)`: A page round a scroll view of your own. Also takes `required Widget child`. Without `appBar`, `slivers`, `padding`, `controller`.

## `OneSliverAppBar`

The large name in the empty upper part, which shrinks as the page goes up.

`OneSliverAppBar(…)`

- `required Widget title`: The page's name.
- `Widget? largeTitle`: What stands large in its place in the empty part; `title` when null.
- `Widget? subtitle`: A line under the large name.
- `Widget? leading`: What stands before the small name, in place of the button back.
- `List<Widget> actions = const []`: Buttons at its end.
- `bool automaticallyImplyLeading = true`: Whether a page that can be left gets a button back.
- `bool? isLarge`: Whether the page has the empty part with the large name; when null, one that was not opened from another.
- `double? maxWidth`: As `OneAppBar.maxWidth`.

## `OneFootButtons`

One or two buttons floating over the foot of a page.

`OneFootButtons(…)`

- `required List<Widget> children`: The buttons, the main one last.

## `OneSliverListGroup`

A group for hundreds of rows.

`OneSliverListGroup(…)`

- `required int itemCount`: How many rows there are.
- `required IndexedWidgetBuilder itemBuilder`: Builds one row.
- `ChildIndexGetter? findChildIndexCallback`: Where the row with a key is now, so that it keeps its state when the rows change places: the key of what `itemBuilder` builds.
- `bool framed = true`: As `OneListGroup.framed`.

## `OnePageRoute`

Pushes a page.

`OnePageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the page.
- `RouteSettings? settings`
- `bool fullscreenDialog = false`: Whether this page route is a full-screen dialog.
- `bool allowSnapshotting = true`
- `bool? requestFocus`
- `bool maintainState = true`

`OnePageRoute<T>.fade(…)`: A page that comes in where it stands, through the one before it, which doesn't move. Without `fullscreenDialog`.

## `OnePage`

A page in a router's list.

`OnePage<T>(…)`

- `required Widget child`: What it shows.
- `bool maintainState = true`: As `ModalRoute.maintainState`.
- `bool fullscreenDialog = false`: As `PageRoute.fullscreenDialog`.
- `bool allowSnapshotting = true`: As `TransitionRoute.allowSnapshotting`.
- `bool canPop = true`: When false, blocks the associated route from being popped.
- `PopInvokedWithResultCallback<T> onPopInvoked = _defaultPopInvokedHandler`: Called after a pop on the associated route was handled.
- `String? name`: The name of the route (e.g., "/settings").
- `Object? arguments`: The arguments passed to this route.

## `OneHost`

The look in a MaterialApp or another app widget, in its builder.

`OneHost(…)`

- `required Widget child`: The app's pages.
- `OneThemeData? theme`: The light theme; `OneThemeData.light` when null.
- `OneThemeData? darkTheme`: The dark theme; `OneThemeData.dark` when null.
- `Brightness? brightness`: Light or dark; null follows the platform.
- `OneFeel? feel`: The look's feel in both themes, in place of their own.
- `ScrollBehavior scrollBehavior = const OneScrollBehavior()`: How the scroll views in it scroll.

## `OneDestination`

One place of the app shell.

`OneDestination(…)`

- `required Widget icon`: Its icon, one in outline.
- `required String label`: Its name.
- `Widget? selectedIcon`: Its icon in the bar while the place is open, a filled one; `icon` when null.
- `String? badge`: A short count: on the icon in the bar, after the name in the list.
- `String? badgeLabel`: What a screen reader says for `badge`: "3 unread" for a 3.

## `OneFeel`

The look's settings (accent, corners, empty part, shadows), for the app or one part.

`OneFeel(…)`

- `Color? accent`: What is on, what is chosen and the main action; the theme's `OneColors.accent` when null.
- `Color? onAccent`: Words and icons on `accent`; when null, the theme's on its own accent, and on one given here white or black, whichever shows better.
- `double? corners`: How round the corners are, as a multiple of the look's own: 0 is square.
- `double? smooth`: How far the corners of groups, cards and menus run into their sides: 1 as designed, 0 a plain quarter circle.
- `bool? lines`: Whether a line stands between two rows of a group.
- `double? headroom`: How high the empty part over a page at rest is, with the page's name in its middle, as a share of the window's height; 0 for none.
- `double? glow`: How strong the soft colour behind a page that has one is (`OneGlow`), as a multiple of the look's own; 0 leaves the page plain.
- `OneGlass? glass`: How much shows through what floats: dialogs, menus, bars, the round buttons over a page.
- `double? track`: How thick a slider's bar is.
- `double? press`: How much darker (in the dark look, lighter) a part gets under a finger or a pointer, and how much smaller a button under a finger, as a multiple of the look's own; 0 leaves it as it is.
- `double? lift`: How strong the shadows of what floats are, as a multiple of the look's own; 0 for none.

## `OneIcon`

An icon with round lines.

`OneIcon(icon, …)`

- `OneIconData icon`: The icon.
- `double? size`: Its size; the `IconTheme`'s when null.
- `Color? color`: Its colour; the `IconTheme`'s when null.
- `double? weight`: How thick its lines are, in the units of its box; 1.75 when null, and finer where a part shows it large.
- `String? semanticLabel`: The name for a screen reader.
- `bool? applyTextScaling`: Whether it grows with the reader's text size; the `IconTheme`'s when null (in One UI's own theme, it does).

## Its pieces

`OneGlass(…)`

- `Color? tint`: The colour of these pieces; each one's own when null.
- `double? through`: How much of what lies behind comes through; 0 for none.
- `double? blur`: How far what lies behind is blurred.
- `double? vividness`: How strong the colours behind come through; at 0 as they are.
- `double? edge`: How bright the thin line on their edge is; 0 for none.

`OneGlow(…)`

- `Color? color`: The colour where it is strongest; made from the accent when null.
- `Color? page`: The colour of the page it lies on; the theme's when null.
- `Alignment place = const Alignment(0, 0.54)`: Where on the page it is strongest.

`OneIconData(path, …)`

- `String path`: The SVG path data.
- `Size box = const Size(24, 24)`: The box the path lies in.
- `bool directional = false`: Whether it points along the reading direction, and is mirrored from right to left.
- `bool filled = false`: Whether it is a shape and not lines.
