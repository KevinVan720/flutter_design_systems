# Page

## `PixelApp`

The app itself: Pixel in light and dark mode, page motion, toasts.

`PixelApp(…)`

- `GlobalKey<NavigatorState>? navigatorKey`: The navigator's key.
- `Widget? home`: The first page.
- `Map<String, Widget Function(BuildContext)> routes = const {}`: Pages by name.
- `String? initialRoute`: The first page's name.
- `RouteFactory? onGenerateRoute`: Makes a page for a name `routes` lacks.
- `RouteFactory? onUnknownRoute`: Makes a page for a name nothing knows.
- `List<NavigatorObserver> navigatorObservers = const []`: The navigator's observers.
- `TransitionBuilder? builder`: Wraps the navigator, inside `PixelHost`.
- `String title = ''`: The app's title.
- `PixelThemeData? theme`: The theme in light mode.
- `PixelThemeData? darkTheme`: The theme in dark mode.
- `Brightness? brightness`: Light or dark; null follows the platform.
- `PixelEffects? effects`: How much decoration shows.
- `Locale? locale`: The locale; the platform's when null.
- `Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates`: The app's own words, before ui_core's.
- `Iterable<Locale> supportedLocales = const [Locale('en', 'US')]`: The locales the app speaks.
- `bool debugShowCheckedModeBanner = true`: Whether the debug banner shows.
- `Map<ShortcutActivator, Intent>? shortcuts`: The app's shortcuts.
- `Map<Type, Action<Intent>>? actions`: The app's actions.
- `String? restorationScopeId`: The restoration scope's id.

`PixelApp.router(…)`: An app on a `Router`. Also takes `required RouterConfig<Object> routerConfig`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onUnknownRoute`, `navigatorObservers`.

## `PixelPageRoute`

Pushes a page.

`PixelPageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the page.
- `RouteSettings? settings`
- `bool maintainState = true`

## `PixelDestination`

One place of the app shell.

`PixelDestination(…)`

- `required Widget icon`: Its glyph.
- `required String label`: Its name.

## `PixelGapX`

A gap across, counted in pixels of the art.

`PixelGapX(n)`

- `int n`: The art pixels.

## `PixelGapY`

A gap down, counted in pixels of the art.

`PixelGapY(n)`

- `int n`: The art pixels.

## Its pieces

`PixelEffects`: `full`, `quiet`, `plain`
