# App shell: `NothingScaffold`

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [`NothingNavigationBar`](navigation-bar.md) for the bar alone.
- [`NothingNavigationRail`](navigation-rail.md) for the rail alone.
- [`NothingTabBar`](tabs.md) for the sections of one page.

## How it is made

`NothingScaffold(…)`

- `required List<NothingDestination> destinations`: The pages to switch between, each with an icon and a label.
- `required int selectedIndex`: The index of the page shown.
- `required ValueChanged<int> onDestinationSelected`: Called with the index of the chosen page.
- `required Widget body`: The content of the chosen page.
- `Widget? action`: The round button beside the bar of a phone, for the main action of a page. A wide window does not show it.
- `Widget? header`: The app's name, above the rail or the sidebar.
- `Widget? footer`: What stands at the foot of the sidebar, for example who is signed in.
- `bool showNavigation = true`: Whether the bar of a phone shows. It slides out of the window when this turns false.
- `RawNavigationModeForWidth modeForWidth = modeFor`: Which navigation shows at a given width: a bar on a phone, then a rail, then a sidebar.

`NothingScaffold.branches(…)`: The `destinations` round a navigator for each of them, which begins on its page of `branches`. Also takes `required List<Widget Function(BuildContext)> branches`, `List<GlobalKey<NavigatorState>>? navigatorKeys`, `NothingBackBehavior backBehavior = RawBranchBackBehavior.firstDestination`, `bool hideBarOnPush = true`. Without `body`.

Used with it: [`NothingDestination`](page.md), [`NothingIcon`](marks.md).

## Navigate a workspace

Choose Search, then switch between phone and desktop. Observe where the look places navigation and whether the current page stays selected.

```dart
import 'package:nothing_ui/nothing_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => NothingScaffold(
    header: const Text('Workspace'),
    destinations: const [
      NothingDestination(icon: NothingIcon(NothingIcons.home), label: 'Home'),
      NothingDestination(
        icon: NothingIcon(NothingIcons.search),
        label: 'Search',
      ),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    body: Center(child: Text(selected == 0 ? 'Home page' : 'Search page')),
  );
}
```
