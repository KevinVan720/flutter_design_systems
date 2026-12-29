# Page

## `NeumorphicApp`

The app itself: the look in light and dark mode, page motion, toasts.

`NeumorphicApp(…)`

- `GlobalKey<NavigatorState>? navigatorKey`: The key of the app's navigator, to push from outside the tree.
- `Widget? home`: The app's first page, at `/`.
- `Map<String, Widget Function(BuildContext)>? routes = const <String, WidgetBuilder>{}`: The app's named pages, each pushed with the look's page change.
- `String? initialRoute`: The first route the navigator shows.
- `RouteFactory? onGenerateRoute`: Builds a route `routes` does not name.
- `InitialRouteListFactory? onGenerateInitialRoutes`: Builds the first routes from `initialRoute`.
- `RouteFactory? onUnknownRoute`: Builds the route for a name nothing else built.
- `List<NavigatorObserver>? navigatorObservers = const <NavigatorObserver>[]`: Observers of the app's navigator.
- `TransitionBuilder? builder`: What stands between Neumorphism and the app's navigator or router (a provider, a banner): it is built under the theme, so it reads the look.
- `String? title`: The app's one-line name for the task switcher; `onGenerateTitle` gives it in the reader's language.
- `GenerateAppTitle? onGenerateTitle`: The title in the language in force, built under the localizations.
- `NotificationListenerCallback<NavigationNotification>? onNavigationNotification`: What happens when a navigator under the app says whether it can pop, as `WidgetsApp.onNavigationNotification`.
- `Color? color`: The app's colour in the task switcher; null is the light theme's accent.
- `NeumorphicThemeData? theme`: The theme in light mode; null is Neumorphism's own, `NeumorphicThemeData.porcelain` (an app's own colours: `NeumorphicThemeData.from`).
- `NeumorphicThemeData? darkTheme`: The theme in dark mode; null is Porcelain in dark mode.
- `Brightness? brightness`: Pins the appearance; null follows the platform's light or dark.
- `NeumorphicDensity? density`: How tight the controls stand, in light and dark mode; null keeps the theme's own (the platform's: compact with a pointer, standard on touch).
- `RawShapeScheme? shapeScheme`: The corners and the depth, in light and dark mode; null keeps the theme's own.
- `Locale? locale`: The language the app is in; null follows the device, as resolved against `supportedLocales`.
- `Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates`: The app's own text and the languages it adds. ui_core's text and Neumorphism's come after them, so the app's own translations win.
- `LocaleListResolutionCallback? localeListResolutionCallback`: Picks the language from the device's list, as `WidgetsApp.localeListResolutionCallback`.
- `LocaleResolutionCallback? localeResolutionCallback`: Picks the language from the device's first, as `WidgetsApp.localeResolutionCallback`.
- `Iterable<Locale> supportedLocales = const <Locale>[Locale('en', 'US')]`: The languages the app is in, the first the fallback (`RawWidgetsLocalizations.supportedLocales` for every language ui_core speaks).
- `bool showPerformanceOverlay = false`: Shows Flutter's performance overlay.
- `bool showSemanticsDebugger = false`: Shows what a screen reader reads, over the app.
- `bool debugShowCheckedModeBanner = true`: Shows the DEBUG banner in a debug build.
- `Map<ShortcutActivator, Intent>? shortcuts`: The app's key presses over the defaults, as `WidgetsApp.shortcuts`.
- `Map<Type, Action<Intent>>? actions`: The app's actions over the defaults, as `WidgetsApp.actions`.
- `String? restorationScopeId`: The id of the app's restoration scope; null restores nothing.
- `ScrollBehavior? scrollBehavior`: How the app's scroll views scroll and show their bars; null is the look's (`NeumorphicScrollBehavior`).

`NeumorphicApp.router(…)`: An app whose pages a `Router` holds: `routerConfig` (a go_router), or `routerDelegate` with its parser and provider. Also takes `RouteInformationProvider? routeInformationProvider`, `RouteInformationParser<Object>? routeInformationParser`, `RouterDelegate<Object>? routerDelegate`, `BackButtonDispatcher? backButtonDispatcher`, `RouterConfig<Object>? routerConfig`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers`.

## `NeumorphicScaffold`

Every page: its bar, its scrolling body, its footer with the main act.

`NeumorphicScaffold(…)`

- `required Widget body`: The main page content.
- `Widget? topBar`: Usually `NeumorphicAppBar`: a pushed page's way back and title, a root's page head.
- `Widget? footer`: What stands fixed at a pushed page's foot (the one action).
- `bool scroll = true`: False: `body` takes the height left and scrolls itself.
- `bool fullBleed = false`: `body` takes the page's whole width, with no column and no inset.
- `ScrollController? scrollController`: An optional externally owned controller for the page scroll view.
- `List<Widget> rail = const []`: What this page stands on the sidebar, under the nav: `NeumorphicRailSet`s.
- `List<Widget> railFoot = const []`: What stands at the sidebar's foot, at the bottom of the wall.
- `Widget? railAction`: A wide action above the nav, on the sidebar.
- `Widget? lead`: What stands in the brand's place at a phone root's top (under a `NeumorphicAppShell`, the shell's header's place): a way back, on a page that's a root of its tab and also a child of another.
- `List<Widget> actions = const []`: At the end of a phone root's top, by the brand or the shell's header: a chip, monograms, a round key.
- `double maxWidth = neumorphicPageMaxWidth`: How wide the page grows, its margins included: on a wider window it stands centred at this width, and a pushed page's `topBar` and the `footer`'s actions line up with it.

## `NeumorphicPageRoute`

Pushes a page.

`NeumorphicPageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the page.
- `RouteSettings? settings`
- `bool? requestFocus`
- `bool maintainState = true`
- `bool fullscreenDialog = false`: Whether this page route is a full-screen dialog.
- `bool allowSnapshotting = true`
- `bool barrierDismissible = false`

## `NeumorphicDestination`

One place of the app shell.

`NeumorphicDestination(…)`

- `required Widget label`: Its name, and what a screen reader calls it.
- `required Widget icon`: Its icon.
- `Widget? selectedIcon`: Its icon while it is the destination shown; null: `icon`.
- `bool enabled = true`: Whether it can be chosen; one out of use is skipped by the arrows.

## `NeumorphicSections`

The parts of a page under each other, at the distance their shadows need.

`NeumorphicSections(…)`

- `required List<Widget> children`: The content widgets, in reading order.
- `double gap = 28`: Space between adjacent children, in logical pixels.

## `NeumorphicRow`

Parts beside each other on 12 columns; under each other on a phone.

`NeumorphicRow(…)`

- `required List<int> spans`: Each child's share of the row, in columns of the 12-column grid when they add up to 12; a child without one takes 1.
- `required List<Widget> children`: The content widgets, in reading order.
- `NeumorphicWindow? from`: Below the desk, the narrowest the row itself may be, as a window class of its own width, for its sections to sit side by side: `NeumorphicWindow.medium` for a list beside the item it opens, so a tablet's page (600 wide and up, past its rail) shows both and a choice never changes a pane below the fold, while a narrower one stacks rather than squeeze each section under a phone's column.

## `NeumorphicPageHead`

A page's title with a small line over and under it.

`NeumorphicPageHead(…)`

- `required Widget title`: The primary heading.
- `Widget? overline`: Short text displayed above the main heading.
- `Widget? subtitle`: Supporting text displayed below the main heading.
- `Widget? trailing`: At the head's end, on a desktop and a phone alike.
- `List<Widget> chips = const []`: Small raised facts under the title.

## `NeumorphicWallSet`

A heading and its parts set straight on the wall, with no slab behind them.

`NeumorphicWallSet(…)`

- `Widget? title`: The primary heading.
- `Widget? subtitle`: Secondary information displayed beside the heading.
- `Widget? trailing`: Optional content at the end of the section heading.
- `required Widget child`: The content placed inside this component.
- `double gap = 14`: Space between adjacent children, in logical pixels.

## Its pieces

`NeumorphicDensity(…)`

- `double horizontal = 0`: The horizontal step.
- `double vertical = 0`: The vertical step.

`NeumorphicWindow`: `compact`, `medium`, `expanded`, `large`
