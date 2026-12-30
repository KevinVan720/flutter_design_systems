# Page

## `PixelApp`

The app itself: Pixel in light and dark mode, page motion, toasts.

`PixelApp(…)`

- `GlobalKey<NavigatorState>? navigatorKey`: The key of the `Navigator`.
- `Widget? home`: The first page.
- `Map<String, Widget Function(BuildContext)> routes = const {}`: The pages by their name.
- `String? initialRoute`: The name of the first page.
- `RouteFactory? onGenerateRoute`: Builds a page whose name isn't in `routes`.
- `RouteFactory? onUnknownRoute`: Builds a page when nothing else knows its name.
- `List<NavigatorObserver> navigatorObservers = const []`: The observers of the `Navigator`.
- `TransitionBuilder? builder`: Builds something around every page, inside the theme.
- `String title = ''`: The app's title, which the device shows in its list of open apps.
- `PixelThemeData? theme`: The theme in light mode; Pixel's own when null.
- `PixelThemeData? darkTheme`: The theme in dark mode; Pixel's own when null.
- `Brightness? brightness`: Light or dark; when null, as on the device.
- `PixelEffects? effects`: How much decoration shows, in place of the theme's; null keeps the theme's.
- `Locale? locale`: The app's language; null follows the platform.
- `Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates`: The app's own translations, used before those of ui_core.
- `Iterable<Locale> supportedLocales = const [Locale('en', 'US')]`: The languages the app supports.
- `bool debugShowCheckedModeBanner = true`: Whether debug builds show a banner.
- `Map<ShortcutActivator, Intent>? shortcuts`: The app's keyboard shortcuts; Flutter's own when null.
- `Map<Type, Action<Intent>>? actions`: The app's actions for `shortcuts`; Flutter's own when null.
- `String? restorationScopeId`: The id under which the app's state is restored; null doesn't restore it.

`PixelApp.router(…)`: An app whose pages come from the router in `routerConfig`. Also takes `required RouterConfig<Object> routerConfig`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onUnknownRoute`, `navigatorObservers`.

## `PixelPageRoute`

Pushes a page.

`PixelPageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the page.
- `RouteSettings? settings`: The settings for this route.
- `bool maintainState = true`: Whether the route should remain in memory when it is inactive.

## `PixelDestination`

One place of the app shell.

`PixelDestination(…)`

- `required Widget icon`: The icon.
- `required String label`: The label.

## `PixelGapX`

A gap across, counted in pixels of the art.

`PixelGapX(n)`

- `int n`: The width in art pixels.

## `PixelGapY`

A gap down, counted in pixels of the art.

`PixelGapY(n)`

- `int n`: The height in art pixels.

## Its pieces

`PixelEffects`: `full`, `quiet`, `plain`
