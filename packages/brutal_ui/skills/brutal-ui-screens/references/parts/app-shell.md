# App shell: `BrutalAppShell`

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [`BrutalNavigationBar`](navigation-bar.md) for the bar alone.
- [`BrutalNavigationRail`](navigation-rail.md) for the rail alone.
- [`BrutalTabBar`](tabs.md) for the sections of one page.

## How it is made

`BrutalAppShell(…)`

- `required List<BrutalDestination> destinations`: The destinations, each an icon and a label, in reading order.
- `required int selectedIndex`: The place on screen.
- `required ValueChanged<int> onDestinationSelected`: Receives the place the reader chooses.
- `required Widget child`: The app's own pages (`BrutalAppShell`); null for `BrutalAppShell.branches`.
- `BrutalShellAction? action`: The app's one act, over a root page.
- `Widget? brand`: Names the app beside its navigation on wider windows.
- `bool showPlaces = true`: Whether a phone's bar stands: false while a page of the app's own covers a root (a rail or a side list stays).
- `RawNavigationModeForWidth modeForWidth = BrutalAppShell.modeFor`: How the places show for the shell's width: `modeFor` by default.

`BrutalAppShell.branches(…)`: The app's places, each with a stack of pages of its own, starting on its `branches` page. Also takes `required List<Widget Function(BuildContext)> branches`, `List<GlobalKey<NavigatorState>>? navigatorKeys`, `RawBranchBackBehavior backBehavior = RawBranchBackBehavior.firstDestination`, `bool hideBarOnPush = true`. Without `child`.

## Its pieces

`BrutalDestination(…)`

- `required Widget icon`: Its glyph (usually an `Icon`), drawn at the cell's icon size in its text colour, as Flutter's `NavigationDestination.icon` is.
- `Widget? selectedIcon`: Its glyph while chosen; null, `icon`.
- `required Widget label`: Its name.

Used with it: [`BrutalScreen`](page.md), [`BrutalShellAction`](page.md).

## Navigate a workspace

Choose Search, then switch between phone and desktop. Observe where the look places navigation and whether the current page stays selected.

```dart
import 'package:brutal_ui/brutal_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => BrutalAppShell.branches(
    brand: Text('Workspace'),
    destinations: const [
      BrutalDestination(icon: Icon(LucideIcons.house), label: Text('Home')),
      BrutalDestination(icon: Icon(LucideIcons.search), label: Text('Search')),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    branches: [
      (context) => const BrutalScreen(body: Center(child: Text('Home page'))),
      (context) => const BrutalScreen(body: Center(child: Text('Search page'))),
    ],
  );
}
```
