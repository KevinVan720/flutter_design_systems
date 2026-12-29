# Page

## `CyberdeckApp`

The app itself: theme, dark theme, toasts, page motion.

`CyberdeckApp(…)`

- `GlobalKey<NavigatorState>? navigatorKey`: The key of the app's `Navigator`, to push from outside the tree.
- `Widget? home`: The first page, at `/`.
- `Map<String, Widget Function(BuildContext)> routes = const <String, WidgetBuilder>{}`: The pages by name; each is pushed with Cyberdeck's page change.
- `String? initialRoute`: The name of the first page shown.
- `RouteFactory? onGenerateRoute`: Makes the route for a name `routes` does not hold.
- `InitialRouteListFactory? onGenerateInitialRoutes`: Makes the first routes from `initialRoute`.
- `RouteFactory? onUnknownRoute`: Makes the route for a name nothing else knows.
- `NotificationListenerCallback<NavigationNotification>? onNavigationNotification`: Called when the app's navigator reports a change, before the platform is told whether it can pop.
- `List<NavigatorObserver> navigatorObservers = const <NavigatorObserver>[]`: Watch the app's navigator.
- `TransitionBuilder? builder`: Builds over the app's pages, under Cyberdeck: read `CyberdeckTheme` here.
- `String? title`: The app's name for the platform's task switcher.
- `GenerateAppTitle? onGenerateTitle`: The app's name in the reader's language, read under the app's localizations.
- `Color? color`: The app's colour in the platform's task switcher; null is the theme's fill text colour.
- `CyberdeckThemeData? theme`: The theme in light mode; null is `palette`'s in light mode.
- `CyberdeckThemeData? darkTheme`: The theme in dark mode; null is `palette`'s in dark mode.
- `RawNamedPalette? palette`: The palette in light and dark mode where `theme` or `darkTheme` is null (`CyberdeckThemeData.fromPalette`); null is Cyberdeck's own, `CyberdeckThemeData.defaultPalette`.
- `Brightness? brightness`: Light or dark; null follows the platform.
- `CyberdeckEffects effects = CyberdeckEffects.full`: Which decorative HUD layers a theme built from `palette` paints.
- `Locale? locale`: The app's language; null is the device's, resolved against `supportedLocales`.
- `Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates`: The app's own localizations, before Cyberdeck's: the first delegate of a type wins.
- `LocaleListResolutionCallback? localeListResolutionCallback`: Chooses the app's language from the device's list.
- `LocaleResolutionCallback? localeResolutionCallback`: Chooses the app's language from the device's first.
- `Iterable<Locale> supportedLocales = const <Locale>[Locale('en', 'US')]`: The languages the app speaks.
- `bool showPerformanceOverlay = false`: Shows the performance overlay.
- `bool showSemanticsDebugger = false`: Shows the semantics tree in place of the app.
- `bool debugShowCheckedModeBanner = true`: Shows the debug banner in a debug build.
- `Map<ShortcutActivator, Intent>? shortcuts`: The app's keyboard shortcuts, in place of `WidgetsApp.defaultShortcuts`.
- `Map<Type, Action<Intent>>? actions`: The app's actions, in place of `WidgetsApp.defaultActions`.
- `String? restorationScopeId`: The id that restores the app's state.
- `ScrollBehavior? scrollBehavior`: How the app's lists scroll; null stretches at the end on Android, with no glow, and gives each scroll view Cyberdeck's bar on a desktop.

`CyberdeckApp.router(…)`: An app whose `Router` shows its pages, from `routerConfig` or from `routerDelegate` and its parser and provider. Also takes `RouteInformationProvider? routeInformationProvider`, `RouteInformationParser<Object>? routeInformationParser`, `RouterDelegate<Object>? routerDelegate`, `BackButtonDispatcher? backButtonDispatcher`, `RouterConfig<Object>? routerConfig`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers`.

## `CyberdeckScreen`

Every page: its bar, its scrolling body, its footer.

`CyberdeckScreen(…)`

- `required Widget body`: The page's content.
- `Widget? topBar`: Its top bar.
- `Widget? footer`: Buttons at its foot (a form's Save).
- `bool scroll = true`: Whether the body scrolls.
- `bool showHudFrame = true`: Whether to paint the cached HUD coordinate grid, viewport corner brackets (tablet/desktop), and start-edge bus scope around the content region.
- `bool? showBus`: Whether to show the start-edge vertical bus spine and node taps.
- `double maxWidth = pageWidth`: The widest the body stands; pass `double.infinity` for full viewport width.
- `AlignmentGeometry alignment = Alignment.topCenter`: Where the page's column stands in a window wider than it, its top bar's title and keys and its `footer` with it: in the middle by default, `AlignmentDirectional.topStart` at the start.
- `ScrollController? scrollController`: The body's scroll controller.

## `CyberdeckPageRoute`

Pushes a page.

`CyberdeckPageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the page.
- `RouteSettings? settings`
- `bool fullscreenDialog = false`: Whether this page route is a full-screen dialog.
- `bool maintainState = true`

## `CyberdeckReadout`

One value with its name, in a CyberdeckAppBar.

`CyberdeckReadout(…)`

- `required Widget label`: The datum's key (e.g.
- `required Widget value`: The datum's value (e.g.
- `CyberdeckTagTone tone = CyberdeckTagTone.neutral`: Visual emphasis; `CyberdeckTagTone.fill` inverts the cell into fill text colour.

## `CyberdeckHazard`

A band of stripes over something that destroys.

`CyberdeckHazard(…)`

- `Color? color`: The stripes' text colour: the style's `fill`, then the theme's stripes' own, then the fill text colour, when null.

## Its pieces

`CyberdeckEffects(…)`

- `CyberdeckGrid grid = CyberdeckGrid.on`: `CyberdeckScreen`'s background grid.
- `bool frameBrackets = true`: Armored corner L-brackets on the viewport frame, corner-lock clamps on cards, data frames, dialogs, fields, and outlined buttons, button plinth rails, and top-bar accent crowns.
- `bool connectors = true`: Connecting bus traces and junction nodes: `CyberdeckScreen`'s start-edge vertical bus spine, block tap lines, the selected sidebar plate's bridge trace into the page frame, and dialog rule end nodes.
- `bool hazardStripes = true`: Diagonal 45° hazard stripe bands on hero cards and dialogs.
- `bool rulerTicks = true`: Graduated calibration ticks along app-bar, section, tab, sidebar, slider, progress-bar, and open-bay rails, plus section telemetry tail blocks.
- `bool sectionIndices = true`: Inverted tabular index boxes (`01`, `02`, …) on `CyberdeckSectionHeader`.
- `bool readoutCasing = true`: Chamfered box casings, fills, and vertical accent bars around `CyberdeckStatusStrip` readouts; when false, readouts render inline.
- `CyberdeckStripes stripes = CyberdeckStripes.standard`: The hazard stripes' pattern, where `hazardStripes` draws them.

`CyberdeckTagTone`: `neutral`, `info`, `success`, `warning`, `danger`, `fill`
