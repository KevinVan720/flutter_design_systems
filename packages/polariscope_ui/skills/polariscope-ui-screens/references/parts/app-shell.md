# App shell: `PolariscopeScaffold`

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [`PolariscopeNavigationBar`](navigation-bar.md) for the bar alone.
- [`PolariscopeNavigationRail`](navigation-rail.md) for the rail alone.
- [`PolariscopeTabBar`](tabs.md) for the sections of one page.

## How it is made

`PolariscopeScaffold(…)`

- `required List<PolariscopeDestination> destinations`: The places, each a glyph and a label.
- `required int selectedIndex`: The place shown.
- `required ValueChanged<int> onDestinationSelected`: Receives the chosen place's index.
- `required Widget body`: The current place's page.
- `Widget? header`: The app's name over the rail or sidebar.
- `Widget? action`: A key over the places.
- `Widget? footer`: At the foot of a sidebar.
- `bool showNavigation = true`: Whether the places show (a full-screen task can hide them).
- `RawNavigationModeForWidth modeForWidth = PolariscopeScaffold.modeFor`: Which navigation a width gets: a bar under 600 px, a rail under 1024 px, then a sidebar.

`PolariscopeScaffold.branches(…)`: A frame keeping one navigator for each place, built by `branches`: pushing inside a place keeps the other places where they were. Also takes `required List<Widget Function(BuildContext)> branches`, `List<GlobalKey<NavigatorState>>? navigatorKeys`, `RawBranchBackBehavior backBehavior = RawBranchBackBehavior.firstDestination`. Without `body`.

Used with it: [`PolariscopeDestination`](page.md), [`PolariscopeIcon`](plastic.md).

## Navigate a workspace

Choose Search, then switch between phone and desktop. Observe where the look places navigation and whether the current page stays selected.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => PolariscopeScaffold.branches(
    header: const Text('Workspace'),
    destinations: const [
      PolariscopeDestination(
        icon: PolariscopeIcon(PolariscopeIcons.home),
        label: 'Home',
      ),
      PolariscopeDestination(
        icon: PolariscopeIcon(PolariscopeIcons.search),
        label: 'Search',
      ),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    branches: [
      (context) => const Center(child: Text('Home page')),
      (context) => const Center(child: Text('Search page')),
    ],
  );
}
```
