# Page

## `LacquerApp`

The app itself: theme, dark theme, ground, toasts, page motion.

`LacquerApp(…)`

- `GlobalKey<NavigatorState>? navigatorKey`: The key of the app's `Navigator`, to push from outside the tree.
- `Widget? home`: The first page, at `/`.
- `Map<String, Widget Function(BuildContext)> routes = const <String, WidgetBuilder>{}`: The pages by name; each is pushed with Lacquer's page change.
- `String? initialRoute`: The name of the first page shown.
- `RouteFactory? onGenerateRoute`: Makes the route for a name `routes` does not hold.
- `InitialRouteListFactory? onGenerateInitialRoutes`: Makes the first routes from `initialRoute`.
- `RouteFactory? onUnknownRoute`: Makes the route for a name nothing else knows.
- `NotificationListenerCallback<NavigationNotification>? onNavigationNotification`: Called when the app's navigator reports a change, before the platform is told whether it can pop.
- `List<NavigatorObserver> navigatorObservers = const <NavigatorObserver>[]`: Watch the app's navigator.
- `TransitionBuilder? builder`: Builds over the app's pages, under Lacquer: read `LacquerTheme` here.
- `String? title`: The app's name for the platform's task switcher.
- `GenerateAppTitle? onGenerateTitle`: The app's name in the reader's language, read under the app's localizations.
- `Color? color`: The app's colour in the platform's task switcher; null is the theme's red lacquer.
- `LacquerThemeData? theme`: The theme in light mode; null is `palette`'s in light mode.
- `LacquerThemeData? darkTheme`: The theme in dark mode; null is `palette`'s in dark mode.
- `RawNamedPalette? palette`: The palette in light and dark mode where `theme` or `darkTheme` is null (`LacquerThemeData.fromPalette`); null is Lacquer's own, `LacquerThemeData.defaultPalette`.
- `Brightness? brightness`: Light or dark; null follows the platform.
- `LacquerOrnament ornament = LacquerOrnament.full`: How much of the look's ornament a theme built from `palette` wears.
- `Locale? locale`: The app's language; null is the device's, resolved against `supportedLocales`.
- `Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates`: The app's own localizations, before Lacquer's: the first delegate of a type wins.
- `LocaleListResolutionCallback? localeListResolutionCallback`: Chooses the app's language from the device's list.
- `LocaleResolutionCallback? localeResolutionCallback`: Chooses the app's language from the device's first.
- `Iterable<Locale> supportedLocales = const <Locale>[Locale('en', 'US')]`: The languages the app speaks.
- `bool showPerformanceOverlay = false`: Shows the performance overlay.
- `bool showSemanticsDebugger = false`: Shows the semantics tree in place of the app.
- `bool debugShowCheckedModeBanner = true`: Shows the debug banner in a debug build.
- `Map<ShortcutActivator, Intent>? shortcuts`: The app's keyboard shortcuts, in place of `WidgetsApp.defaultShortcuts`.
- `Map<Type, Action<Intent>>? actions`: The app's actions, in place of `WidgetsApp.defaultActions`.
- `String? restorationScopeId`: The id that restores the app's state.
- `ScrollBehavior? scrollBehavior`: How the app's lists scroll; null stretches at the end on Android, with no glow, and gives each scroll view Lacquer's bar on a desktop.

`LacquerApp.router(…)`: An app whose `Router` shows its pages, from `routerConfig` or from `routerDelegate` and its parser and provider. Also takes `RouteInformationProvider? routeInformationProvider`, `RouteInformationParser<Object>? routeInformationParser`, `RouterDelegate<Object>? routerDelegate`, `BackButtonDispatcher? backButtonDispatcher`, `RouterConfig<Object>? routerConfig`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers`.

## `LacquerScreen`

Every page: its bar, its scrolling body, its footer.

`LacquerScreen(…)`

- `required Widget body`: The page's content.
- `Widget? topBar`: Its top bar.
- `Widget? footer`: Buttons at its foot: on a phone as wide as the page, from 600 wide as wide as they are, at the end of the page's column.
- `bool scroll = true`: Whether the page scrolls the body.
- `bool fullBleed = false`: Whether the body runs edge to edge.
- `double maxWidth = pageWidth`: The widest the body stands: `pageWidth` for a list or panes, 640 for a form on a desk.
- `AlignmentGeometry alignment = Alignment.topCenter`: Where the page's column stands in a window wider than it, its top bar's title and keys and its `footer` with it: in the middle by default, `AlignmentDirectional.topStart` at the start.
- `ScrollController? scrollController`: The body's scroll controller.

## `LacquerPageRoute`

Pushes a page.

`LacquerPageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the page's content.
- `RouteSettings? settings`
- `bool fullscreenDialog = false`: Whether this page route is a full-screen dialog.
- `bool maintainState = true`

## `LacquerDescription`

One line of a LacquerDescriptionList.

`LacquerDescription(term, description)`

- `Widget term`: What is described.
- `Widget description`: What it is.

## `LacquerFan`

A brass fan over an empty page.

`LacquerFan(…)`

- `double width = 72`: Its width; its height is half.
- `Color? color`: Its brass; the theme's when null.
- `double opacity = 1`: How strongly it shows.

## Its pieces

`LacquerOrnament(…)`

- `LacquerFrame frame = LacquerFrame.ribbed`: A card's, a dialog's, a sheet's and the band's frame.
- `LacquerTrim trim = LacquerTrim.restrained`: The hardware on a small part's border.
- `LacquerRule rule = LacquerRule.speedLines`: What follows a section's head.
- `double polish = 1`: How far a press polishes toward brass, 0 or more: at 1 the look's own polish, above 1 a brighter sheen, at 0 a press shades toward black (and in dark mode brass toward black) and still shows.
- `LacquerGrain grain = LacquerGrain.ebonyGaluchat`: The switch's figured materials.
- `LacquerInlay inlay = LacquerInlay.brass`: The metal of the strings, frames, trim and hardware, and of the metal as text and marks.
- `LacquerStep step = LacquerStep.setback`: How a card's, a dialog's and a sheet's corners are cut (each part's `corners` or `borderRadius` sizes the cut): the Deco setback, a notch or a clip.
- `LacquerPitch pitch = LacquerPitch.open`: How close `frame`'s motifs lie, for the bands that have a pitch (`LacquerFrame.diamondChain`, `LacquerFrame.cloudScroll`).
- `LacquerMount mount = LacquerMount.none`: The metal mount at each corner of a card, a dialog and a sheet: none as drawn.
- `LacquerStructure structure = LacquerStructure.standard`: How a card's, a dialog's and a sheet's strings are built: unbroken as drawn, or a split rail; the band under an app bar breaks its lower string at the middle for a split rail.
