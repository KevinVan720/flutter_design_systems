# Page

## `RetroDesktopApp`

The app itself: Retro Desktop in light and dark mode, the desk, the notices.

`RetroDesktopApp(…)`

- `GlobalKey<NavigatorState>? navigatorKey`
- `Widget? home`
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
- `Color? color`: The app's colour in the platform's task switcher; the theme's highlight when null.
- `RetroDesktopThemeData? theme`: The theme in light mode; `palette`'s in light mode when null.
- `RetroDesktopThemeData? darkTheme`: The theme in dark mode; `palette`'s in dark mode when null.
- `RawNamedPalette? palette`: The palette both appearances are built from: `RetroDesktopThemeData.defaultPalette` or one of the app's own; null: the default.
- `Brightness? brightness`: Light or dark, whatever the device says; by the device when null.
- `TargetPlatform? platform`: The platform whose behaviour the parts follow, as `RetroDesktopHost.platform`; null follows the device's.
- `RetroDesktopDensity? density`: How much space the parts take in the themes built from `palette`; by the platform when null.
- `Duration duration = Duration.zero`: How long a change of appearance or palette takes; at once by default.
- `Locale? locale`
- `Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates`
- `LocaleListResolutionCallback? localeListResolutionCallback`
- `LocaleResolutionCallback? localeResolutionCallback`: Chooses the app's locale from the device's first preferred one and `supportedLocales`, as `WidgetsApp.localeResolutionCallback` does; `localeListResolutionCallback` is asked first.
- `Iterable<Locale> supportedLocales = const <Locale>[Locale('en', 'US')]`
- `bool showPerformanceOverlay = false`: Shows Flutter's performance overlay over the app, as `WidgetsApp.showPerformanceOverlay` does.
- `bool showSemanticsDebugger = false`: Shows what the app tells a screen reader in place of its pixels, as `WidgetsApp.showSemanticsDebugger` does.
- `bool debugShowCheckedModeBanner = true`
- `Map<ShortcutActivator, Intent>? shortcuts`
- `Map<Type, Action<Intent>>? actions`
- `String? restorationScopeId`
- `ScrollBehavior? scrollBehavior`: How the app's lists scroll; `RetroDesktopScrollBehavior` when null.

`RetroDesktopApp.router(…)`: An app on a `Router`: `routerConfig` (a go_router's, say), or `routerDelegate` with `routeInformationParser` and `routeInformationProvider`. Also takes `RouteInformationProvider? routeInformationProvider`, `RouteInformationParser<Object>? routeInformationParser`, `RouterDelegate<Object>? routerDelegate`, `BackButtonDispatcher? backButtonDispatcher`, `RouterConfig<Object>? routerConfig`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers`.

## `RetroDesktopScaffold`

Every page: its bar, and its body in a window on a desktop.

`RetroDesktopScaffold(…)`

- `required Widget body`: The main content shown beneath the heading.
- `Widget? appBar`: Usually a `RetroDesktopAppBar`: the title of the window a plain `body` goes in, and a pushed page's way back.
- `Widget? footer`: What stands fixed at a pushed page's foot: the one action.
- `bool scroll = true`: False: `body` takes the height left and scrolls itself.
- `bool fullBleed = false`: `body` takes the page's whole width, with no window and no inset.
- `ScrollController? scrollController`: An optional externally owned scroll controller.
- `String? initials`: The account's two letters, at the menu bar's end (under a `RetroDesktopAppShell` on a desk, at the end of the page's own bar; the shell's `RetroDesktopAppShell.initials` stand in its menu bar).
- `List<RetroDesktopUtility> utility = const []`: Small facts at the menu bar's end (under a `RetroDesktopAppShell` on a desk, at the end of the page's own bar).

## `RetroDesktopDesktop`

A page of several windows on the desk.

`RetroDesktopDesktop(…)`

- `required List<RetroDesktopWindowColumn> tiles`: The tile groups arranged on the desktop.
- `String? active`: The title of the one active window.
- `bool whole = false`: A star in the active window keeps its whole form on a phone.
- `Widget? marks`: Caller-supplied desktop marks: in the rail at a desktop's right; on a phone only with `whole`, as the page's sign-off.
- `Widget? strip`: A `RetroDesktopDeskStrip`, flush to the screen's edge under the windows.
- `List<String> phoneOrder = const []`: Titles in the order a phone stacks them; the rest follow.

## `RetroDesktopWindow`

One window: each part of a page is one.

`RetroDesktopWindow(…)`

- `required Widget title`: The heading displayed above the content.
- `required Widget child`: The widget displayed inside this part.
- `Widget? icon`: The glyph shown with the content.
- `Widget? info`: The count at the start of the strip under the title bar.
- `Widget? infoEnd`: The text at the end of the strip under the title bar.
- `Widget? infoFlag`: An inverted chip in the strip under the title bar, before `infoEnd`.
- `Widget? toolbar`: A `RetroDesktopToolbar`.
- `List<Widget> status = const []`: The foot's facts, split by a rule; `*words*` go to the full text colour.
- `Widget? statusAction`: A small `RetroDesktopButton` in the foot.
- `EdgeInsetsGeometry? padding`: In place of the 12 a window gives a child that isn't flush.
- `VoidCallback? onClose`: Closes the window: its close box is drawn only with it (a window that can't close draws none, as the period's).
- `bool fills = false`: Whether `child` scrolls itself: it takes the height the window is given and has none of its own.

## `RetroDesktopWindowColumn`

Windows under each other in one column of the desk.

`RetroDesktopWindowColumn(…)`

- `required int span`: The number of grid columns occupied by this item.
- `required List<Widget> windows`: The windows arranged on the desktop.
- `List<RetroDesktopWindowColumn> under = const []`: The content placed below the main pane.

## `RetroDesktopWell`

The sunken white box that holds what people read and write.

`RetroDesktopWell(…)`

- `required Widget child`: The widget displayed inside this part.
- `EdgeInsetsGeometry? padding`: Insets around the content.

## `RetroDesktopPageRoute`

Pushes a page.

`RetroDesktopPageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the page.
- `RouteSettings? settings`
- `bool fullscreenDialog = false`: Whether this page route is a full-screen dialog.
- `bool maintainState = true`

## `RetroDesktopNavItem`

One place of the app shell.

`RetroDesktopNavItem(…)`

- `required String label`: The name in the menu bar.
- `required String short`: The shorter name under the icon in the strip.
- `required Widget icon`: The glyph shown with the content.
- `VoidCallback? onPressed`
- `String? badgeLabel`: An optional count or status announced with the action.

## `RetroDesktopDeskIcon`

An icon on the desk for a place of the app.

`RetroDesktopDeskIcon(name, …)`

- `String name`: Its name, on the plate under the drawing.
- `required Widget art`: The drawing, about 48 square.
- `bool selected = false`: Whether it is the selected icon: its name takes the highlight.
- `VoidCallback? onPressed`: Selects it: one press.
- `VoidCallback? onOpen`: Opens it: a second press soon after the first, Return, or on a phone one press.
- `FocusNode? focusNode`
- `bool autofocus = false`

## `RetroDesktopSurface`

A bevelled plate for something of your own that is pressed.

`RetroDesktopSurface(…)`

- `required Widget child`: The widget displayed inside this part.
- `EdgeInsetsGeometry padding = const EdgeInsets.all(RetroDesktopSpacing.s12)`: Insets around the content.
- `bool selected = false`: Whether the part represents the current selection.
- `bool pressed = false`: Whether the surface is drawn in its pressed state.
- `bool floating = false`: Whether this surface draws its raised shadow.
- `VoidCallback? onPressed`
- `String? semanticLabel`: The visible or accessible name of this part.
- `FocusNode? focusNode`
- `bool autofocus = false`

## `RetroDesktopFlag`

A dark chip for what cannot wait.

`RetroDesktopFlag(label, …)`

- `Widget label`: The visible or accessible name of this part.
- `Widget? icon`: A glyph before the text, usually an `Icon`, in their colour and growing with them.

## `RetroDesktopDeskStrip`

A desktop's small live facts at the screen's foot.

`RetroDesktopDeskStrip(…)`

- `required List<RetroDesktopStripItem> items`: The items displayed in their supplied order.

## Its pieces

`RetroDesktopDensity(share)`

- `double share`: The share of the look's own space: 1 is `standard`.

`RetroDesktopStripItem(text, …)`

- `String text`: The text displayed by this part.
- `Widget? icon`: The glyph shown with the content.
- `bool highlighted = false`: Whether this item receives the active highlight.

`RetroDesktopUtility(text, …)`

- `String text`: The text displayed by this part.
- `Widget? icon`: Its glyph, usually an `Icon`, at 15 in the menu bar's text colour (or the highlight's).
- `bool highlighted = false`: Whether this item receives the active highlight.
