# Page

## `RetroDesktopApp`

The whole app, with light and dark mode, the desktop and toasts.

`RetroDesktopApp(…)`

- `GlobalKey<NavigatorState>? navigatorKey`
- `Widget? home`
- `Map<String, Widget Function(BuildContext)> routes = const <String, WidgetBuilder>{}`: The pages by name, each in a `RetroDesktopPageRoute`.
- `String? initialRoute`
- `RouteFactory? onGenerateRoute`
- `InitialRouteListFactory? onGenerateInitialRoutes`
- `RouteFactory? onUnknownRoute`
- `NotificationListenerCallback<NavigationNotification>? onNavigationNotification`
- `List<NavigatorObserver> navigatorObservers = const <NavigatorObserver>[]`
- `TransitionBuilder? builder`: Builds what goes around all pages, such as a provider; it can read the theme.
- `String? title`
- `GenerateAppTitle? onGenerateTitle`
- `Color? color`: The app's colour in the task switcher; null takes the theme's accent colour.
- `RetroDesktopThemeData? theme`: The light theme; null makes it from `palette`.
- `RetroDesktopThemeData? darkTheme`: The dark theme; null makes it from `palette`.
- `RawNamedPalette? palette`: The palette of the themes you don't give; null takes `RetroDesktopThemeData.defaultPalette`.
- `Brightness? brightness`: Whether the app is light or dark; null follows the device.
- `TargetPlatform? platform`: The platform the components behave like; null takes the device's.
- `RetroDesktopDensity? density`: How much space there is in the themes you don't give; null follows the device.
- `Duration duration = Duration.zero`: How long the change to another theme takes; it is immediate by default.
- `Locale? locale`
- `Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates`: The texts of the app and of other packages.
- `LocaleListResolutionCallback? localeListResolutionCallback`
- `LocaleResolutionCallback? localeResolutionCallback`: As `WidgetsApp.localeResolutionCallback`; `localeListResolutionCallback` is asked first.
- `Iterable<Locale> supportedLocales = const <Locale>[Locale('en', 'US')]`: The languages of the app.
- `bool showPerformanceOverlay = false`: Whether to show Flutter's performance overlay.
- `bool showSemanticsDebugger = false`: Whether to show what a screen reader reads.
- `bool debugShowCheckedModeBanner = true`
- `Map<ShortcutActivator, Intent>? shortcuts`
- `Map<Type, Action<Intent>>? actions`
- `String? restorationScopeId`
- `ScrollBehavior? scrollBehavior`: How the app scrolls; null takes `RetroDesktopScrollBehavior`.

`RetroDesktopApp.router(…)`: An app with a router, such as go_router: `routerConfig`, or `routerDelegate` with its parser and provider. Also takes `RouteInformationProvider? routeInformationProvider`, `RouteInformationParser<Object>? routeInformationParser`, `RouterDelegate<Object>? routerDelegate`, `BackButtonDispatcher? backButtonDispatcher`, `RouterConfig<Object>? routerConfig`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers`.

## `RetroDesktopScaffold`

A page with its bar and its windows.

`RetroDesktopScaffold(…)`

- `required Widget body`: The content.
- `Widget? appBar`: Usually a `RetroDesktopAppBar`, with the page's title and its buttons.
- `Widget? footer`: What stays at the bottom of the page, such as a Save button.
- `bool scroll = true`: Whether the page scrolls; if false, `body` fills the height and scrolls itself.
- `bool fullBleed = false`: Whether `body` takes the whole width, without a window around it.
- `ScrollController? scrollController`: Scrolls the page from your code.
- `String? initials`: The initials of the user, at the end of the page's bar.
- `List<RetroDesktopUtility> utility = const []`: Small facts at the end of the page's bar.

## `RetroDesktopDesktop`

A page of several windows.

`RetroDesktopDesktop(…)`

- `required List<RetroDesktopWindowColumn> tiles`: The columns with the windows.
- `String? active`: The title of the active window; without one, or with a title that no window has, the first is active.
- `bool whole = false`: Whether a large widget in the active window, such as a `RetroDesktopBigFigure`, keeps its size on a phone.
- `Widget? marks`: Icons at the end of the desktop, such as `RetroDesktopDeskIcon`s.
- `Widget? strip`: The bar at the bottom of the screen, a `RetroDesktopDeskStrip`.
- `List<String> phoneOrder = const []`: The titles of the windows in the order for a phone; the others follow.

## `RetroDesktopWindow`

A window with a title bar; each section of a page is one.

`RetroDesktopWindow(…)`

- `required Widget title`: The title.
- `required Widget child`: What is in the window.
- `Widget? icon`: The icon before the title.
- `Widget? info`: What is at the start of the line below the title bar, such as "24 items".
- `Widget? infoEnd`: What is at the end of that line.
- `Widget? infoFlag`: A flag in that line, before `infoEnd`.
- `Widget? toolbar`: The buttons below the title bar: a `RetroDesktopToolbar`.
- `List<Widget> status = const []`: Facts at the bottom of the window.
- `Widget? statusAction`: A small button at the bottom of the window.
- `EdgeInsetsGeometry? padding`: The space around `child`; null takes 12, or none for a widget that fills the window.
- `VoidCallback? onClose`: Called when the close button is pressed; null shows no such button.
- `bool fills = false`: Whether `child` takes the height of the window and scrolls itself.

## `RetroDesktopWindowColumn`

Windows below each other in a column of the desktop.

`RetroDesktopWindowColumn(…)`

- `required int span`: How many of the 12 columns it takes.
- `required List<Widget> windows`: The windows below each other; the last one takes the height that is left.
- `List<RetroDesktopWindowColumn> under = const []`: More columns below the windows, beside each other.

## `RetroDesktopWell`

The white panel for what is read and written.

`RetroDesktopWell(…)`

- `required Widget child`: What is in it.
- `EdgeInsetsGeometry? padding`: The space around `child`; null takes none.

## `RetroDesktopPageRoute`

Opens a page with the `Navigator`.

`RetroDesktopPageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the page.
- `RouteSettings? settings`: The settings for this route.
- `bool fullscreenDialog = false`: Whether this page route is a full-screen dialog.
- `bool maintainState = true`: Whether the route should remain in memory when it is inactive.

## `RetroDesktopNavItem`

A page of the app's navigation.

`RetroDesktopNavItem(…)`

- `required String label`: Its label.
- `required String short`: A shorter label for the bar at the bottom of a phone.
- `required Widget icon`: Its icon.
- `VoidCallback? onPressed`: Called when pressed; null disables it.
- `String? badgeLabel`: A number or a state that a screen reader adds to the label.

## `RetroDesktopDeskIcon`

An icon on the desktop that opens something.

`RetroDesktopDeskIcon(name, …)`

- `String name`: Its name.
- `required Widget art`: Its picture, about 48 wide and high.
- `bool selected = false`: Whether it is selected.
- `VoidCallback? onPressed`: Called when it is selected.
- `VoidCallback? onOpen`: Called when it is opened.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## `RetroDesktopSurface`

A raised panel, for something of your own that can be pressed.

`RetroDesktopSurface(…)`

- `required Widget child`: What is in it.
- `EdgeInsetsGeometry padding = const EdgeInsets.all(RetroDesktopSpacing.s12)`: The space around `child`.
- `bool selected = false`: Whether it is selected.
- `bool pressed = false`: Whether it looks pressed.
- `bool floating = false`: Whether it has a shadow.
- `VoidCallback? onPressed`: Called when pressed; null disables it.
- `String? semanticLabel`: The name for a screen reader.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## `RetroDesktopFlag`

A black label for what can't wait.

`RetroDesktopFlag(label, …)`

- `Widget label`: The label.
- `Widget? icon`: The icon before it.

## `RetroDesktopDeskStrip`

Small facts at the bottom of a desktop.

`RetroDesktopDeskStrip(…)`

- `required List<RetroDesktopStripItem> items`: The facts.

## Its pieces

`RetroDesktopDensity(share)`

- `double share`: What the usual space is multiplied by.

`RetroDesktopStripItem(text, …)`

- `String text`: Its text.
- `Widget? icon`: Its icon.
- `bool highlighted = false`: Whether it is highlighted.

`RetroDesktopUtility(text, …)`

- `String text`: Its text.
- `Widget? icon`: Its icon.
- `bool highlighted = false`: Whether the icon has the accent colour.
