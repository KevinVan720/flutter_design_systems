# App shell: `GlossAppShell`

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [`GlossNavigationBar`](navigation-bar.md) for the bar alone.
- [`GlossNavigationRail`](navigation-rail.md) for the rail alone.
- [`GlossTabBar`](tabs.md) for the sections of one page.

## How it is made

`GlossAppShell(…)`

- `required List<GlossDestination> destinations`: The destinations, each an icon and a label, in reading order.
- `required List<Widget Function(BuildContext)> branches`: Builds each place’s first page; each place keeps its own pages, and choosing it again returns to its first.
- `int? selectedIndex`: The place on screen.
- `ValueChanged<int>? onDestinationSelected`: Receives the place the reader chooses.
- `Widget? header`: Names the app beside its navigation on wider windows.
- `Widget? footer`: What stands at the sidebar's foot: the account, say.
- `Widget? action`: The app's one act, a `GlossActKey`: in a phone's bar, its last cell; atop the rail and the sidebar, under `header`.
- `List<GlobalKey<NavigatorState>>? navigatorKeys`: The places' navigators' keys, to push in a place from outside (a notification opening a record); null: the frame's own.
- `RawBranchBackBehavior backBehavior = RawBranchBackBehavior.firstDestination`: Where back goes from a place at its root page.
- `bool hideBarOnPush = true`: Whether a phone's bar steps away while a page is pushed over a place's root (a rail or a sidebar stays).

`GlossAppShell.router(…)`: A frame round `body`, the page a router shows for the place at `selectedIndex`: the router keeps each place's pages (go_router's `StatefulNavigationShell`), and `onDestinationSelected` asks it for another place. Also takes `required Widget body`, `bool showBar = true`. Without `branches`, `navigatorKeys`, `backBehavior`, `hideBarOnPush`.

## Its pieces

`GlossDestination(…)`

- `required Widget icon`: Its glyph: an `Icon` (sized and coloured by the bar, the rail or the sidebar), an SVG, a painted mark.
- `required Widget label`: Its name.
- `String? semanticLabel`: Spoken name for content that has no plain text.
- `Widget? selectedIcon`: Its glyph while it is the current place; `icon` when null.

Used with it: [`GlossBrand`](page.md), [`GlossScreen`](page.md), [`GlossTopBar`](app-bar.md).

## Navigate a workspace

Choose Search, then switch between phone and desktop. Observe where the look places navigation and whether the current page stays selected.

```dart
import 'package:gloss_ui/gloss_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => GlossAppShell(
    header: const GlossBrand('Workspace'),
    destinations: const [
      GlossDestination(label: Text('Home'), icon: Icon(LucideIcons.house)),
      GlossDestination(label: Text('Search'), icon: Icon(LucideIcons.search)),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    branches: [
      (context) => const GlossScreen(
        topBar: GlossTopBar(title: Text('Home')),
        body: Center(child: Text('Home page')),
      ),
      (context) => const GlossScreen(
        topBar: GlossTopBar(title: Text('Search')),
        body: Center(child: Text('Search page')),
      ),
    ],
  );
}
```
