# App shell: `StreamlineScaffold`

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [`StreamlineNavigationBar`](navigation-bar.md) for the bar alone.
- [`StreamlineNavigationRail`](navigation-rail.md) for the rail alone.
- [`StreamlineTabBar`](tabs.md) for the sections of one page.

## How it is made

`StreamlineScaffold(…)`

- `required List<StreamlineDestination> destinations`: The places, each a glyph and a label.
- `required int selectedIndex`: The place shown.
- `required ValueChanged<int> onDestinationSelected`: Receives the chosen place's index.
- `required Widget body`: The page of the selected destination.
- `Widget? header`: The app's name over the rail or sidebar.
- `Widget? action`: A key over the places.
- `Widget? footer`: What stands at the bottom of the sidebar, as the account.
- `bool showNavigation = true`: Whether the navigation shows.
- `RawNavigationModeForWidth modeForWidth = StreamlineScaffold.modeFor`: Which navigation a width gets: a bar under 600 px, a rail under 1024 px, then a sidebar.

Used with it: [`StreamlineDestination`](page.md), [`StreamlineIcon`](instruments.md).

## Navigate a workspace

Choose Search, then switch between phone and desktop. See where the design system puts the navigation, and that the page stays open.

```dart
import 'package:streamline_ui/streamline_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => StreamlineScaffold(
    header: const Text('Workspace'),
    destinations: const [
      StreamlineDestination(
        icon: StreamlineIcon(StreamlineIcons.home),
        label: 'Home',
      ),
      StreamlineDestination(
        icon: StreamlineIcon(StreamlineIcons.search),
        label: 'Search',
      ),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    body: Center(child: Text(selected == 0 ? 'Home page' : 'Search page')),
  );
}
```
