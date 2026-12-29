# App shell: `BacklitScaffold`

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [`BacklitNavigationBar`](navigation-bar.md) for the bar alone.
- [`BacklitNavigationRail`](navigation-rail.md) for the rail alone.
- [`BacklitTabBar`](tabs.md) for the sections of one page.

## How it is made

`BacklitScaffold(…)`

- `required List<BacklitDestination> destinations`: The places, each an icon and a label.
- `required int selectedIndex`: The place shown.
- `required ValueChanged<int> onDestinationSelected`: Receives the chosen place's index.
- `required Widget body`: The page of the chosen place.
- `Widget? header`: The app's name over the rail or the sidebar.
- `Widget? footer`: What stands at the foot of the rail or the sidebar, such as who is signed in.
- `bool showNavigation = true`: Whether the bar shows on a phone; false while a page is open over the place.
- `RawNavigationModeForWidth modeForWidth = modeFor`: Which navigation a width gets: a bar on a phone, then a rail, then a sidebar.

## Its pieces

`BacklitDestination(…)`

- `required Widget icon`: Its icon.
- `required String label`: Its name.
- `String? badge`: A short count after the name, where the names stand beside the icons.

Used with it: [`BacklitIcon`](page.md).

## Navigate a workspace

Choose Search, then switch between phone and desktop. Observe where the look places navigation and whether the current page stays selected.

```dart
import 'package:backlit_ui/backlit_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => BacklitScaffold(
    header: const Text('Workspace'),
    destinations: const [
      BacklitDestination(icon: BacklitIcon(BacklitIcons.home), label: 'Home'),
      BacklitDestination(
        icon: BacklitIcon(BacklitIcons.search),
        label: 'Search',
      ),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    body: Center(child: Text(selected == 0 ? 'Home page' : 'Search page')),
  );
}
```
