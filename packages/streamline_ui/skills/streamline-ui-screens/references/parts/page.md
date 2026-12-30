# Page

## `StreamlineApp`

The app itself: the look in light and dark mode, page motion, toasts.

`StreamlineApp(…)`

- `GlobalKey<NavigatorState>? navigatorKey`: The navigator's key.
- `Widget? home`: The first route's page.
- `Map<String, Widget Function(BuildContext)> routes = const {}`: Named routes.
- `String? initialRoute`: The first route's name.
- `RouteFactory? onGenerateRoute`: Builds a route not in `routes`.
- `RouteFactory? onUnknownRoute`: Builds a route nothing else does.
- `List<NavigatorObserver> navigatorObservers = const []`: The navigator's observers.
- `TransitionBuilder? builder`: Wraps the navigator, under the host.
- `String title = ''`: The app's name for the platform.
- `StreamlineThemeData? theme`: The light theme.
- `StreamlineThemeData? darkTheme`: The dark theme.
- `Brightness? brightness`: Light or dark; null follows the platform.
- `StreamlineEffects? effects`: The material's strength over the themes' own.
- `Locale? locale`: The locale; the platform's when null.
- `Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates`: The app's localizations, before ui_core's.
- `Iterable<Locale> supportedLocales = const [Locale('en', 'US')]`: The locales the app speaks.
- `bool debugShowCheckedModeBanner = true`: Whether the debug banner shows.
- `Map<ShortcutActivator, Intent>? shortcuts`: Keyboard shortcuts over the defaults.
- `Map<Type, Action<Intent>>? actions`: Actions over the defaults.
- `String? restorationScopeId`: The restoration scope's id.

`StreamlineApp.router(…)`: An app navigated by `routerConfig`. Also takes `required RouterConfig<Object> routerConfig`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onUnknownRoute`, `navigatorObservers`.

## `StreamlinePageRoute`

Pushes a page.

`StreamlinePageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the page.
- `RouteSettings? settings`
- `bool maintainState = true`

## `StreamlineDestination`

One place of the app shell.

`StreamlineDestination(…)`

- `required Widget icon`: Its icon, usually a `StreamlineIcon`.
- `required String label`: Its name.
- `String? semanticLabel`: What a screen reader calls it, where a count on its `icon` says more than its name ('Today, 3 questions'); null: `label`.

## `StreamlineEffects`

How much the chrome shines, for the whole app.

`StreamlineEffects(…)`

- `StreamlineFinish finish = StreamlineFinish.mirror`: How chrome is polished.
- `double reflection = 0.5`: The lamp's reflection in chrome under a mouse pointer, 0 for none.
- `double glossReflection = 1 / 6`: The same reflection in glossy catalin and enamel and in a window's glass, 0 for none.
- `bool ornament = true`: Speed lines, halftone, portholes and sparkles on large surfaces (pages, hero cards, bars).
- `double lampGlow = 1`: How far a lit lamp's light spills past a part (focus, lit legends), 0 to 1.

## `StreamlineSeat`

Tells the parts on a panel of your own that they sit in the enamel.

`StreamlineSeat(…)`

- `bool seated = true`: Whether parts below sit in seats.
- `required Widget child`: The widget below this widget in the tree.

## Its pieces

`StreamlineFinish`: `mirror`, `satin`, `brushed`
