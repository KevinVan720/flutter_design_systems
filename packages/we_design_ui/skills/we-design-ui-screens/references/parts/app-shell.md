# App shell: `WeScaffold`

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [`WeNavigationBar`](navigation-bar.md) for the bar alone.
- [`WeNavigationRail`](navigation-rail.md) for the rail alone.
- [`WeTabBar`](tabs.md) for the sections of one page.

## How it is made

`WeScaffold(…)`

- `required List<WeDestination> destinations`: The places, in order.
- `required int selectedIndex`: Which is open.
- `required ValueChanged<int> onDestinationSelected`: Called with the place chosen.
- `required Widget body`: The open page. It ends over a phone's bar, and over its keyboard, which covers the bar.
- `Widget? header`: What stands over the places in the bar at the side, such as the reader's picture.
- `Widget? footer`: What stands at the foot of the bar at the side, such as a button for the settings.
- `bool showNavigation = true`: Whether the bar shows on a phone; it goes where a page is open over the place.
- `RawNavigationModeForWidth modeForWidth = modeFor`: Which navigation a width gets.

`WeScaffold.branches(…)`: The `destinations` round a navigator for each of them, which begins on its page of `branches`. Also takes `required List<Widget Function(BuildContext)> branches`, `List<GlobalKey<NavigatorState>>? navigatorKeys`, `WeBackBehavior backBehavior = RawBranchBackBehavior.firstDestination`, `bool hideBarOnPush = true`. Without `body`.

Used with it: [`WeAvatar`](avatar.md), [`WeDestination`](page.md), [`WeIcon`](page.md).

## Navigate a workspace

Choose Search, then switch between phone and desktop. Observe where the look places navigation and whether the current page stays selected.

```dart
import 'package:we_design_ui/we_design_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => WeScaffold(
    header: const WeAvatar(initials: 'MC', semanticLabel: 'Mara Chen'),
    destinations: const [
      WeDestination(icon: WeIcon(WeIcons.home), label: 'Home'),
      WeDestination(icon: WeIcon(WeIcons.search), label: 'Search'),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    body: Center(child: Text(selected == 0 ? 'Home page' : 'Search page')),
  );
}
```
