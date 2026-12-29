# App shell: `Fluent2AppShell`

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [`Fluent2NavigationBar`](navigation-bar.md) for the bar alone.
- [`Fluent2NavigationRail`](navigation-rail.md) for the rail alone.
- [`Fluent2TabList`](tabs.md) for the sections of one page.

## How it is made

`Fluent2AppShell(…)`

- `required List<Fluent2NavItem> destinations`: The destinations, each an icon and a label, in reading order.
- `required int selectedIndex`: The place on screen.
- `required ValueChanged<int>? onDestinationSelected`: Receives the place the reader chooses.
- `required Widget body`: The app's pages; null with `branches`.
- `Fluent2ShellAction? action`: The app's one act from every place.
- `Widget? header`: Names the app beside its navigation on wider windows.
- `double sidebarWidth = defaultSidebarWidth`: The pane's width.

`Fluent2AppShell.branches(…)`: A shell whose places each keep a navigator of their own, starting on its `branches` page: a page pushed on a place keeps the rail or the pane, and back pops it, then goes where `backBehavior` says. Also takes `required List<Widget Function(BuildContext)> branches`, `List<GlobalKey<NavigatorState>>? navigatorKeys`, `RawBranchBackBehavior backBehavior = RawBranchBackBehavior.firstDestination`. Without `body`.

## Its pieces

`Fluent2NavItem(icon, label, selectedIcon, labelWidget)`

- `Widget icon`: The destination's glyph.
- `String label`: The destination's word, under the glyph and spoken.
- `Widget? selectedIcon`: The glyph while selected (Fluent's filled design); null wears `icon`'s filled twin.
- `Widget? labelWidget`: `label` as a widget of the app's own, drawn in its place; `label` still names it (for a screen reader, search and type-ahead).

Used with it: [`Fluent2AppBar`](app-bar.md), [`Fluent2Scaffold`](page.md), [`Fluent2ShellAction`](page.md).

## Navigate a workspace

Choose Search, then switch between phone and desktop. Observe where the look places navigation and whether the current page stays selected.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => Fluent2AppShell.branches(
    header: const Text('Workspace'),
    destinations: const [
      Fluent2NavItem(Icon(Fluent2Icons.home), 'Home'),
      Fluent2NavItem(Icon(Fluent2Icons.search), 'Search'),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    branches: [
      (context) => const Fluent2Scaffold(
        topBar: Fluent2AppBar(title: Text('Home')),
        body: Center(child: Text('Home page')),
      ),
      (context) => const Fluent2Scaffold(
        topBar: Fluent2AppBar(title: Text('Search')),
        body: Center(child: Text('Search page')),
      ),
    ],
  );
}
```
