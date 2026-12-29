# App shell: `PixelScaffold`

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [`PixelNavigationBar`](navigation-bar.md) for the bar alone.
- [`PixelNavigationRail`](navigation-rail.md) for the rail alone.
- [`PixelTabBar`](tabs.md) for the sections of one page.

## How it is made

`PixelScaffold(…)`

- `required List<PixelDestination> destinations`: The places, each a glyph and a name, in reading order.
- `required int selectedIndex`: The place on screen.
- `required ValueChanged<int> onDestinationSelected`: Receives the place the reader chooses.
- `required Widget body`: The app's own pages; null for `PixelScaffold.branches`.
- `Widget? header`: Names the app beside its navigation on wider windows.
- `Widget? action`: A key over the rail's places: the main action.
- `Widget? wideAction`: The same action as a key with words, in the column of rows.
- `Widget? footer`: The column's foot.
- `bool showNavigation = true`: Whether the places show.
- `RawNavigationModeForWidth modeForWidth = PixelScaffold.modeFor`: How the places show for the shell's width: `modeFor` by default.

`PixelScaffold.branches(…)`: The app's places, each with a stack of pages of its own, starting on its `branches` page. Also takes `required List<Widget Function(BuildContext)> branches`, `List<GlobalKey<NavigatorState>>? navigatorKeys`, `RawBranchBackBehavior backBehavior = RawBranchBackBehavior.firstDestination`, `bool hideBarOnPush = true`. Without `body`.

Used with it: [`PixelDestination`](page.md), [`PixelIcon`](drawn-in-pixels.md).

## Navigate a workspace

Choose Search, then switch between phone and desktop. Observe where the look places navigation and whether the current page stays selected.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});

  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => PixelScaffold.branches(
    header: const Text('Workspace'),
    destinations: const [
      PixelDestination(icon: PixelIcon(PixelIcons.home), label: 'Home'),
      PixelDestination(icon: PixelIcon(PixelIcons.search), label: 'Search'),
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
