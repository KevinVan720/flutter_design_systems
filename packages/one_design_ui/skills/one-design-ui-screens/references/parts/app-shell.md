# App shell: `OneScaffold`

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [`OneNavigationBar`](navigation-bar.md) for the bar alone.
- [`OneNavigationRail`](navigation-rail.md) for the rail alone.
- [`OneTabBar`](tabs.md) for the sections of one page.

## How it is made

`OneScaffold(…)`

- `required List<OneDestination> destinations`: The pages to switch between, each with an icon and a label, and `selectedIcon` for the page that is open.
- `required int selectedIndex`: The index of the page shown.
- `required ValueChanged<int> onDestinationSelected`: Called with the index of the chosen page.
- `required Widget body`: The content of the chosen page.
- `Widget? floatingAction`: The app's main action, beside a phone's bar.
- `List<Widget> sideActions = const []`: Buttons at the top of the list at the side.
- `List<Widget> sideChildren = const []`: What stands under the pages in that list, such as the app's projects.
- `bool showNavigation = true`: Whether a phone's bar shows; it goes away while a page is open over the place.
- `OneBarPlace? bar`: Whether a phone's bar floats or stands at the foot.
- `OneGlow? glow`: The soft colour of the open place, for a place whose page has one (`OneScreen.glow`): in a wide window it lies behind the list at the side too.

`OneScaffold.branches(…)`: The `destinations` round a navigator for each of them, which begins on its page of `branches`. Also takes `required List<Widget Function(BuildContext)> branches`, `List<GlobalKey<NavigatorState>>? navigatorKeys`, `OneBackBehavior backBehavior = RawBranchBackBehavior.firstDestination`, `bool hideBarOnPush = true`. Without `body`.

## Its pieces

`OneBarPlace`: `floating`, `fixed`

`OneGlow(…)`

- `Color? color`: The colour where it is strongest; made from the accent when null.
- `Color? page`: The colour of the page it lies on; the theme's when null.
- `Alignment place = const Alignment(0, 0.54)`: Where on the page it is strongest.

Used with it: [`OneDestination`](page.md), [`OneIcon`](page.md).

## Navigate a workspace

Choose Search, then switch between phone and desktop. Observe where the look places navigation and whether the current page stays selected.

```dart
import 'package:one_design_ui/one_design_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => OneScaffold(
    destinations: const [
      OneDestination(icon: OneIcon(OneIcons.home), label: 'Home'),
      OneDestination(icon: OneIcon(OneIcons.search), label: 'Search'),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    body: Center(child: Text(selected == 0 ? 'Home page' : 'Search page')),
  );
}
```
