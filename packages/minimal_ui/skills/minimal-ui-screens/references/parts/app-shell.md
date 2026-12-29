# App shell: `MinimalAppShell`

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [`MinimalNavigationBar`](navigation-bar.md) for the bar alone.
- [`MinimalNavigationRail`](navigation-rail.md) for the rail alone.
- [`MinimalTabBar`](tabs.md) for the sections of one page.

## How it is made

`MinimalAppShell(…)`

- `required List<MinimalNavItem> destinations`: The destinations, each an icon and a label, in reading order.
- `required int selectedIndex`: The place on screen.
- `required ValueChanged<int>? onDestinationSelected`: Receives the place the reader chooses.
- `required Widget body`: The app's pages; null with `branches`.
- `MinimalShellAction? action`: The app's one act from every place.
- `Widget? header`: Names the app beside its navigation on wider windows.
- `double sidebarWidth = defaultSidebarWidth`: The sidebar's width.
- `bool extended = true`: Whether a wide shell shows the sidebar (true) or folds it to the rail (false).
- `ValueChanged<bool>? onExtendedChanged`: Called with the `extended` the person asks for from the key at the sidebar's head or the folded rail's top; null: no key, the caller alone folds it.

`MinimalAppShell.branches(…)`: A shell whose places each keep a navigator of their own, starting on its `branches` page: a page pushed on a place keeps the rail or the sidebar, and back pops it, then goes where `backBehavior` says. Also takes `required List<Widget Function(BuildContext)> branches`, `List<GlobalKey<NavigatorState>>? navigatorKeys`, `RawBranchBackBehavior backBehavior = RawBranchBackBehavior.firstDestination`. Without `body`.

## Its pieces

`MinimalShellAction(…)`

- `required Widget icon`: The glyph it wears.
- `required void Function(BuildContext) onPressed`: What it does, given the context it was pressed in.
- `String? label`: What the act does, announced for the icon-only square; null says the localized "New".
- `bool primary = false`: Accent-fill the square for the app whose act IS its standing invitation; otherwise it wears the text colour.

Used with it: [`MinimalAppBar`](app-bar.md), [`MinimalNavItem`](page.md), [`MinimalScaffold`](page.md).

## Navigate a workspace

Choose Search, then switch between phone and desktop. Observe where the look places navigation and whether the current page stays selected.

```dart
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:minimal_ui/minimal_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => MinimalAppShell.branches(
    header: const Text('Workspace'),
    destinations: const [
      MinimalNavItem(Icon(LucideIcons.house), 'Home'),
      MinimalNavItem(Icon(LucideIcons.search), 'Search'),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    branches: [
      (context) => const MinimalScaffold(
        topBar: MinimalAppBar(title: 'Home'),
        body: Center(child: Text('Home page')),
      ),
      (context) => const MinimalScaffold(
        topBar: MinimalAppBar(title: 'Search'),
        body: Center(child: Text('Search page')),
      ),
    ],
  );
}
```
