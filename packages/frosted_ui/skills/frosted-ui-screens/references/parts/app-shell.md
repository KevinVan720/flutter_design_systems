# App shell: `FrostedAppShell`

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [`FrostedNavigationBar`](navigation-bar.md) for the bar alone.
- [`FrostedNavigationRail`](navigation-rail.md) for the rail alone.
- [`FrostedTabBar`](tabs.md) for the sections of one page.

## How it is made

`FrostedAppShell(…)`

- `required List<FrostedNavItem> destinations`: The destinations, each an icon and a label, in reading order.
- `required List<Widget Function(BuildContext)> branches`: Builds each place’s first page; each place keeps its own pages, and choosing it again returns to its first.
- `int? selectedIndex`: The place on screen.
- `ValueChanged<int>? onDestinationSelected`: Receives the place the reader chooses.
- `Widget? header`: Names the app beside its navigation on wider windows.
- `Widget? footer`: What is at the bottom of the sidebar, such as the account.
- `List<GlobalKey<NavigatorState>>? navigatorKeys`: The keys of the navigators of the places, to open a page in one from outside, as for a notification; null uses its own.
- `RawBranchBackBehavior backBehavior = RawBranchBackBehavior.firstDestination`: Where the back button goes from the first page of a place.
- `bool hideBarOnPush = true`: Whether the bar at the bottom goes away while another page is open in the place.
- `double sidebarWidth = FrostedChromeMetrics.sideWidth`: The width of the sidebar.

## Its pieces

`FrostedNavItem(icon, label, …)`

- `Widget icon`: Its icon.
- `Widget label`: Its name.
- `Widget? selectedIcon`: The icon while it is selected; null keeps `icon`.

`FrostedNavItem.action(…)`: The main button of the app: a dark button with `label` in the bar at the bottom, as "Move", and with `actionLabel` in the sidebar, as "Move money". Also takes `required Widget actionLabel`. Without `selectedIcon`.

Used with it: [`FrostedAppBar`](app-bar.md), [`FrostedScaffold`](page.md), [`FrostedWordmark`](page.md).

## Navigate a workspace

Choose Search, then switch between phone and desktop. See where the design system puts the navigation, and that the page stays open.

```dart
import 'package:frosted_ui/frosted_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => FrostedAppShell(
    header: const FrostedWordmark('Workspace'),
    destinations: const [
      FrostedNavItem(Icon(FrostedGlyphs.house), Text('Home')),
      FrostedNavItem(Icon(FrostedGlyphs.search), Text('Search')),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    branches: [
      (context) => const FrostedScaffold(
        topBar: FrostedAppBar(title: Text('Home')),
        body: Center(child: Text('Home page')),
      ),
      (context) => const FrostedScaffold(
        topBar: FrostedAppBar(title: Text('Search')),
        body: Center(child: Text('Search page')),
      ),
    ],
  );
}
```
