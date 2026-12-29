# App shell: `CarbonScaffold`

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [`CarbonNavigationBar`](navigation-bar.md) for the bar alone.
- [`CarbonNavigationRail`](navigation-rail.md) for the rail alone.
- [`CarbonTabBar`](tabs.md) for the sections of one page.

## How it is made

`CarbonScaffold(…)`

- `required List<CarbonDestination> destinations`: The destinations.
- `required int selectedIndex`: The current place.
- `required ValueChanged<int> onDestinationSelected`: Called with the place chosen.
- `required Widget body`: The app's own pages (`CarbonScaffold`); null for `CarbonScaffold.branches`.
- `Widget? header`: The side column's header (from 1024): the app's name, one line, such as `const Text('Shelf')`. Its text uses `CarbonTextTheme.headingCompact01` unless it sets its own style, its baseline on the page's `CarbonAppBar` title beside it (`CarbonSideNavigation.header`).
- `Widget? action`: A key over the rail's destinations (600 to 1024): the main action.
- `Widget? wideAction`: The same action as a button with a label, under the side column's header.
- `Widget? sideFooter`: The side column's foot.
- `bool showNavigation = true`: Whether the navigation bar shows on a phone.
- `RawNavigationModeForWidth modeForWidth = CarbonScaffold.modeFor`: How the destinations show at the shell's width: `modeFor` by default.

`CarbonScaffold.branches(…)`: The app's places, each with a stack of pages of its own, starting on its `branches` page. Also takes `required List<Widget Function(BuildContext)> branches`, `List<GlobalKey<NavigatorState>>? navigatorKeys`, `RawBranchBackBehavior backBehavior = RawBranchBackBehavior.firstDestination`, `bool hideBarOnPush = true`. Without `body`.

## Its pieces

`CarbonDestination(…)`

- `required Widget icon`: Its glyph.
- `required String label`: Its name.
- `String? semanticLabel`: What a screen reader hears for it, where that is more than its `label`: how much is new there, which its `icon` may show.

Used with it: [`CarbonScreen`](page.md).

## Navigate a workspace

Choose Search, then switch between phone and desktop. Observe where the look places navigation and whether the current page stays selected.

```dart
import 'package:carbon_ui/carbon_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => CarbonScaffold.branches(
    header: const Text('Workspace'),
    destinations: const [
      CarbonDestination(icon: Icon(CarbonIcons.home), label: 'Home'),
      CarbonDestination(icon: Icon(CarbonIcons.search), label: 'Search'),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    branches: [
      (context) => const CarbonScreen(body: Center(child: Text('Home page'))),
      (context) => const CarbonScreen(body: Center(child: Text('Search page'))),
    ],
  );
}
```
