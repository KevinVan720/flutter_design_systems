# App shell: `NeumorphicAppShell`

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [`NeumorphicNavigationBar`](navigation-bar.md) for the bar alone.
- [`NeumorphicNavigationRail`](navigation-rail.md) for the rail alone.
- [`NeumorphicTabBar`](tabs.md) for the sections of one page.

## How it is made

`NeumorphicAppShell(…)`

- `required List<NeumorphicDestination> destinations`: The destinations, each an icon and a label, in reading order.
- `required List<Widget Function(BuildContext)> branches`: Builds each place’s first page; each place keeps its own pages, and choosing it again returns to its first.
- `int? selectedIndex`: The place on screen.
- `ValueChanged<int>? onDestinationSelected`: Receives the place the reader chooses.
- `Widget? header`: Names the app beside its navigation on wider windows.
- `Widget? footer`: What stands at the sidebar's foot: the account, say.
- `List<GlobalKey<NavigatorState>>? navigatorKeys`: The destinations' navigators' keys, to push in a destination from outside (a notification opening a record); null: the frame's own.
- `RawBranchBackBehavior backBehavior = RawBranchBackBehavior.firstDestination`: Where back goes from a destination at its root page.
- `bool hideBarOnPush = true`: Whether the tab bar steps away while a page is pushed over a destination's root (the sidebar stays).
- `double sidebarWidth = neumorphicPilasterWidth`: How wide the sidebar stands, its own width whatever the page's.

## Its pieces

`NeumorphicBrandRow(…)`

- `required Widget name`: The name displayed for this item.
- `Widget? mark`: An app's own picture or logo in the brand slot.

Used with it: [`NeumorphicAppBar`](app-bar.md), [`NeumorphicDestination`](page.md), [`NeumorphicScaffold`](page.md).

## Navigate a workspace

Choose Search, then switch between phone and desktop. Observe where the look places navigation and whether the current page stays selected.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => NeumorphicAppShell(
    header: const NeumorphicBrandRow(name: Text('Workspace')),
    destinations: const [
      NeumorphicDestination(
        label: Text('Home'),
        icon: Icon(NeumorphicGlyphs.house),
      ),
      NeumorphicDestination(
        label: Text('Search'),
        icon: Icon(NeumorphicGlyphs.search),
      ),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    branches: [
      (context) => const NeumorphicScaffold(
        topBar: NeumorphicAppBar(title: Text('Home')),
        body: Center(child: Text('Home page')),
      ),
      (context) => const NeumorphicScaffold(
        topBar: NeumorphicAppBar(title: Text('Search')),
        body: Center(child: Text('Search page')),
      ),
    ],
  );
}
```
