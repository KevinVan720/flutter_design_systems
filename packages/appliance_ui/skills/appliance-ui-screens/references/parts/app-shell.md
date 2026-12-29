# App shell: `ApplianceScaffold`

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [`ApplianceNavigationBar`](navigation-bar.md) for the bar alone.
- [`ApplianceNavigationRail`](navigation-rail.md) for the rail alone.
- [`ApplianceTabBar`](tabs.md) for the sections of one page.

## How it is made

`ApplianceScaffold(…)`

- `required List<ApplianceDestination> destinations`: The destinations, each an icon and a label, in reading order.
- `required int selectedIndex`: The place on screen.
- `required ValueChanged<int> onSelected`: Receives the place the reader chooses.
- `required Widget body`: The current place's page; null with `branches`.
- `Widget? header`: Names the app beside its navigation on wider windows.
- `Widget? railLeading`: The rail's top (a brand mark).
- `Widget? sideFooter`: The side panel's foot.
- `String? sideLegend`: The side panel's caps legend over its places.
- `ApplianceShellAction? action`: The app's one act (add, write, capture): a square key at the strip's end on a phone, at the rail's top on a tablet, a wide key under the side panel's `header` on a desk.
- `bool showNavigation = true`: Whether a phone's key strip stands: a router's shell lowers it while a page is pushed on the place.

`ApplianceScaffold.branches(…)`: A frame whose places each keep a navigator of their own, starting on its `branches` page: a page pushed on a place keeps the rail or the side panel, a phone's key strip steps away for it, and back pops it, then goes where `backBehavior` says. Also takes `required List<Widget Function(BuildContext)> branches`, `List<GlobalKey<NavigatorState>>? navigatorKeys`, `RawBranchBackBehavior backBehavior = RawBranchBackBehavior.firstDestination`. Without `body`, `showNavigation`.

## Its pieces

`ApplianceDestination(…)`

- `required Widget icon`: Its glyph: an `Icon`, an SVG or a mark of the app's own, which the key sizes and colours through `IconTheme`.
- `Widget? selectedIcon`: Its glyph while it is the current place; null: `icon`.
- `required Widget label`: Its name: a `Text` in the key's print (said to a screen reader, and measured for the keys' width), or any widget as given.
- `String? badge`: A short figure beside it (a basket's count), in a small display window; null: none.

`ApplianceShellAction(…)`

- `required Widget icon`: The glyph it wears: an `Icon`, an SVG or a mark of the app's own, sized and coloured through `IconTheme`.
- `required void Function(BuildContext) onPressed`: What it does, run with a context under the app's navigator.
- `Widget? label`: Its name: the side panel's key prints it (a `Text` in the key's lettering, or any widget as given), and a screen reader says a `Text`'s words.
- `bool accent = false`: Whether it is the app's standing invitation: the signal key.

Used with it: [`ApplianceAppBar`](app-bar.md), [`ApplianceScreen`](page.md).

## Navigate a workspace

Choose Search, then switch between phone and desktop. Observe where the look places navigation and whether the current page stays selected.

```dart
import 'package:appliance_ui/appliance_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => ApplianceScaffold.branches(
    header: const Text('Workspace'),
    destinations: const [
      ApplianceDestination(icon: Icon(LucideIcons.house), label: Text('Home')),
      ApplianceDestination(
        icon: Icon(LucideIcons.search),
        label: Text('Search'),
      ),
    ],
    selectedIndex: selected,
    onSelected: (next) => setState(() => selected = next),
    branches: [
      (context) => const ApplianceScreen(
        topBar: ApplianceAppBar(title: Text('Home')),
        body: Center(child: Text('Home page')),
      ),
      (context) => const ApplianceScreen(
        topBar: ApplianceAppBar(title: Text('Search')),
        body: Center(child: Text('Search page')),
      ),
    ],
  );
}
```
