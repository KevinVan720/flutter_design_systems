# App shell: `HyperScaffold`

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [`HyperNavigationBar`](navigation-bar.md) for the bar alone.
- [`HyperNavigationRail`](navigation-rail.md) for the rail alone.
- [`HyperTabBar`](tabs.md) for the sections of one page.

## How it is made

`HyperScaffold(…)`

- `required List<HyperDestination> destinations`: The pages to switch between, each with an icon and a label, and a short count in `badge`.
- `required int selectedIndex`: The index of the page shown.
- `required ValueChanged<int> onDestinationSelected`: Called with the index of the chosen page.
- `required Widget body`: The content of the chosen page.
- `Widget? floatingAction`: The app's main action, the round button beside a phone's bar.
- `List<Widget> sideActions = const []`: Buttons at the top of the list at the side.
- `List<Widget> sideChildren = const []`: What stands under the pages in that list, such as the app's projects.
- `bool showNavigation = true`: Whether a phone's bar shows; it goes away while a page is open over the place.
- `HyperBarPlace? bar`: Whether a phone's bar floats over the page (`HyperBarPlace.floating`) or stands at its foot from side to side (`HyperBarPlace.fixed`).
- `HyperBackdrop? backdrop`: A picture behind the page. The bar, the cards and the list at the side are glass over it.

`HyperScaffold.branches(…)`: The `destinations` round a navigator for each of them, which begins on its page of `branches`. Also takes `required List<Widget Function(BuildContext)> branches`, `List<GlobalKey<NavigatorState>>? navigatorKeys`, `HyperBackBehavior backBehavior = RawBranchBackBehavior.firstDestination`, `bool hideBarOnPush = true`. Without `body`.

## Its pieces

`HyperBarPlace`: `floating`, `fixed`

`HyperDestination(…)`

- `required Widget icon`: Its icon: a filled one.
- `required String label`: Its name.
- `String? badge`: A short count: on the icon in the bar, after the name in the list.
- `String? badgeLabel`: What a screen reader says for `badge`: "3 unread" for a 3.

`HyperIcon(icon, …)`

- `HyperIconData icon`: The icon.
- `double? size`: Its size; the `IconTheme`'s when null.
- `Color? color`: Its colour; the `IconTheme`'s when null.
- `double? weight`: How thick its lines are, in the units of its box; 1.75 when null, and finer where a part shows it large.
- `String? semanticLabel`: What a screen reader hears.
- `bool? applyTextScaling`: Whether it grows with the reader's text size; the `IconTheme`'s when null (in Hyper's own theme, it does).

Used with it: [`HyperBackdrop`](page.md), [`HyperCard`](card.md), [`HyperFloatingActionButton`](floating-action-button.md).

## Navigate a workspace

Choose Search, then switch between phone and desktop. Observe where the look places navigation and whether the current page stays selected.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

// A picture of the app's own: here the colours of an evening sky.
const evening = HyperBackdrop(
  shade: Color(0xFF3C4A80),
  picture: DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF2B4380), Color(0xFF8A6A9E), Color(0xFFE3A07E)],
      ),
    ),
  ),
);

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0, notes = 0;

  @override
  Widget build(BuildContext context) => HyperScaffold(
    backdrop: evening,
    destinations: const [
      HyperDestination(icon: HyperIcon(HyperIcons.home), label: 'Home'),
      HyperDestination(icon: HyperIcon(HyperIcons.search), label: 'Search'),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    floatingAction: HyperFloatingActionButton(
      icon: const HyperIcon(HyperIcons.add),
      semanticLabel: 'Add a note',
      onPressed: () => setState(() => notes++),
    ),
    body: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 12,
      children: [
        Text(selected == 0 ? 'Home page' : 'Search page'),
        HyperCard(child: Text('Notes: $notes')),
      ],
    ),
  );
}
```
