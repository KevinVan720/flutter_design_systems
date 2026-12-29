# App shell: `ClayScaffold`

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [`ClayNavigationBar`](navigation-bar.md) for the bar alone.
- [`ClayNavigationRail`](navigation-rail.md) for the rail alone.
- [`ClayTabBar`](tabs.md) for the sections of one page.

## How it is made

`ClayScaffold(…)`

- `required Widget body`: The page, or a router's branches; null with `branches`.
- `Widget? topBar`: The bar over `body`; null with `branches`, whose pages bring their own.
- `List<ClayDestination> destinations = const []`: The destinations, each an icon and a label, in reading order.
- `int selectedIndex = 0`: The place on screen.
- `ValueChanged<int>? onDestinationSelected`: Receives the place the reader chooses.
- `Widget? brand`: The app's mark atop a rail or a sidebar: its name, or a small mark of its own.
- `Widget? action`: The screen's one key: at the dock's end on a phone, under the brand on a rail or a sidebar.
- `Widget? sideFooter`: What stands at the sidebar's foot.
- `bool showNavigation = true`: Whether a phone's dock shows over the app's own `body`: false while a page of the app's is pushed over a place, and the dock steps away (the rail and the sidebar stay).

`ClayScaffold.branches(…)`: A frame whose places each keep their own stack of pages, starting on its `branches` page (a `ClayScreen` with its own top bar). Also takes `required List<Widget Function(BuildContext)> branches`, `List<GlobalKey<NavigatorState>>? navigatorKeys`, `RawBranchBackBehavior backBehavior = RawBranchBackBehavior.firstDestination`, `bool hideBarOnPush = true`. Without `body`, `topBar`, `showNavigation`.

## Its pieces

`ClayDestination(…)`

- `required Widget icon`: Its glyph: an `Icon` or any widget, drawn at the place's icon size in its text colour.
- `required Widget label`: Its name.
- `Widget? selectedIcon`: Its glyph while it is the current place; null, `icon`.

Used with it: [`ClayScreen`](page.md), [`ClayTopBar`](app-bar.md).

## Navigate a workspace

Choose Search, then switch between phone and desktop. Observe where the look places navigation and whether the current page stays selected.

```dart
import 'package:clay_ui/clay_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => ClayScaffold.branches(
    destinations: const [
      ClayDestination(icon: Icon(LucideIcons.house), label: Text('Home')),
      ClayDestination(icon: Icon(LucideIcons.search), label: Text('Search')),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    branches: [
      (context) => const ClayScreen(
        topBar: ClayTopBar(title: Text('Home')),
        body: Center(child: Text('Home page')),
      ),
      (context) => const ClayScreen(
        topBar: ClayTopBar(title: Text('Search')),
        body: Center(child: Text('Search page')),
      ),
    ],
  );
}
```
