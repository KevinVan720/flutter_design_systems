# App shell: `HologramScaffold`

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [`HologramNavigationBar`](navigation-bar.md) for the bar alone.
- [`HologramNavigationRail`](navigation-rail.md) for the rail alone.
- [`HologramTabs`](tabs.md) for the sections of one page.

## How it is made

`HologramScaffold(…)`

- `required List<HologramDestination> destinations`: The places: `HologramDestination`s, each a glyph and a name.
- `required int selectedIndex`: The current place.
- `required ValueChanged<int> onDestinationSelected`: Called with the place chosen.
- `required Widget body`: The app's own pages; null for `HologramScaffold.branches`.
- `Widget? header`: The sidebar's header.
- `Widget? action`: The main action: floated on a phone, at the head of the rail wider.
- `Widget? wideAction`: The same action as a key with words, in the sidebar.
- `Widget? footer`: The sidebar's foot.
- `bool showNavigation = true`: Whether the places show.
- `RawNavigationModeForWidth modeForWidth = HologramScaffold.modeFor`: How the places show for the shell's width: a bar, a rail or a sidebar.

`HologramScaffold.branches(…)`: The app's places, each with a stack of pages of its own, starting on its `branches` page. Also takes `required List<Widget Function(BuildContext)> branches`, `List<GlobalKey<NavigatorState>>? navigatorKeys`, `RawBranchBackBehavior backBehavior = RawBranchBackBehavior.firstDestination`, `bool hideBarOnPush = true`. Without `body`.

## Its pieces

`HologramDestination(…)`

- `required Widget icon`: Its glyph.
- `required String label`: Its name, also what a screen reader says unless `semanticLabel` is given.
- `String? semanticLabel`: What a screen reader says for it, where the icon says more than the name does: "Today, 3 questions" for one with a badge.

## Navigate a workspace

Choose Search, then switch between phone and desktop. Observe where the look places navigation and whether the current page stays selected.

```dart
import 'package:hologram_ui/hologram_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});

  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => HologramScaffold.branches(
    header: const Text('Workspace'),
    destinations: const [
      HologramDestination(icon: Icon(LucideIcons.house), label: 'Home'),
      HologramDestination(icon: Icon(LucideIcons.search), label: 'Search'),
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
