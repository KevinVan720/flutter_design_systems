# Page

## `BacklitApp`

The app itself: theme, dark theme, how much light, toasts, page motion.

`BacklitApp(…)`

- `GlobalKey<NavigatorState>? navigatorKey`: As `WidgetsApp.navigatorKey`.
- `Widget? home`: The first page.
- `Map<String, Widget Function(BuildContext)> routes = const {}`: The pages by name.
- `String? initialRoute`: The name of the first page.
- `RouteFactory? onGenerateRoute`: As `WidgetsApp.onGenerateRoute`.
- `RouteFactory? onUnknownRoute`: As `WidgetsApp.onUnknownRoute`.
- `List<NavigatorObserver> navigatorObservers = const []`: As `WidgetsApp.navigatorObservers`.
- `TransitionBuilder? builder`: Builds what stands round every page, inside the theme.
- `String title = ''`: The app's name, for the system.
- `BacklitThemeData? theme`: The light theme; `BacklitThemeData.light` when null.
- `BacklitThemeData? darkTheme`: The dark theme; `BacklitThemeData.dark` when null.
- `Brightness? brightness`: Light or dark; the system's when null.
- `BacklitEffects? effects`: The levers of the light in both themes, in place of their own.
- `Locale? locale`: The language; the system's when null.
- `Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates`: The app's own words, before ui_core's.
- `Iterable<Locale> supportedLocales = const [Locale('en', 'US')]`: The languages the app has.
- `bool debugShowCheckedModeBanner = true`: As `WidgetsApp.debugShowCheckedModeBanner`.
- `Map<ShortcutActivator, Intent>? shortcuts`: As `WidgetsApp.shortcuts`.
- `Map<Type, Action<Intent>>? actions`: As `WidgetsApp.actions`.
- `String? restorationScopeId`: As `WidgetsApp.restorationScopeId`.
- `ScrollBehavior scrollBehavior = const BacklitScrollBehavior()`: How the app's scroll views scroll.

`BacklitApp.router(…)`: An app whose pages a router chooses. Also takes `required RouterConfig<Object> routerConfig`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onUnknownRoute`, `navigatorObservers`.

## `BacklitPageRoute`

Pushes a page.

`BacklitPageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the page.
- `RouteSettings? settings`
- `bool maintainState = true`

## `BacklitWall`

What light falls on: round parts that glow, on a panel of your own.

`BacklitWall(…)`

- `Color? color`: Its colour; the theme's wall when null.
- `double radius = 0`: Its corners' radius.
- `bool isPainted = true`: Whether it paints its `color`; false where something else has painted it already.
- `bool isBounded = true`: Whether light ends softly at its outline, as on a card; false for a page, where it goes on beyond the window.
- `double softness = 20`: How far from its outline light begins to end, in logical pixels: a panel lets it go softly, the side of an opening stops it.
- `required Widget child`: What stands on it.

`BacklitWall.clear(…)`: A wall that isn't seen, in front of a page, for pieces that float side by side (two buttons over a list): it takes the light of them all, so that none lies on the face of the next. Without `radius`, `isPainted`, `isBounded`, `softness`.

## `BacklitIcon`

Draws an icon of BacklitIcons.

`BacklitIcon(icon, …)`

- `BacklitIconData icon`: The icon.
- `double? size`: Its size; the `IconTheme`'s when null.
- `Color? color`: Its colour; the `IconTheme`'s when null.
- `double weight = 1.6`: How thick its lines are, in the 24 of its box.
- `String? semanticLabel`: What a screen reader hears.
- `bool? applyTextScaling`: Whether it grows with the reader's text size; the `IconTheme`'s when null (in Backlit's own theme, it does).

## Its pieces

`BacklitEffects(…)`

- `double? light`: How bright the light is: 1 as the look was designed, 0 none.
- `double? gap`: How far a panel hangs from the wall, as a multiple of the look's own: a small gap makes a narrow, bright light, a large one a wide, soft one.
- `double? reach`: How far the faint part of the light goes over the wall, as a multiple of the look's own; 0 leaves what is close to the panel.
- `double? upper`: How strong the lamp above and at the start is; 0 puts it out.
- `double? lower`: How strong the lamp below and at the end is; 0 puts it out.
- `double? hover`: How much light a pointer brings to the edge it is close to; 0 none, and the piece's fill says it.
- `double? press`: How far a press pushes the panel to the wall: 1 as the look was designed, 0 not at all.
- `double? run`: How fast light runs round a part at work; 0 holds it still, and no frame is drawn for it.

`BacklitIconData(path, …)`

- `String path`: The SVG path data.
- `bool directional = false`: Whether it points along the reading direction, and is mirrored from right to left.
- `bool filled = false`: Whether what the lines enclose is filled.
