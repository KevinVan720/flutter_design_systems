# Page

## `CivicApp`

The app itself: theme, dark theme, toasts, page motion.

`CivicApp(…)`

- `GlobalKey<NavigatorState>? navigatorKey`
- `Widget? home`
- `Map<String, Widget Function(BuildContext)> routes = const <String, WidgetBuilder>{}`
- `String? initialRoute`
- `RouteFactory? onGenerateRoute`
- `InitialRouteListFactory? onGenerateInitialRoutes`
- `RouteFactory? onUnknownRoute`
- `NotificationListenerCallback<NavigationNotification>? onNavigationNotification`
- `List<NavigatorObserver> navigatorObservers = const <NavigatorObserver>[]`
- `TransitionBuilder? builder`
- `String? title`
- `GenerateAppTitle? onGenerateTitle`
- `Color? color`: The app's colour in the operating system's task switcher; null, the accent in light mode.
- `CivicThemeData? theme`: The theme in light mode; null, `palette` in light mode.
- `CivicThemeData? darkTheme`: The theme in dark mode; null, `palette` in dark mode.
- `RawNamedPalette? palette`: The palette in light and dark mode where `theme` or `darkTheme` is null: the app's own (built with `RawNamedPalette`); null, Civic's own.
- `Brightness? brightness`: The brightness to draw in; null follows the device.
- `TargetPlatform? platform`: The platform whose behaviour Civic's parts follow (scrolling, selection, the way back), as `CivicHost.platform`; null follows the device's.
- `Locale? locale`
- `Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates`
- `LocaleListResolutionCallback? localeListResolutionCallback`
- `LocaleResolutionCallback? localeResolutionCallback`: Picks the app's locale from the device's first one when `localeListResolutionCallback` is null or gives none, as `WidgetsApp.localeResolutionCallback` does.
- `Iterable<Locale> supportedLocales = const <Locale>[Locale('en', 'US')]`
- `bool showPerformanceOverlay = false`: Whether a performance overlay stands over the app, as `WidgetsApp.showPerformanceOverlay` shows it.
- `bool showSemanticsDebugger = false`: Whether the app shows what the semantics tree reports instead of itself, as `WidgetsApp.showSemanticsDebugger` does.
- `bool debugShowCheckedModeBanner = true`
- `Map<ShortcutActivator, Intent>? shortcuts`
- `Map<Type, Action<Intent>>? actions`
- `String? restorationScopeId`
- `ScrollBehavior? scrollBehavior`: How the app's scroll views scroll; null, `CivicScrollBehavior`: Civic's thin bar on a desktop, the stretch on Android.

`CivicApp.router(…)`: An app on a `Router`: `routerConfig` (a go_router's, say), or `routerDelegate` with `routeInformationParser` and `routeInformationProvider`. Also takes `RouteInformationProvider? routeInformationProvider`, `RouteInformationParser<Object>? routeInformationParser`, `RouterDelegate<Object>? routerDelegate`, `BackButtonDispatcher? backButtonDispatcher`, `RouterConfig<Object>? routerConfig`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers`.

## `CivicScaffold`

A page's frame: its top bar and its body.

`CivicScaffold(…)`

- `required Widget body`: The page's own content.
- `Widget? topBar`: The band across the top: a `CivicTopBar`.
- `Widget? navigationBar`: An app's places (`CivicLayout.isApp`): a `CivicNavigationBar`, along the bottom on a phone, down the start as a rail from `CivicLayout.medium` wide.
- `Widget? sideNavigation`: The places down the start, from `CivicLayout.expanded` wide: a `CivicSideNavigation`.
- `String? skipLinkLabel`: The skip link's words, in the reader's language; null shows none.
- `double? pageWidth`: How wide the frame the top bar's words and the page's column share stands, centred in a wide window: `CivicLayout.pageWidth` (a public service's 960) when null, inside no other frame.

## `CivicPageBody`

A page that asks or tells one thing.

`CivicPageBody(…)`

- `required List<Widget> children`: The content, top to bottom.
- `Widget? backLink`: The way back, above everything.
- `Widget? errorSummary`: A `CivicErrorSummary`, under the way back and over the caption and the heading, where a reader looks first.
- `Widget? caption`: Words over the heading: where in the service the reader is.
- `Widget? title`: The page's heading.
- `Widget? action`: The page's one action: kept at the foot in an app, after `children` on the site.
- `double? maxWidth`: The widest the column stands: the theme's `CivicThemeData.measure` when null.
- `ScrollController? controller`: The scroll's controller; the body's own when null.

## `CivicPageRoute`

Pushes a page.

`CivicPageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the page.
- `RouteSettings? settings`
- `bool fullscreenDialog = false`: Whether this page route is a full-screen dialog.
- `bool maintainState = true`

## `CivicTopBar`

The service's name over every page.

`CivicTopBar(…)`

- `required Widget title`: The service's name.
- `Widget? emblem`: A mark before the title: the body's own, never a borrowed one.
- `Widget? leading`: What stands before everything: the way back (`autoLeading`) or a menu button.
- `List<Widget> actions = const []`: Buttons at the end.
- `VoidCallback? onTitlePressed`: Called by a press on the title; null leaves it words.

## `CivicBackLink`

The way back, above a page's heading.

`CivicBackLink(…)`

- `required VoidCallback? onPressed`: Called on a press.
- `Widget? label`: The text, most often a `Text`; null says "Back" in the reader's language.
- `FocusNode? focusNode`
