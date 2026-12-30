# App shell: `CyberdeckScaffold`

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [`CyberdeckTabBar`](tabs.md) for the sections of one page.

## How it is made

`CyberdeckScaffold(…)`

- `required List<CyberdeckDestination> destinations`: The destinations.
- `required int selectedIndex`: The current place.
- `required ValueChanged<int> onDestinationSelected`: Called with the place chosen.
- `required Widget body`: The current page; null for `CyberdeckScaffold.branches`.
- `Widget? header`: The side column's header (from 1024): the app's name.
- `Widget? action`: The main action, over the rail's destinations and under the side column's header.
- `Widget? sideFooter`: The side column's foot.
- `bool showNavigation = true`: Whether the navigation bar shows on a phone.
- `RawNavigationModeForWidth modeForWidth = CyberdeckScaffold.modeFor`: How the destinations show at the shell's width.

`CyberdeckScaffold.branches(…)`: An app frame in which every page in `branches` has its own navigator. Also takes `required List<Widget Function(BuildContext)> branches`, `List<GlobalKey<NavigatorState>>? navigatorKeys`, `bool hideBarOnPush = true`. Without `body`.

## Its pieces

`CyberdeckDestination(…)`

- `required Widget icon`: The icon.
- `Widget? selectedIcon`: The icon while the page is chosen; null takes `icon`.
- `required Widget label`: The name.
- `String? semanticLabel`: The name for a screen reader; null reads the `label`.

Used with it: [`CyberdeckScreen`](page.md).

## Navigate a workspace

Choose Search, then switch between phone and desktop. See where the design system puts the navigation, and that the page stays open.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => CyberdeckScaffold.branches(
    header: const Text('Workspace'),
    destinations: const [
      CyberdeckDestination(icon: Icon(LucideIcons.house), label: Text('Home')),
      CyberdeckDestination(
        icon: Icon(LucideIcons.search),
        label: Text('Search'),
      ),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    branches: [
      (context) =>
          const CyberdeckScreen(body: Center(child: Text('Home page'))),
      (context) =>
          const CyberdeckScreen(body: Center(child: Text('Search page'))),
    ],
  );
}
```
