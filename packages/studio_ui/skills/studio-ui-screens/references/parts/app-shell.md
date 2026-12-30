# App shell: `StudioAppShell`

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [`StudioNavigationBar`](navigation-bar.md) for the bar alone.
- [`StudioNavigationRail`](navigation-rail.md) for the rail alone.
- [`StudioTabBar`](tabs.md) for the sections of one page.

## How it is made

`StudioAppShell(…)`

- `required List<StudioDestination> destinations`: The destinations, each an icon and a label, in reading order.
- `required int selectedIndex`: The place on screen.
- `required ValueChanged<int> onSelected`: Receives the place the reader chooses.
- `required Widget child`: The page, or your own navigator; null with `branches`.
- `StudioShellAction? action`: The app's main action.
- `Widget? brand`: Names the app beside its navigation on wider windows.
- `bool showPlaces = true`: Whether the bar shows on a phone.

`StudioAppShell.branches(…)`: Navigation in which each destination keeps its own pages, starting with its page in `branches`. Also takes `required List<Widget Function(BuildContext)> branches`, `List<GlobalKey<NavigatorState>>? navigatorKeys`, `RawBranchBackBehavior backBehavior = RawBranchBackBehavior.firstDestination`. Without `child`, `showPlaces`.

Used with it: [`StudioAppBar`](app-bar.md), [`StudioDestination`](page.md), [`StudioScreen`](page.md), [`StudioShellAction`](page.md).

## Navigate a workspace

Choose Search, then switch between phone and desktop. See where the design system puts the navigation, and that the page stays open.

```dart
import 'package:studio_ui/studio_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => StudioAppShell.branches(
    brand: Text('Workspace'),
    destinations: const [
      StudioDestination(icon: Icon(LucideIcons.house), label: Text('Home')),
      StudioDestination(icon: Icon(LucideIcons.search), label: Text('Search')),
    ],
    selectedIndex: selected,
    onSelected: (next) => setState(() => selected = next),
    branches: [
      (context) => const StudioScreen(
        topBar: StudioAppBar(title: Text('Home')),
        body: Center(child: Text('Home page')),
      ),
      (context) => const StudioScreen(
        topBar: StudioAppBar(title: Text('Search')),
        body: Center(child: Text('Search page')),
      ),
    ],
  );
}
```
