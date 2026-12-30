# Page

## `AntApp`

The app itself: theme, dark theme, page motion, messages. AntApp.router takes a router.

`AntApp(…)`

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
- `AntThemeData? theme`: The light theme; `AntThemeData.light` when null.
- `AntThemeData? darkTheme`: The dark theme; `AntThemeData.dark` when null.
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
- `ScrollBehavior scrollBehavior = const AntScrollBehavior()`: How the app's scroll views scroll.

`AntApp.router(…)`: An app whose pages a router chooses: `routerConfig`, or a `routerDelegate` with what it needs. Also takes `RouterConfig<Object>? routerConfig`, `RouteInformationProvider? routeInformationProvider`, `RouteInformationParser<Object>? routeInformationParser`, `RouterDelegate<Object>? routerDelegate`, `BackButtonDispatcher? backButtonDispatcher`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers`.

## `AntHost`

Round every page of an app that stands on another app widget.

`AntHost(…)`

- `required Widget child`: The app's pages.
- `AntThemeData? theme`: The light theme; `AntThemeData.light` when null.
- `AntThemeData? darkTheme`: The dark theme; `AntThemeData.dark` when null.
- `Brightness? brightness`: Light or dark; null follows the platform.
- `ScrollBehavior scrollBehavior = const AntScrollBehavior()`: How the scroll views in it scroll.

## `AntPageRoute`

Pushes a page.

`AntPageRoute<T>(…)`

- `required WidgetBuilder builder`
- `RouteSettings? settings`
- `bool maintainState = true`
- `bool fullscreenDialog = false`: Whether this page route is a full-screen dialog.
- `bool allowSnapshotting = true`
- `bool? requestFocus`

## `AntPage`

A page in a router's list of pages.

`AntPage<T>(…)`

- `required Widget child`: The screen the page shows.
- `bool maintainState = true`: Whether the route keeps its screen's state while another covers it (`ModalRoute.maintainState`).
- `bool fullscreenDialog = false`: Whether the page is a full-screen dialog: it takes no swipe back, and the page under it does not move as it comes in (`PageRoute.fullscreenDialog`).
- `bool allowSnapshotting = true`: Whether the route may be drawn from a snapshot while it transitions (`ModalRoute.allowSnapshotting`).
- `bool canPop = true`: When false, blocks the associated route from being popped.
- `PopInvokedWithResultCallback<T> onPopInvoked = _defaultPopInvokedHandler`: Called after a pop on the associated route was handled.
- `String? name`: The name of the route (e.g., "/settings").
- `Object? arguments`: The arguments passed to this route.

## `AntMenu`

The app's places in an AntSider, or along the top.

`AntMenu<T>(…)`

- `required List<AntMenuItem<T>> items`: The places, in order.
- `required T? value`: The one that shows; null for none.
- `required ValueChanged<T>? onChanged`: Called with the place chosen; null turns the menu off.
- `AntMenuMode mode = AntMenuMode.inline`: How it lies.
- `bool collapsed = false`: Whether only its icons show, in a column 80 wide.
- `bool? dark`: Whether it has white words on `AntColors.sider`; when null, it is as the `AntSider` round it, on the same ground, and light where there is none.
- `Set<T>? initiallyOpen`: The names whose places show at first; those over `value` when null.
- `String? semanticLabel`: The name for a screen reader.

## `AntNavBarAction`

An icon to press in an AntNavBar.

`AntNavBarAction(…)`

- `required Widget icon`: The icon.
- `Widget? label`: Words beside it.
- `required String semanticLabel`: The name for a screen reader.
- `required VoidCallback? onPressed`: Called on a press; null turns it off.
- `FocusNode? focusNode`: The focus node; null creates one.

## `showAntConfirm`

Asks before something is done that can't be undone; gives true, false or null.

`showAntConfirm(…)` gives `Future<bool?>`: Asks something that has to be answered before anything else: true once its main button is pressed, false for Cancel, null where the reader went back.

- `required BuildContext context`
- `required Widget title`
- `Widget? content`
- `String? okLabel`
- `String? cancelLabel`
- `AntConfirmType type = AntConfirmType.confirm`
- `bool danger = false`
- `String? semanticLabel`

## `AntActionBar`

What can be done with the rows that are chosen, at the foot of a table.

`AntActionBar(…)`

- `required int count`: How many rows are chosen; the bar is gone at 0.
- `required String Function(int) label`: Says how many there are.
- `required VoidCallback onClear`: Lets the rows go.
- `List<Widget> actions = const []`: Buttons at its end.
- `String? clearLabel`: What a screen reader calls the cross; the localized "Close" when null.
- `required Widget child`: The table or the list it lies over.

## Its pieces

`AntConfirmType`: `confirm`, `info`, `success`, `warning`, `error`

`AntMenuItem<T>(…)`

- `required T? value`: What it stands for.
- `required String label`: Its words.
- `Widget? icon`: An icon before them.
- `Widget? extra`: What stands at the row's end, usually how many things are there.
- `bool danger = false`: Whether it destroys something.
- `bool enabled = true`: Whether it can be chosen.
- `List<AntMenuItem<T>>? children`: The places under it.

`AntMenuItem<T>.group(…)`: A quiet name over the `children`. Without `value`, `icon`, `extra`, `danger`, `enabled`.

`AntMenuMode`: `inline`, `horizontal`
