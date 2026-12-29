# App shell: `AuroraScaffold`

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [`AuroraNavigationBar`](navigation-bar.md) for the bar alone.
- [`AuroraNavigationRail`](navigation-rail.md) for the rail alone.
- [`AuroraTabBar`](tabs.md) for the sections of one page.

## How it is made

`AuroraScaffold(…)`

- `required List<AuroraDestination> destinations`: The pages to switch between, each with an icon and a label.
- `required int selectedIndex`: The index of the page shown.
- `required ValueChanged<int> onDestinationSelected`: Called with the index of the chosen page.
- `required Widget body`: The content of the chosen page.
- `Widget? header`: The app's name, above the rail or the sidebar.
- `Widget? footer`: What stands at the foot of the wide column, such as who is signed in.
- `bool showNavigation = true`: Whether the bar shows on a phone; it slides away where a page is open over the place.
- `RawNavigationModeForWidth modeForWidth = modeFor`: Which navigation shows at a given width: a bar on a phone, then a rail, then a sidebar.

`AuroraScaffold.branches(…)`: The `destinations` round a navigator for each of them, which begins on its page of `branches`. Also takes `required List<Widget Function(BuildContext)> branches`, `List<GlobalKey<NavigatorState>>? navigatorKeys`, `AuroraBackBehavior backBehavior = RawBranchBackBehavior.firstDestination`, `bool hideBarOnPush = true`. Without `body`.

Used with it: [`AuroraDestination`](page.md), [`AuroraIcon`](light.md).

## Navigate a workspace

Choose Search, then switch between phone and desktop. Observe where the look places navigation and whether the current page stays selected.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => AuroraScaffold(
    header: const Text('Workspace'),
    destinations: const [
      AuroraDestination(icon: AuroraIcon(AuroraIcons.home), label: 'Home'),
      AuroraDestination(icon: AuroraIcon(AuroraIcons.search), label: 'Search'),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    body: Center(child: Text(selected == 0 ? 'Home page' : 'Search page')),
  );
}
```
