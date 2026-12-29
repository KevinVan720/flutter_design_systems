# App shell: `LedgerAppShell`

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [`LedgerNavBar`](navigation-bar.md) for the bar alone.
- [`LedgerSideBar`](navigation-rail.md) for the rail alone.
- [`LedgerTabs`](tabs.md) for the sections of one page.

## How it is made

`LedgerAppShell(…)`

- `required List<LedgerNavItem> destinations`: The destinations, each an icon and a label, in reading order.
- `required int selectedIndex`: The place on screen.
- `required ValueChanged<int> onDestinationSelected`: Receives the place the reader chooses.
- `required Widget body`: The current place's page, or the router's branches; null with `branches`.
- `Widget? brand`: Names the app beside its navigation on wider windows.
- `bool raised = true`: Whether the middle one of five places is raised: the green disc in the tab bar, the green action in the rail and the side bar.
- `LedgerShellAction? action`: The app's action beside its places.

`LedgerAppShell.branches(…)`: A frame whose places each keep their own stack of pages, starting on its `branches` page. Also takes `required List<Widget Function(BuildContext)> branches`, `List<GlobalKey<NavigatorState>>? navigatorKeys`, `RawBranchBackBehavior backBehavior = RawBranchBackBehavior.firstDestination`, `bool hideBarOnPush = true`. Without `body`.

## Its pieces

`LedgerNavItem(icon, label, …)`

- `Widget icon`: The destination's glyph, usually an `Icon`: drawn at the bar's glyph size in its text colour (`IconTheme`), a left or right chevron or arrow turned in a right-to-left page.
- `String label`: The destination's name, printed and spoken.
- `Widget? selectedIcon`: The glyph while current; null keeps `icon`.

`LedgerNavItem.action(…)`: The app's main action as a tab (the green disc on a phone), whose action in the sidebar says `actionLabel`: "Move money" where the disc is "Move". Also takes `required String actionLabel`. Without `selectedIcon`.

Used with it: [`LedgerScreen`](page.md), [`LedgerShellAction`](page.md), [`LedgerTopBar`](app-bar.md).

## Navigate a workspace

Choose Search, then switch between phone and desktop. Observe where the look places navigation and whether the current page stays selected.

```dart
import 'package:ledger_ui/ledger_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => LedgerAppShell.branches(
    brand: Text('Workspace'),
    destinations: const [
      LedgerNavItem(Icon(LucideIcons.house), 'Home'),
      LedgerNavItem(Icon(LucideIcons.search), 'Search'),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    branches: [
      (context) => const LedgerScreen(
        topBar: LedgerTopBar(title: Text('Home')),
        body: Center(child: Text('Home page')),
      ),
      (context) => const LedgerScreen(
        topBar: LedgerTopBar(title: Text('Search')),
        body: Center(child: Text('Search page')),
      ),
    ],
  );
}
```
