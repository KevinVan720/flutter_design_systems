# Page

## `PolariscopeApp`

The app itself: the look in light and dark mode, page motion, toasts.

`PolariscopeApp(…)`

- `GlobalKey<NavigatorState>? navigatorKey`: The key of the `Navigator`.
- `Widget? home`: The first page.
- `Map<String, Widget Function(BuildContext)> routes = const {}`: The named routes.
- `String? initialRoute`: The name of the first route.
- `RouteFactory? onGenerateRoute`: Builds a route that isn't in `routes`.
- `RouteFactory? onUnknownRoute`: Builds a route when nothing else does.
- `List<NavigatorObserver> navigatorObservers = const []`: The observers of the `Navigator`.
- `TransitionBuilder? builder`: Builds something around every page, inside the theme.
- `String title = ''`: The app's name, which the platform shows.
- `PolariscopeThemeData? theme`: The theme in light mode; Polariscope's own when null.
- `PolariscopeThemeData? darkTheme`: The theme in dark mode; Polariscope's own when null.
- `Brightness? brightness`: Light or dark; when null, as on the device.
- `PolariscopeEffects? effects`: How strongly the materials shine, in place of the themes'; null keeps the themes'.
- `Locale? locale`: The app's language; null follows the platform.
- `Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates`: The app's localizations, before those of ui_core.
- `Iterable<Locale> supportedLocales = const [Locale('en', 'US')]`: The languages the app supports.
- `bool debugShowCheckedModeBanner = true`: Whether debug builds show a banner.
- `Map<ShortcutActivator, Intent>? shortcuts`: The app's keyboard shortcuts; null uses Flutter's.
- `Map<Type, Action<Intent>>? actions`: The app's actions; null uses Flutter's.
- `String? restorationScopeId`: The id under which the app's state is restored; null doesn't restore it.

`PolariscopeApp.router(…)`: An app that navigates with a `routerConfig`. Also takes `required RouterConfig<Object> routerConfig`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onUnknownRoute`, `navigatorObservers`.

## `PolariscopePageRoute`

Pushes a page.

`PolariscopePageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the page.
- `RouteSettings? settings`: The settings for this route.
- `bool maintainState = true`: Whether the route should remain in memory when it is inactive.

## `PolariscopeDestination`

One place of the app shell.

`PolariscopeDestination(…)`

- `required Widget icon`: The icon.
- `required String label`: The label.
- `String? semanticLabel`: The name for a screen reader, when it must say more than `label`, such as "Today, 3 questions".

Used with it: [`PolariscopeEffects`](plastic.md).
