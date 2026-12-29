# App shell: `ExpressiveAppShell`

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [`ExpressiveNavigationBar`](navigation-bar.md) for the bar alone.
- [`ExpressiveNavigationRail`](navigation-rail.md) for the rail alone.
- [`ExpressiveTabBar`](tabs.md) for the sections of one page.

## How it is made

`ExpressiveAppShell(…)`

- `required List<ExpressiveNavItem> destinations`: The destinations, each an icon and a label, in reading order.
- `required int selectedIndex`: The place on screen.
- `required ValueChanged<int> onDestinationSelected`: Receives the place the reader chooses.
- `required Widget body`: The current place's page, or the router's branches; null with `branches`.
- `bool showNavigation = true`: Whether the bar shows over the app's own `body`: false while a page of the app's is pushed over a place, and the bar springs away (the rail stays).
- `Widget? action`: The app's main action, an `ExpressiveFloatingActionButton`: above the bar at the end on each place's first page, at the head of the rail.

`ExpressiveAppShell.branches(…)`: A frame whose places each keep their own stack of pages, starting on its `branches` page. Also takes `required List<Widget Function(BuildContext)> branches`, `List<GlobalKey<NavigatorState>>? navigatorKeys`, `RawBranchBackBehavior backBehavior = RawBranchBackBehavior.firstDestination`, `bool hideBarOnPush = true`. Without `body`, `showNavigation`.

## Its pieces

`ExpressiveScaffold(…)`

- `required Widget body`: The page's content.
- `Widget? title`: The page's title: the derived bar's.
- `Widget? topBar`: Usually an `ExpressiveAppBar`; unset, the route's derived bar; `ExpressiveAppBar.none`, no bar.
- `Widget? bottomNav`: A docked bar at the bottom edge (a pushed, sheet or shell-free page's; never a branch root's).
- `Widget? footer`: Pinned above the bottom edge (sticky actions), with the screen's horizontal margin.
- `Widget? floating`: Floating chrome at the bottom end: a FAB.
- `bool scroll = true`: Whether the body scrolls, in `padding`.
- `EdgeInsetsGeometry? padding`: The scrolling body's padding (directional insets resolve against the ambient direction); 16dp at the sides, 8dp at the top and bottom by default.
- `bool fullBleed = false`: Whether the body owns the top edge (a hero under the status bar); a bar then rides over it, clear at rest and filling once content passes under it, and the body reads its height (status bar included) as `MediaQuery` top padding.

Used with it: [`ExpressiveAppBar`](app-bar.md), [`ExpressiveNavItem`](page.md).

## Navigate a workspace

Choose Search, then switch between phone and desktop. Observe where the look places navigation and whether the current page stays selected.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => ExpressiveAppShell.branches(
    destinations: const [
      ExpressiveNavItem(Icon(ExpressiveSymbols.home), Text('Home')),
      ExpressiveNavItem(Icon(ExpressiveSymbols.search), Text('Search')),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    branches: [
      (context) => const ExpressiveScaffold(
        topBar: ExpressiveAppBar(title: Text('Home')),
        body: Center(child: Text('Home page')),
      ),
      (context) => const ExpressiveScaffold(
        topBar: ExpressiveAppBar(title: Text('Search')),
        body: Center(child: Text('Search page')),
      ),
    ],
  );
}
```
