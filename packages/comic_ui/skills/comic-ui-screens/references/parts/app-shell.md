# App shell: `ComicAppShell`

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [`ComicNavigationBar`](navigation-bar.md) for the bar alone.
- [`ComicNavigationRail`](navigation-rail.md) for the rail alone.
- [`ComicTabBar`](tabs.md) for the sections of one page.

## How it is made

`ComicAppShell(…)`

- `required List<ComicNavItem> destinations`: The destinations, each an icon and a label, in reading order.
- `required int selectedIndex`: The place on screen.
- `required ValueChanged<int> onDestinationSelected`: Receives the place the reader chooses.
- `required Widget body`: The app's own pages (`ComicAppShell`); null for `ComicAppShell.branches`.
- `String? brand`: Names the app beside its navigation on wider windows.
- `ComicAppAction? action`: The app's one act.
- `RawNavigationModeForWidth modeForWidth = ComicAppShell.modeFor`: How the places show for the shell's width: `modeFor` by default.
- `bool showNavigation = true`: Whether the tab bar shows: false while a page of the app's own covers a place's first page.

`ComicAppShell.branches(…)`: The app's places, each with a stack of pages of its own, starting on its `branches` page. Also takes `required List<Widget Function(BuildContext)> branches`, `List<GlobalKey<NavigatorState>>? navigatorKeys`, `RawBranchBackBehavior backBehavior = RawBranchBackBehavior.firstDestination`, `bool hideBarOnPush = true`. Without `body`.

## Its pieces

`ComicAppAction(…)`

- `Widget? labelWidget`: The label as a widget, drawn in its place: a `Text` is lettered as the string is; any other widget is laid out as given.
- `required Widget icon`: Its glyph.
- `required String label`: Its text: under it in the tab bar, beside its glyph on a desktop, and its name to a screen reader.
- `required VoidCallback onPressed`: Called when it is pressed.
- `bool accent = true`: Whether it wears the act's colour (the app's standing invitation); false: a plain square.

Used with it: [`ComicNavItem`](page.md), [`ComicScaffold`](page.md).

## Navigate a workspace

Choose Search, then switch between phone and desktop. Observe where the look places navigation and whether the current page stays selected.

```dart
import 'package:comic_ui/comic_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => ComicAppShell.branches(
    brand: 'Workspace',
    destinations: const [
      ComicNavItem(label: 'Home', short: 'Home', icon: Icon(ComicGlyphs.house)),
      ComicNavItem(
        label: 'Search',
        short: 'Search',
        icon: Icon(ComicGlyphs.search),
      ),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    branches: [
      (context) => const ComicScaffold(body: Center(child: Text('Home page'))),
      (context) =>
          const ComicScaffold(body: Center(child: Text('Search page'))),
    ],
  );
}
```
