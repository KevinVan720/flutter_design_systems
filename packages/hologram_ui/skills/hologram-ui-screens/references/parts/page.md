# Page

## `HologramApp`

The app itself: theme, dark theme, the room, toasts, page motion.

`HologramApp(…)`

- `GlobalKey<NavigatorState>? navigatorKey`: The navigator's key.
- `Widget? home`: The first page.
- `Map<String, Widget Function(BuildContext)> routes = const {}`: The named pages.
- `String? initialRoute`: The route to open first.
- `RouteFactory? onGenerateRoute`: Builds a route by name.
- `RouteFactory? onUnknownRoute`: Builds a route no other way could.
- `List<NavigatorObserver> navigatorObservers = const []`: The navigator's observers.
- `TransitionBuilder? builder`: Wraps every page, inside Hologram's room.
- `String title = ''`: The app's name for the platform.
- `HologramThemeData? theme`: The theme in light mode.
- `HologramThemeData? darkTheme`: The theme in dark mode.
- `Brightness? brightness`: Light or dark; null follows the platform.
- `HologramEffects? effects`: The effects dial, over the themes' own.
- `Locale? locale`: The locale; the platform's when null.
- `Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates`: The app's own localizations; ui_core's words follow them.
- `Iterable<Locale> supportedLocales = const [Locale('en', 'US')]`: The locales the app speaks.
- `bool debugShowCheckedModeBanner = true`: Whether the debug banner shows.
- `Map<ShortcutActivator, Intent>? shortcuts`: The app's own shortcuts.
- `Map<Type, Action<Intent>>? actions`: The app's own actions.
- `String? restorationScopeId`: The restoration scope's id.

`HologramApp.router(…)`: An app of a router. Also takes `required RouterConfig<Object> routerConfig`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onUnknownRoute`, `navigatorObservers`.

## `HologramPageRoute`

Pushes a page.

`HologramPageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the page.
- `RouteSettings? settings`
- `bool maintainState = true`

## `HologramFloatingButton`

The one act of an app on a phone, in its HologramScaffold.

`HologramFloatingButton(…)`

- `required Widget icon`: Its glyph.
- `required String? semanticLabel`: What a screen reader hears, for a glyph alone.
- `required VoidCallback? onPressed`: Called on a press; null turns it off.
- `FocusNode? focusNode`: The focus node; null creates one.

`HologramFloatingButton.extended(…)`: A pill with `icon` and `label`. Also takes `required Widget label`. Without `semanticLabel`.

## `HologramEffects`

How much of the light shows, for the app, for one kind of part or for one part.

`HologramEffects(…)`

- `double raster = 1`: The scan raster's depth and the interference banding, times the calm amount.
- `double bloom = 1`: The bloom round edges and the planes' density, times the calm amount.
- `double rise = 1`: The rise of light from the emitter; above 1 light pools a little deeper under each raised surface's base.
- `double instability = 1`: The error's jitter; above 1 each edge gets a faint ghost a little above it, and a press dims one raster row for a moment.
- `double depth = 1`: How far a dialog moves with the pointer, times the calm 1 to 4 px.
- `double pitch = 3`: How far one scan line stands from the next, in logical pixels: 3 is a fine raster, 6 a coarse one.
- `double fill = 1`: How much of its plane a part shows at rest: 0 leaves the outline alone, 1 is the calm projection's faint pane.
- `double outline = 1`: How much of a part's outline stands between its corners: 1 is a whole line round it, 0 leaves a bracket at each corner.
