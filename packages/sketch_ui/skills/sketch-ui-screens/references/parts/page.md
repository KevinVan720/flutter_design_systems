# Page

## `SketchApp`

The app itself: Sketch in light and dark mode, page motion, toasts.

`SketchApp(…)`

- `GlobalKey<NavigatorState>? navigatorKey`
- `Widget? home`
- `SketchThemeData? theme`: The theme in light mode; Sketch's own (`SketchThemeData.light`) when null.
- `SketchThemeData? darkTheme`: The theme in dark mode; Sketch's own (`SketchThemeData.dark`) when null.
- `Brightness? brightness`: Light or dark, whatever the device says; the device's when null.
- `SketchEffects? effects`: The look's effects (`SketchEffects.quiet`, `SketchEffects.plain`, a mix) over either theme's; the theme's own when null.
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
- `Color? color`: The app's colour in the platform's task switcher; the light theme's accent when null.
- `Locale? locale`
- `Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates`
- `LocaleListResolutionCallback? localeListResolutionCallback`
- `LocaleResolutionCallback? localeResolutionCallback`
- `Iterable<Locale> supportedLocales = const <Locale>[Locale('en', 'US')]`
- `bool showPerformanceOverlay = false`: Turns on a performance overlay.
- `bool showSemanticsDebugger = false`: Turns on an overlay that shows the accessibility information the framework reports.
- `bool debugShowCheckedModeBanner = true`
- `Map<ShortcutActivator, Intent>? shortcuts`
- `Map<Type, Action<Intent>>? actions`
- `String? restorationScopeId`
- `ScrollBehavior? scrollBehavior`: How the app's scroll views scroll; `SketchScrollBehavior` when null.

`SketchApp.router(…)`: An app whose pages a `Router` gives: `routerConfig`, or `routerDelegate` with the parts that go with it. Also takes `RouteInformationProvider? routeInformationProvider`, `RouteInformationParser<Object>? routeInformationParser`, `RouterDelegate<Object>? routerDelegate`, `BackButtonDispatcher? backButtonDispatcher`, `RouterConfig<Object>? routerConfig`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers`.

## `SketchScreen`

Every page: its top bar, its scrolling body, its footer for a form's Save.

`SketchScreen(…)`

- `required Widget body`: The page's content.
- `Widget? topBar`: Its top bar.
- `Widget? footer`: Keys at its foot (a form's Save): fixed at the window's foot on a phone, one key as wide as the page; from 600 wide at the column's end, right under the body (at the window's foot once the body is taller than the window).
- `bool scroll = true`: Whether the body scrolls.
- `bool fullBleed = false`: Whether the body runs edge to edge, with no margin.
- `double? maxWidth`: The widest the body stands; null: the style's `RawStyle.maximumSize` width, else `pageWidth`.
- `AlignmentGeometry alignment = Alignment.topCenter`: Where the page's column stands in a window wider than it, its top bar's title and keys and its footer with it: in the middle by default, `AlignmentDirectional.topStart` at the start.
- `ScrollController? scrollController`: The body's scroll controller.

## `SketchPageRoute`

Pushes a page.

`SketchPageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the screen.
- `bool maintainState = true`
- `RouteSettings? settings`
- `bool fullscreenDialog = false`: Whether this page route is a full-screen dialog.
- `bool allowSnapshotting = true`
- `bool? requestFocus`
- `bool barrierDismissible = false`

## `SketchDestination`

One place of the app shell.

`SketchDestination(…)`

- `required Widget icon`: Its glyph.
- `required String label`: Its name.

## `SketchPaper`

The sheet a page is drawn on: plain, ruled, squared, dotted or a picture.

`SketchPaper.ruled(…)`

- `double gap = 28`: How far apart the lines or the dots stand.
- `double? margin = 64`: How far in from the inline start a ruled sheet's margin line stands; null draws none.
- `double lineWidth = 1`: The printed lines' width (a dot's is twice it across).
- `Color? color`: The paper; null takes `SketchColors.paper`.
- `Color? lineColor`: The printed lines and dots; null takes `SketchColors.hairline`.
- `Color? marginColor`: A ruled sheet's margin line; null takes `SketchColors.danger` at half strength.

`SketchPaper.grid(…)`: Squares `gap` across. Without `margin`, `marginColor`.

`SketchPaper.dots(…)`: A dot every `gap` across and down. Without `margin`, `marginColor`.

`SketchPaper.image(…)`: `image` over the paper's `color` (kraft, a board, a photo of a page). Also takes `DecorationImage image`. Without `gap`, `margin`, `lineWidth`, `lineColor`, `marginColor`.

## Its pieces

`SketchEffects(…)`

- `double wobble = 1`: How much the line wobbles: 0 a ruler's line and a true circle, 1 the look's, 2 twice the look's shake: every line, circle and icon the pencil draws.
- `double bowing = 0`: How much a line curves along its whole length, as a hand's long stroke bows: 0 none (the look's), 1 a curve of about a hundredth of the line's length, each side of a box its own way.
- `double overshoot = 1`: How far the line runs past a square corner (and a framed loop past its start): 0 meeting exactly, 1 the look's, 2 twice as far.
- `SketchSecondPass secondPass = SketchSecondPass.apart`: How a second pass marks emphasis.
- `SketchHatch hatch = SketchHatch.dense`: How hatching fills a patch.
- `bool drawOn = true`: Whether the focus scribble and a pencil tick draw on from their start; when not, they appear whole (Reduce Motion stills them either way).
- `bool pageTravel = true`: Whether a new page travels up as it settles; when not, it fades through the paper alone.
- `bool tilt = true`: Whether a dialog turns a hair as it is laid down; when not, it only settles.

`SketchPaperKind`: `plain`, `ruled`, `grid`, `dots`, `image`
