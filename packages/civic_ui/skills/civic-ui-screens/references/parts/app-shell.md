# App shell: `CivicAppShell`

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [`CivicNavigationBar`](navigation-bar.md) for the bar alone.
- [`CivicNavigationBar`](navigation-rail.md) for the rail alone.
- [`CivicTabBar`](tabs.md) for the sections of one page.

## How it is made

`CivicAppShell(…)`

- `required List<CivicNavigationDestination> destinations`: The destinations, each an icon and a label, in reading order.
- `required int selectedIndex`: The place on screen.
- `required ValueChanged<int>? onDestinationSelected`: Receives the place the reader chooses.
- `required Widget child`: The page, or the router's branches; null with `branches`.
- `CivicShellAction? action`: The app's one act.
- `String? brand`: Names the app beside its navigation on wider windows.
- `bool showPlaces = true`: Whether a phone shows the places' bar.

`CivicAppShell.branches(…)`: A frame whose places each keep their own stack of pages, starting on its `branches` page. Also takes `required List<Widget Function(BuildContext)> branches`, `List<GlobalKey<NavigatorState>>? navigatorKeys`, `RawBranchBackBehavior backBehavior = RawBranchBackBehavior.firstDestination`, `bool hideBarOnPush = true`. Without `child`.

## Its pieces

`CivicNavigationDestination(…)`

- `required Widget icon`: Its glyph, in the `CivicNavigationBar` (the side navigation is words alone).
- `required String label`: Its name, always shown.
- `Widget? labelWidget`: What stands in place of `label`'s words (a label with a count, words in two styles); null shows `label`, which stays its name to a screen reader.
- `Widget? selectedIcon`: Its glyph while it is the current place; null keeps `icon`.

`CivicScreen(…)`

- `required Widget body`: The page's content.
- `Widget? topBar`: The band across the top: a `CivicTopBar`; null draws none.
- `bool scroll = true`: Whether the page scrolls the body (false: the body scrolls itself).
- `bool fullBleed = false`: Whether the body stands edge to edge, without the reading column.
- `String? skipLinkLabel`: The skip link's words, in the reader's language; null shows none.

`CivicShellAction(…)`

- `required Widget icon`: Its glyph, an `Icon` or any widget.
- `required void Function(BuildContext) onPressed`: What it does, run with a context under the app's navigator.
- `String? label`: Its text: what a screen reader says, and from 1024 wide what the button says.
- `bool accent = false`: Whether it stands in the action colour; otherwise in the text colour.

Used with it: [`CivicTopBar`](page.md).

## Navigate a workspace

Choose Search, then switch between phone and desktop. Observe where the look places navigation and whether the current page stays selected.

```dart
import 'package:civic_ui/civic_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => CivicAppShell.branches(
    brand: 'Workspace',
    destinations: const [
      CivicNavigationDestination(icon: Icon(LucideIcons.house), label: 'Home'),
      CivicNavigationDestination(
        icon: Icon(LucideIcons.search),
        label: 'Search',
      ),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    branches: [
      (context) => const CivicScreen(
        topBar: CivicTopBar(title: Text('Home')),
        body: Center(child: Text('Home page')),
      ),
      (context) => const CivicScreen(
        topBar: CivicTopBar(title: Text('Search')),
        body: Center(child: Text('Search page')),
      ),
    ],
  );
}
```
