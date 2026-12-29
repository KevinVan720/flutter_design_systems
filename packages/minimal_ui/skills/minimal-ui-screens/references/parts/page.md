# Page

## `MinimalApp`

The app itself: Minimal in light and dark mode, page motion, toasts.

`MinimalApp(…)`

- `GlobalKey<NavigatorState>? navigatorKey`: The key of the app's navigator, to push from outside the tree.
- `Widget? home`: The app's first page, at `/`.
- `Map<String, Widget Function(BuildContext)>? routes = const <String, WidgetBuilder>{}`: The app's named pages, each pushed with Minimal's page change.
- `String? initialRoute`: The first route the navigator shows.
- `RouteFactory? onGenerateRoute`: Builds a route `routes` does not name.
- `InitialRouteListFactory? onGenerateInitialRoutes`: Builds the first routes from `initialRoute`.
- `RouteFactory? onUnknownRoute`: Builds the route for a name nothing else built.
- `List<NavigatorObserver>? navigatorObservers = const <NavigatorObserver>[]`: Observers of the app's navigator.
- `TransitionBuilder? builder`: What stands between Minimal and the app's navigator or router (a bloc's provider, a banner): it is built under the theme, so it reads Minimal.
- `String? title`: The app's one-line name for the task switcher; `onGenerateTitle` gives it in the reader's language.
- `GenerateAppTitle? onGenerateTitle`: The title in the language in force, built under the localizations.
- `NotificationListenerCallback<NavigationNotification>? onNavigationNotification`: What happens when a navigator under the app says whether it can pop, as `WidgetsApp.onNavigationNotification`.
- `Color? color`: The app's colour in the task switcher; null is the light theme's accent.
- `MinimalThemeData? light`: The theme in light mode; null is Minimal's own, `MinimalThemeData.standard` (an app's own colours: `MinimalThemeData.from`).
- `MinimalThemeData? dark`: The theme in dark mode; null is Minimal's own, `MinimalThemeData.standard`.
- `Brightness? brightness`: Pins the appearance; null follows the platform's light or dark.
- `MinimalDensity? density`: The density of both appearances, at every window width; null keeps each theme's own (standard on a phone, compact on a desktop).
- `MinimalThemeData Function(MinimalThemeData)? customize`: What the app changes in both appearances' themes: its own corners, its type (`MinimalHost.customize`).
- `Locale? locale`: The language the app is in; null follows the device, as resolved against `supportedLocales`.
- `Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates`: The app's own words and the languages it adds. ui_core's words for Minimal's parts and Flutter's widgets words, in ui_core's languages (`RawWidgetsLocalizations.delegates`), come after them.
- `LocaleListResolutionCallback? localeListResolutionCallback`: Picks the language from the device's list, as `WidgetsApp.localeListResolutionCallback`.
- `LocaleResolutionCallback? localeResolutionCallback`: Picks the language from the device's first, as `WidgetsApp.localeResolutionCallback`.
- `Iterable<Locale> supportedLocales = const <Locale>[Locale('en', 'US')]`: The languages the app is in, the first the fallback.
- `bool showPerformanceOverlay = false`: Shows Flutter's performance overlay.
- `bool showSemanticsDebugger = false`: Shows what a screen reader reads, over the app.
- `bool debugShowCheckedModeBanner = true`: Shows the DEBUG banner in a debug build.
- `Map<ShortcutActivator, Intent>? shortcuts`: The app's key presses over the defaults, as `WidgetsApp.shortcuts`.
- `Map<Type, Action<Intent>>? actions`: The app's actions over the defaults, as `WidgetsApp.actions`.
- `String? restorationScopeId`: The id of the app's restoration scope; null restores nothing.
- `ScrollBehavior? scrollBehavior`: How the app's scroll views scroll and show their bars; null is Minimal's (`MinimalScrollBehavior`).

`MinimalApp.router(…)`: An app whose pages a `Router` holds: `routerConfig` (a go_router), or `routerDelegate` with its parser and provider. Also takes `RouteInformationProvider? routeInformationProvider`, `RouteInformationParser<Object>? routeInformationParser`, `RouterDelegate<Object>? routerDelegate`, `BackButtonDispatcher? backButtonDispatcher`, `RouterConfig<Object>? routerConfig`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers`.

## `MinimalScaffold`

Every page: its top bar, its body, its footer for the page's buttons.

`MinimalScaffold(…)`

- `required Widget body`: The page's content.
- `Widget? topBar`: Usually a `MinimalAppBar`.
- `Widget? footer`: Docked above the bottom edge on a phone (a sticky action, a `MinimalActionBar`); from the compact width up it follows the content and docks only when the content fills the pane.
- `Widget? floating`: A control floating over the body's bottom-trailing corner, the gutter in from the edge and `MinimalChromeMetrics.floatingGap` above the safe area (on a nav root, above the shell's bar).
- `bool scroll = true`: Wrap the body in a scroll view with `padding`.
- `EdgeInsetsGeometry? padding`: The body padding in scroll mode; `MinimalInsets.screen` by default.
- `bool fullBleed = false`: The body owns the top edge and runs behind the status bar (a hero, a canvas).
- `double? maxWidth`: The widest the page's column grows, its padding included: the body, the `topBar`'s title and actions and the `footer`'s content stand in it, centred in the pane; the bar's and the footer's hairlines still span the page.

## `MinimalPageRoute`

Pushes a page.

`MinimalPageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the page.
- `RouteSettings? settings`
- `bool? requestFocus`
- `bool maintainState = true`
- `bool fullscreenDialog = false`: Whether this page route is a full-screen dialog.
- `bool allowSnapshotting = true`
- `bool barrierDismissible = false`

## `MinimalNavItem`

One place of the app shell.

`MinimalNavItem(icon, label)`

- `Widget icon`: Its glyph.
- `String? label`: The label printed under the glyph; null only for `MinimalNavItem.iconOnly`.

`MinimalNavItem.iconOnly(…)`: A tab that prints only its glyph; a screen reader still hears `semanticLabel`. Also takes `required String semanticLabel`, `MinimalBackground background = MinimalBackground.surface`. Without `label`.

`MinimalNavItem.media(…)`: A tab whose root stands on the media background: while it is selected the shell draws its bar in the dark colours and the root ends at the bar's top.

## `MinimalSection`

A region of a page with its small heading, for what isn't a list.

`MinimalSection(…)`

- `required String title`: The heading, in sentence case: the section prints it upper-cased.
- `required Widget child`: Its content.
- `Widget? count`: A figure beside the heading's end, in mono: `2/3`, `71 / 84`, `6`.
- `Widget? actionLabel`: Trailing text action, e.g. "View all".
- `VoidCallback? onAction`: The header's text action's press.
- `bool gutter = false`: Inset the header to the rows of a full-bleed list: `MinimalChromeMetrics.gutter` on the page, `MinimalCard.rowInsetOf` in a card.

## `MinimalActionBar`

A strip at a page's foot with a sum or a count beside the one act.

`MinimalActionBar(…)`

- `Widget? label`: What the action says; null with `action`.
- `Widget? summary`: The summary's figure — a total, a count, a time — printed in the mono `MinimalThemeData.figure`.
- `Widget? detail`: The quiet prose line under the `summary`.
- `Widget? summaryContent`: A composed summary in place of `summary` and `detail`.
- `Widget? action`: A composed action in place of the built-in button.
- `VoidCallback? onPressed`: Runs the action; null disables it.
- `bool busy = false`: Busy state for the built-in button; a custom action owns its state.
- `Widget? busyLabel`: Set while the action runs: the button says it, with a spinner, and takes no presses.
- `bool floating = false`: Whether it stands on its own bordered card over the body, rather than on the screen's footer band.

## `MinimalLayout`

The widths the layout changes at, and how wide a page's content stands.

## Its pieces

`MinimalBackground`: `surface`, `media`

`MinimalDensity(…)`

- `double horizontal = 0`: The horizontal step.
- `double vertical = 0`: The vertical step.
