# App shell: `SpectrumScaffold`

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [`SpectrumNavigationBar`](navigation-bar.md) for the bar alone.
- [`SpectrumSideNavigation`](navigation-rail.md) for the rail alone.
- [`SpectrumTabs`](tabs.md) for the sections of one page.

## How it is made

`SpectrumScaffold(…)`

- `required List<SpectrumDestination> destinations`: The pages to switch between, each with an icon and a label.
- `required int selectedIndex`: The index of the page shown.
- `required ValueChanged<int> onDestinationSelected`: Called with the index of the chosen page.
- `required Widget body`: The content of the chosen page.
- `Widget? action`: A button over the end of the page's foot, a `SpectrumFloatingActionButton`, where the places are a bar.
- `Widget? header`: The app's name, above the rail or the sidebar.
- `Widget? footer`: What stands under them: the settings, an account.
- `bool showNavigation = true`: Whether the places show.
- `RawNavigationModeForWidth modeForWidth = modeFor`: Which navigation shows at a given width: a bar on a phone, then a rail, then a sidebar.

`SpectrumScaffold.branches(…)`: A frame whose places each keep pages of their own open, one on another. Also takes `required List<Widget Function(BuildContext)> branches`, `List<GlobalKey<NavigatorState>>? navigatorKeys`, `SpectrumBackBehavior backBehavior = RawBranchBackBehavior.firstDestination`, `bool hideBarOnPush = true`. Without `body`.

Used with it: [`SpectrumDestination`](page.md), [`SpectrumIcon`](page.md).

## Navigate a workspace

Choose Search, then switch between phone and desktop. Observe where the look places navigation and whether the current page stays selected.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => SpectrumScaffold(
    header: const Text('Workspace'),
    destinations: const [
      SpectrumDestination(
        icon: SpectrumIcon(SpectrumIcons.home),
        label: 'Home',
      ),
      SpectrumDestination(
        icon: SpectrumIcon(SpectrumIcons.search),
        label: 'Search',
      ),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    body: Center(child: Text(selected == 0 ? 'Home page' : 'Search page')),
  );
}
```
