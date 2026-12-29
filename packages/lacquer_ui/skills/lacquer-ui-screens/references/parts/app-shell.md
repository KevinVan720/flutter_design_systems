# App shell: `LacquerScaffold`

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [`LacquerNavigationBar`](navigation-bar.md) for the bar alone.
- [`LacquerNavigationRail`](navigation-rail.md) for the rail alone.
- [`LacquerTabBar`](tabs.md) for the sections of one page.

## How it is made

`LacquerScaffold(…)`

- `required List<LacquerDestination> destinations`: The destinations.
- `required int selectedIndex`: The current place.
- `required ValueChanged<int> onDestinationSelected`: Called with the place chosen.
- `required Widget body`: The app's own pages; null for `LacquerScaffold.branches`.
- `Widget? header`: The side column's header (from 1024): the app's name.
- `Widget? sideFooter`: The side column's foot.
- `bool showNavigation = true`: Whether the navigation bar shows on a phone.
- `RawNavigationModeForWidth modeForWidth = LacquerScaffold.modeFor`: How the destinations show at the shell's width.

`LacquerScaffold.branches(…)`: The app's places, each with a stack of pages of its own. Also takes `required List<Widget Function(BuildContext)> branches`, `List<GlobalKey<NavigatorState>>? navigatorKeys`, `RawBranchBackBehavior backBehavior = RawBranchBackBehavior.firstDestination`, `bool hideBarOnPush = true`. Without `body`.

## Its pieces

`LacquerDestination(…)`

- `required Widget icon`: Its glyph.
- `required Widget label`: Its name: a `Text` is what a screen reader says for it; any other widget speaks for itself.

Used with it: [`LacquerScreen`](page.md).

## Navigate a workspace

Choose Search, then switch between phone and desktop. Observe where the look places navigation and whether the current page stays selected.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => LacquerScaffold.branches(
    header: const Text('Workspace'),
    destinations: const [
      LacquerDestination(icon: Icon(LucideIcons.house), label: Text('Home')),
      LacquerDestination(icon: Icon(LucideIcons.search), label: Text('Search')),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    branches: [
      (context) => const LacquerScreen(body: Center(child: Text('Home page'))),
      (context) =>
          const LacquerScreen(body: Center(child: Text('Search page'))),
    ],
  );
}
```
