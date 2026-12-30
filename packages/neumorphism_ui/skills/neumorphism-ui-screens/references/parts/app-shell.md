# App shell: `NeumorphicAppShell`

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [`NeumorphicNavigationBar`](navigation-bar.md) for the bar alone.
- [`NeumorphicNavigationRail`](navigation-rail.md) for the rail alone.
- [`NeumorphicTabBar`](tabs.md) for the sections of one page.

## How it is made

`NeumorphicAppShell(…)`

- `required List<NeumorphicDestination> destinations`: The destinations, each an icon and a label, in reading order.
- `required List<Widget Function(BuildContext)> branches`: Builds each place’s first page; each place keeps its own pages, and choosing it again returns to its first.
- `int? selectedIndex`: The place on screen.
- `ValueChanged<int>? onDestinationSelected`: Receives the place the reader chooses.
- `Widget? header`: Names the app beside its navigation on wider windows.
- `Widget? footer`: What is at the bottom of the sidebar, such as the account.
- `List<GlobalKey<NavigatorState>>? navigatorKeys`: The keys of the destinations' navigators, to open a page from elsewhere, such as from a notification.
- `RawBranchBackBehavior backBehavior = RawBranchBackBehavior.firstDestination`: Where "back" leads from the first page of a destination.
- `bool hideBarOnPush = true`: Whether the bar is hidden while a page is open over the first one of a destination.
- `double sidebarWidth = neumorphicPilasterWidth`: The width of the sidebar.

## Its pieces

`NeumorphicBrandRow(…)`

- `required Widget name`: The name of the app.
- `Widget? mark`: The mark before the name, such as your logo; null shows Neumorphism's.

Used with it: [`NeumorphicAppBar`](app-bar.md), [`NeumorphicDestination`](page.md), [`NeumorphicScaffold`](page.md).

## Navigate a workspace

Choose Search, then switch between phone and desktop. See where the design system puts the navigation, and that the page stays open.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => NeumorphicAppShell(
    header: const NeumorphicBrandRow(name: Text('Workspace')),
    destinations: const [
      NeumorphicDestination(
        label: Text('Home'),
        icon: Icon(NeumorphicGlyphs.house),
      ),
      NeumorphicDestination(
        label: Text('Search'),
        icon: Icon(NeumorphicGlyphs.search),
      ),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    branches: [
      (context) => const NeumorphicScaffold(
        topBar: NeumorphicAppBar(title: Text('Home')),
        body: Center(child: Text('Home page')),
      ),
      (context) => const NeumorphicScaffold(
        topBar: NeumorphicAppBar(title: Text('Search')),
        body: Center(child: Text('Search page')),
      ),
    ],
  );
}
```
