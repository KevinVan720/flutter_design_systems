# Page

## `LedgerApp`

The app itself: currency, theme, dark theme, paper, toasts, page motion.

`LedgerApp(…)`

- `required String currency`: The app's currency, as an ISO 4217 code ('EUR', 'USD', 'JPY'): every amount Ledger prints is in it (`LedgerHost.currency`).
- `GlobalKey<NavigatorState>? navigatorKey`: The key of the app's navigator, to push from outside the tree.
- `Widget? home`: The app's first page, at `/`.
- `Map<String, Widget Function(BuildContext)>? routes = const <String, WidgetBuilder>{}`: The app's named pages, each pushed in Ledger's page motion.
- `String? initialRoute`: The first route the navigator shows.
- `RouteFactory? onGenerateRoute`: Builds a route `routes` does not name.
- `InitialRouteListFactory? onGenerateInitialRoutes`: Builds the first routes from `initialRoute`.
- `RouteFactory? onUnknownRoute`: Builds the route for a name nothing else built.
- `List<NavigatorObserver>? navigatorObservers = const <NavigatorObserver>[]`: Observers of the app's navigator.
- `TransitionBuilder? builder`: What stands between Ledger and the app's navigator or router (a bloc's provider, an account scope): it is built under the host, so it reads Ledger.
- `String? title`: The app's one-line name for the task switcher; `onGenerateTitle` gives it in the reader's language.
- `GenerateAppTitle? onGenerateTitle`: The title in the language in force, built under the localizations.
- `NotificationListenerCallback<NavigationNotification>? onNavigationNotification`: What happens when a navigator under the app says whether it can pop, as `WidgetsApp.onNavigationNotification`.
- `Color? color`: The app's colour in the task switcher; null is the light theme's accent.
- `LedgerThemeData? theme`: The theme in light mode; null is Ledger's own book, `LedgerThemeData.light` (an app's own colours: `LedgerThemeData.from`).
- `LedgerThemeData? darkTheme`: The theme in dark mode; null is Ledger's own dark book, `LedgerThemeData.dark`.
- `Brightness? brightness`: Pins the appearance; null follows the platform's light or dark.
- `TargetPlatform? platform`: The platform whose behaviour the app follows, as `LedgerHost.platform`; null follows the device's.
- `LedgerDensity? density`: How tightly controls and rows are set, in light and dark mode; null keeps each theme's own (compact on a desktop).
- `Locale? locale`: The language the app is in; null follows the device, as resolved against `supportedLocales`.
- `Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates`: The app's own text and the languages it adds (its `LedgerLocalizations`, Flutter's own translations). ui_core's text for Ledger's parts come after them.
- `LocaleListResolutionCallback? localeListResolutionCallback`: Picks the language from the device's list, as `WidgetsApp.localeListResolutionCallback`.
- `LocaleResolutionCallback? localeResolutionCallback`: Picks the language from the device's first, as `WidgetsApp.localeResolutionCallback`.
- `Iterable<Locale> supportedLocales = const <Locale>[Locale('en', 'US')]`: The languages the app is in, the first the fallback.
- `bool showPerformanceOverlay = false`: Shows Flutter's performance overlay.
- `bool showSemanticsDebugger = false`: Shows what a screen reader reads, over the app.
- `bool debugShowCheckedModeBanner = true`: Shows the DEBUG banner in a debug build.
- `Map<ShortcutActivator, Intent>? shortcuts`: The app's key presses over the defaults, as `WidgetsApp.shortcuts`.
- `Map<Type, Action<Intent>>? actions`: The app's actions over the defaults, as `WidgetsApp.actions`.
- `String? restorationScopeId`: The id of the app's restoration scope; null restores nothing.
- `ScrollBehavior? scrollBehavior`: How the app's scroll views scroll and show their bars; null is Ledger's (`LedgerScrollBehavior`).

`LedgerApp.router(…)`: An app whose pages a `Router` holds: `routerConfig` (a go_router), or `routerDelegate` with its parser and provider. Also takes `RouteInformationProvider? routeInformationProvider`, `RouteInformationParser<Object>? routeInformationParser`, `RouterDelegate<Object>? routerDelegate`, `BackButtonDispatcher? backButtonDispatcher`, `RouterConfig<Object>? routerConfig`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers`.

## `LedgerScreen`

Every page: its head, its scrolling body, its footer.

`LedgerScreen(…)`

- `required Widget body`: The page's content.
- `Widget? topBar`: The page's head; null derives it from the route.
- `Widget? footer`: Actions pinned at the page's foot (a pushed or sheet page only).
- `bool scrollable = true`: Whether the screen scrolls the body (false: the body scrolls itself).
- `EdgeInsetsGeometry? padding`: The space round the body; null is the page's own.
- `Widget? backdrop`: A drawing behind the page's column (which clips it), filling it from under the bar: it places its own art.

`LedgerScreen.form(…)`: A flow step's form column (the transfer, its review, done, the split, a new goal): on a phone it stands 24 under the bar, where a page's first section stands 28; on the desktop both stand under the masthead's own 36.

## `LedgerPageRoute`

Pushes a page.

`LedgerPageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the page.
- `RouteSettings? settings`
- `bool? requestFocus`
- `bool maintainState = true`
- `bool fullscreenDialog = false`: Whether this page route is a full-screen dialog.
- `bool allowSnapshotting = true`
- `bool barrierDismissible = false`

## `LedgerShellAction`

The one act of an app, in its LedgerAppShell.

`LedgerShellAction(…)`

- `required Widget icon`: Its glyph.
- `required void Function(BuildContext) onPressed`: What it does, run with a context under the app's navigator.
- `String? label`: Its text: what a screen reader says, and in the sidebar what the action says.
- `bool accent = true`: Whether it stands in the seal's green; Ledger draws its action green either way, as Ledger's main action is.

## `LedgerFigure`

The one large amount of a page.

`LedgerFigure(amount, …)`

- `num amount`: The amount in dollars; a negative carries the true minus.
- `LedgerFigureSize size = LedgerFigureSize.page`: How large it stands.
- `LedgerTone tone = LedgerTone.plain`: How it is coloured.
- `bool showSign = false`: Whether a positive amount carries its plus.
- `bool showCents = true`: Whether the cents are shown.

## `LedgerAmount`

An amount in a row.

`LedgerAmount(amount, …)`

- `num amount`: The amount in dollars; a negative carries the true minus.
- `LedgerTone tone = LedgerTone.plain`: How it is coloured.
- `bool showSign = false`: Whether a positive amount carries its plus.
- `LedgerAmountSize size = LedgerAmountSize.row`: How large it stands.
- `TextAlign? textAlign`: How it aligns in a box wider than itself.

`LedgerAmount.entry(…)`: A transaction's amount as the activity sets it (`tx_amt`): signed, green when money came in, quiet when it only `moved` between the owner's accounts (a transfer, a card's payment). Also takes `bool moved = false`. Without `tone`, `showSign`.

## `LedgerDateTab`

A day on a small slip, before a row.

`LedgerDateTab(date)`

- `DateTime date`: The day shown.

## Its pieces

`LedgerAmountSize`: `row`, `total`, `small`, `today`

`LedgerFigureSize`: `page`, `hero`, `receipt`, `card`, `entry`, `section`, `small`

`LedgerTone`: `plain`, `moneyIn`, `over`, `move`
