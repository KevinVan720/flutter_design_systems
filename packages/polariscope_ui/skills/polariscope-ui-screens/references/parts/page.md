# Page

## `PolariscopeApp`

The app itself: the look in light and dark mode, page motion, toasts.

`PolariscopeApp(…)`

- `GlobalKey<NavigatorState>? navigatorKey`: The navigator's key.
- `Widget? home`: The first route's page.
- `Map<String, Widget Function(BuildContext)> routes = const {}`: Named routes.
- `String? initialRoute`: The first route's name.
- `RouteFactory? onGenerateRoute`: Builds a route not in `routes`.
- `RouteFactory? onUnknownRoute`: Builds a route nothing else does.
- `List<NavigatorObserver> navigatorObservers = const []`: The navigator's observers.
- `TransitionBuilder? builder`: Wraps the navigator, under the host.
- `String title = ''`: The app's name for the platform.
- `PolariscopeThemeData? theme`: The light theme.
- `PolariscopeThemeData? darkTheme`: The dark theme.
- `Brightness? brightness`: Light or dark; null follows the platform.
- `PolariscopeEffects? effects`: The material's strength over the themes' own.
- `Locale? locale`: The locale; the platform's when null.
- `Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates`: The app's localizations, before ui_core's.
- `Iterable<Locale> supportedLocales = const [Locale('en', 'US')]`: The locales the app speaks.
- `bool debugShowCheckedModeBanner = true`: Whether the debug banner shows.
- `Map<ShortcutActivator, Intent>? shortcuts`: Keyboard shortcuts over the defaults.
- `Map<Type, Action<Intent>>? actions`: Actions over the defaults.
- `String? restorationScopeId`: The restoration scope's id.

`PolariscopeApp.router(…)`: An app navigated by `routerConfig`. Also takes `required RouterConfig<Object> routerConfig`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onUnknownRoute`, `navigatorObservers`.

## `PolariscopePageRoute`

Pushes a page.

`PolariscopePageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the page.
- `RouteSettings? settings`
- `bool maintainState = true`

## `PolariscopeDestination`

One place of the app shell.

`PolariscopeDestination(…)`

- `required Widget icon`: Its icon.
- `required String label`: Its name.
- `String? semanticLabel`: What a screen reader says for it, where the icon says more than the name does: "Today, 3 questions" for one with a badge.

Used with it: [`PolariscopeEffects`](plastic.md).
