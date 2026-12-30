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
- `Widget? footer`: What stands at the bottom of the sidebar, such as the account.
- `Widget? action`: The app's main action, a `GlossActKey`: at the end of the bottom bar, or under `header` in the rail and the sidebar.
- `List<GlobalKey<NavigatorState>>? navigatorKeys`: Navigator keys for the destinations, to push a page from outside, as from a notification; null creates them.
- `RawBranchBackBehavior backBehavior = RawBranchBackBehavior.firstDestination`: Where back goes from a destination's first page.
- `bool hideBarOnPush = true`: Whether a pushed page hides the bottom bar on a phone.

`GlossAppShell.router(…)`: Navigation around `body`, for a router that keeps the pages itself, such as go_router's `StatefulNavigationShell`. Also takes `required Widget body`, `bool showBar = true`. Without `branches`, `navigatorKeys`, `backBehavior`, `hideBarOnPush`.

## Its pieces

`GlossDestination(…)`

- `required Widget icon`: The icon; an `Icon` takes the bar's size and colour.
- `required Widget label`: Its name.
- `String? semanticLabel`: The name for a screen reader, where the label isn't text.
- `Widget? selectedIcon`: The icon while it is selected; `icon` when null.

Used with it: [`GlossBrand`](page.md), [`GlossScreen`](page.md), [`GlossTopBar`](app-bar.md).

## Navigate a workspace

Choose Search, then switch between phone and desktop. See where the design system puts the navigation, and that the page stays open.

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
