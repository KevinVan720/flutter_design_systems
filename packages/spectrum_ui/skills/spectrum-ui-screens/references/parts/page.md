# Page

## `SpectrumApp`

The app itself: the look in light and dark mode, page motion, toasts.

`SpectrumApp(…)`

- `GlobalKey<NavigatorState>? navigatorKey`: As `WidgetsApp.navigatorKey`.
- `Widget? home`: The first page.
- `Map<String, Widget Function(BuildContext)> routes = const {}`: The pages by name.
- `String? initialRoute`: The name of the first page.
- `RouteFactory? onGenerateRoute`: As `WidgetsApp.onGenerateRoute`.
- `InitialRouteListFactory? onGenerateInitialRoutes`: As `WidgetsApp.onGenerateInitialRoutes`.
- `RouteFactory? onUnknownRoute`: As `WidgetsApp.onUnknownRoute`.
- `NotificationListenerCallback<NavigationNotification>? onNavigationNotification`: As `WidgetsApp.onNavigationNotification`.
- `List<NavigatorObserver> navigatorObservers = const []`: As `WidgetsApp.navigatorObservers`.
- `TransitionBuilder? builder`: Builds what stands round every page, inside the theme.
- `String title = ''`: The app's name, for the system.
- `GenerateAppTitle? onGenerateTitle`: The app's name in the reader's language, in place of `title`.
- `Color? color`: The app's colour for the system; the light page's when null.
- `SpectrumThemeData? theme`: The light theme; `SpectrumThemeData.light` when null.
- `SpectrumThemeData? darkTheme`: The dark theme; `SpectrumThemeData.dark` when null.
- `Brightness? brightness`: Light or dark; null follows the platform.
- `Locale? locale`: The language; the system's when null.
- `Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates`: The app's own words, before ui_core's.
- `LocaleListResolutionCallback? localeListResolutionCallback`: As `WidgetsApp.localeListResolutionCallback`.
- `LocaleResolutionCallback? localeResolutionCallback`: As `WidgetsApp.localeResolutionCallback`.
- `Iterable<Locale> supportedLocales = const [Locale('en', 'US')]`: The languages the app has.
- `bool showPerformanceOverlay = false`: As `WidgetsApp.showPerformanceOverlay`.
- `bool showSemanticsDebugger = false`: As `WidgetsApp.showSemanticsDebugger`.
- `bool debugShowCheckedModeBanner = true`: As `WidgetsApp.debugShowCheckedModeBanner`.
- `Map<ShortcutActivator, Intent>? shortcuts`: As `WidgetsApp.shortcuts`.
- `Map<Type, Action<Intent>>? actions`: As `WidgetsApp.actions`.
- `String? restorationScopeId`: As `WidgetsApp.restorationScopeId`.
- `ScrollBehavior scrollBehavior = const SpectrumScrollBehavior()`: How the app's scroll views scroll.

`SpectrumApp.router(…)`: An app whose pages a router chooses: `routerConfig`, or a `routerDelegate` with what it needs. Also takes `RouterConfig<Object>? routerConfig`, `RouteInformationProvider? routeInformationProvider`, `RouteInformationParser<Object>? routeInformationParser`, `RouterDelegate<Object>? routerDelegate`, `BackButtonDispatcher? backButtonDispatcher`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers`.

## `SpectrumSliverAppBar`

The bar of a page that scrolls, with its large name.

`SpectrumSliverAppBar(…)`

- `required String title`: The page's name.
- `Widget? leading`: What stands before it, in place of the button back.
- `List<Widget> actions = const []`: Buttons at the bar's end.
- `bool automaticallyImplyLeading = true`: Whether a page that can be left gets a button back.
- `double maxWidth = spectrumPageWidth`: How far the name and the buttons stand apart at most: as wide as what the page holds.

## `SpectrumSliverPage`

What a page holds, in the middle of a wide window.

`SpectrumSliverPage(…)`

- `required Widget sliver`
- `double maxWidth = spectrumPageWidth`: How wide the column is at most, without its margins; give the bar over it the same.
- `EdgeInsetsGeometry? padding`: The room round it, in place of the page's margins and the room at its foot.

## `SpectrumPageRoute`

Pushes a page.

`SpectrumPageRoute<T>(…)`

- `required WidgetBuilder builder`
- `RouteSettings? settings`
- `bool maintainState = true`
- `bool fullscreenDialog = false`: Whether this page route is a full-screen dialog.
- `bool allowSnapshotting = true`
- `bool? requestFocus`

## `SpectrumDestination`

One place of the app shell.

`SpectrumDestination(…)`

- `required Widget icon`: Its icon.
- `required String label`: Its name.
- `String? badge`: How many things are new there: a number beside its name, a dot on its icon.

## `SpectrumIcon`

An icon in one colour.

`SpectrumIcon(icon, …)`

- `SpectrumIconData icon`: The icon.
- `double? size`: Its size; the `IconTheme`'s when null.
- `Color? color`: Its colour; the `IconTheme`'s when null.
- `String? semanticLabel`: The name for a screen reader.
- `bool? applyTextScaling`: Whether it grows with the reader's text size; the `IconTheme`'s when null (in Spectrum's own theme, it does).

## `SpectrumIllustration`

A picture in lines, for an empty page or a drop place.

`SpectrumIllustration(illustration, …)`

- `SpectrumIllustrationData illustration`: The picture.
- `double? size`: How wide it is; the `IconTheme`'s size when null.
- `Color? color`: Its colour; the `IconTheme`'s when null.
- `String? semanticLabel`: What a screen reader hears; nothing when null.

## Its pieces

`SpectrumIconData(path, …)`

- `String path`: The SVG path data.
- `bool directional = false`: Whether it points along the reading direction, and is mirrored from right to left.

`SpectrumIllustrationData(…)`

- `required String small`: The SVG path data in a box 48 by 48.
- `required String medium`: The SVG path data in a box 96 by 96.
