# Screen

## `TermApp`

The app itself: the look in light and dark mode, screen change, toasts.

`TermApp(…)`

- `GlobalKey<NavigatorState>? navigatorKey`: The key of the app's `Navigator`, to push from outside the tree.
- `Widget? home`: The first page, at `/`.
- `Map<String, Widget Function(BuildContext)> routes = const <String, WidgetBuilder>{}`: The pages by name; each is pushed with Terminal's screen change.
- `String? initialRoute`: The name of the first page shown.
- `RouteFactory? onGenerateRoute`: Makes the route for a name `routes` does not hold.
- `InitialRouteListFactory? onGenerateInitialRoutes`: Makes the first routes from `initialRoute`.
- `RouteFactory? onUnknownRoute`: Makes the route for a name nothing else knows.
- `NotificationListenerCallback<NavigationNotification>? onNavigationNotification`: Called when the app's navigator reports a change, before the platform is told whether it can pop.
- `List<NavigatorObserver> navigatorObservers = const <NavigatorObserver>[]`: Watch the app's navigator.
- `TransitionBuilder? builder`: Builds over the app's pages, under Terminal: read `TermTheme` here.
- `String? title`: The app's name for the platform's task switcher.
- `GenerateAppTitle? onGenerateTitle`: The app's name in the reader's language, read under the app's localizations.
- `Color? color`: The app's colour in the platform's task switcher; null is the theme's accent.
- `TermThemeData? theme`: The theme in light mode; null is `palette`'s in light mode.
- `TermThemeData? darkTheme`: The theme in dark mode; null is `palette`'s in dark mode.
- `RawNamedPalette? palette`: The palette in light and dark mode where `theme` or `darkTheme` is null (`TermThemeData.fromPalette`); null is Terminal's own.
- `Brightness? brightness`: Light or dark; null follows the platform.
- `Locale? locale`: The app's language; null is the device's, resolved against `supportedLocales`.
- `Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates`: The app's own localizations, before Terminal's: the first delegate of a type wins.
- `LocaleListResolutionCallback? localeListResolutionCallback`: Chooses the app's language from the device's list.
- `LocaleResolutionCallback? localeResolutionCallback`: Chooses the app's language from the device's first.
- `Iterable<Locale> supportedLocales = const <Locale>[Locale('en', 'US')]`: The languages the app speaks.
- `bool showPerformanceOverlay = false`: Shows the performance overlay.
- `bool showSemanticsDebugger = false`: Shows the semantics tree in place of the app.
- `bool debugShowCheckedModeBanner = true`: Shows the debug banner in a debug build.
- `Map<ShortcutActivator, Intent>? shortcuts`: The app's keyboard shortcuts, in place of `WidgetsApp.defaultShortcuts`.
- `Map<Type, Action<Intent>>? actions`: The app's actions, in place of `WidgetsApp.defaultActions`.
- `String? restorationScopeId`: The id that restores the app's state.
- `ScrollBehavior? scrollBehavior`: How the app's lists scroll; null stretches at the end on Android, with no glow, and gives each scroll view Terminal's bar on a desktop.

`TermApp.router(…)`: An app whose `Router` shows its pages, from `routerConfig` or from `routerDelegate` and its parser and provider. Also takes `RouteInformationProvider? routeInformationProvider`, `RouteInformationParser<Object>? routeInformationParser`, `RouterDelegate<Object>? routerDelegate`, `BackButtonDispatcher? backButtonDispatcher`, `RouterConfig<Object>? routerConfig`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers`.

## `TermScreen`

One screen: its title line and its scrolling body.

`TermScreen(…)`

- `required Widget title`: The screen's name, read as its heading.
- `Widget? subtitle`: Where it stands, dim after the title: `books › Middlemarch`.
- `Widget? leading`: Before the title; null: the back key, where the route can go back and `automaticallyImplyLeading` allows.
- `bool automaticallyImplyLeading = true`: Whether a pushed screen with no `leading` shows the back key: `←` (`→` right to left), heard as the platform's word for back, popping the route.
- `List<Widget> actions = const []`: Buttons at the title line's end.
- `int? maxCols`: The cells the body's column takes at most; null: the whole width.
- `AlignmentGeometry alignment = Alignment.topCenter`: Where that column stands in a wider screen, on whole cells, the title line's words and buttons with it: in the middle by default, `AlignmentDirectional.topStart` at the start.
- `required Widget body`: What the screen shows, scrolling under its title line.

## `TermPageRoute`

Pushes a screen.

`TermPageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the screen.
- `RouteSettings? settings`
- `bool maintainState = true`
- `bool fullscreenDialog = false`: Whether this page route is a full-screen dialog.

## `TermNavigationDestination`

One place of the app shell, with the key that goes there.

`TermNavigationDestination(…)`

- `required Widget label`: Its name.
- `Widget? glyph`: A glyph before the name in the side pane and on the rail: `Text('~')`, `Text('▶')`, an icon.
- `SingleActivator? shortcut`: The key that goes there, written beside it.
- `String? badge`: A short count after the name (`3`), or null.
- `String? semanticLabel`: What a screen reader calls it; null: `label`'s text.

## `TermStatusLine`

The line at the foot: where you are, what counts, which keys work.

`TermStatusLine(…)`

- `Widget? mode`: The mode or the screen, in a block of the accent.
- `List<TermStatusSegment> segments = const []`: What is going on.
- `List<({String keys, String label})> keys = const []`: The keys that work here and what they do.

## `TermStatusSegment`

One stretch of the status line.

`TermStatusSegment(text, …)`

- `String text`: Its text.
- `Color? color`: Its text colour; null: dim.
- `String? semanticLabel`: What a screen reader reads instead of the text.

## `TermGrid`

The size of a cell, for every distance.

`TermGrid(…)`

- `double fontSize = 15`: The size of every word, in logical pixels.
- `double lineHeight = 24`: The height of one line, in logical pixels.

## Its pieces

`TermFont(…)`

- `required String family`: The family, as the app registers it.
- `required double advance`: One character's width, as a fraction of the font size.
- `String? package`: The package that bundles it, or null when the app does.
- `List<String> fallback = const []`: Families a character the font lacks falls back to, in order: each should share its advance.
