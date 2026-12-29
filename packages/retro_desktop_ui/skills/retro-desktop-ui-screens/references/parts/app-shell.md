# App shell: `RetroDesktopAppShell`

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [`RetroDesktopNavigationBar`](navigation-bar.md) for the bar alone.
- [`RetroDesktopNavigationRail`](navigation-rail.md) for the rail alone.
- [`RetroDesktopTabBar`](tabs.md) for the sections of one page.

## How it is made

`RetroDesktopAppShell(…)`

- `required List<RetroDesktopNavItem> destinations`: The destinations, each an icon and a label, in reading order.
- `required int selectedIndex`: The place on screen.
- `required ValueChanged<int> onDestinationSelected`: Receives the place the reader chooses.
- `required Widget body`: The app's own pages (`RetroDesktopAppShell`); null for `RetroDesktopAppShell.branches`.
- `String? brand`: Names the app beside its navigation on wider windows.
- `RetroDesktopAppAction? action`: The app's one act.
- `List<RetroDesktopUtility> utility = const []`: Small facts at the menu bar's end (synced, an hour).
- `String? initials`: The account's two letters, at the menu bar's end.
- `RawNavigationModeForWidth modeForWidth = RetroDesktopAppShell.modeFor`: How the places show for the shell's width: `modeFor` by default.
- `bool showNavigation = true`: Whether the phone's strip shows: false while a page of the app's own covers a place's first page.

`RetroDesktopAppShell.branches(…)`: The app's places, each with a stack of pages of its own, starting on its `branches` page. Also takes `required List<Widget Function(BuildContext)> branches`, `List<GlobalKey<NavigatorState>>? navigatorKeys`, `RawBranchBackBehavior backBehavior = RawBranchBackBehavior.firstDestination`, `bool hideBarOnPush = true`. Without `body`.

## Its pieces

`RetroDesktopAppAction(…)`

- `required Widget icon`: Its glyph.
- `required String label`: Its name, to a screen reader and in its tooltip.
- `required VoidCallback onPressed`: Called when it is pressed.
- `bool accent = false`: Whether its glyph wears the highlight (the app's standing invitation).

`RetroDesktopUtility(text, …)`

- `String text`: The text displayed by this part.
- `Widget? icon`: Its glyph, usually an `Icon`, at 15 in the menu bar's text colour (or the highlight's).
- `bool highlighted = false`: Whether this item receives the active highlight.

Used with it: [`RetroDesktopAppBar`](app-bar.md), [`RetroDesktopNavItem`](page.md), [`RetroDesktopScaffold`](page.md).

## Navigate a workspace

Choose Search, then switch between phone and desktop. Observe where the look places navigation and whether the current page stays selected.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => RetroDesktopAppShell.branches(
    brand: 'Workspace',
    destinations: const [
      RetroDesktopNavItem(
        label: 'Home',
        short: 'Home',
        icon: Icon(RetroDesktopGlyphs.folder),
      ),
      RetroDesktopNavItem(
        label: 'Search',
        short: 'Search',
        icon: Icon(RetroDesktopGlyphs.search),
      ),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    branches: [
      (context) => const RetroDesktopScaffold(
        appBar: RetroDesktopAppBar(title: Text('Home')),
        body: Center(child: Text('Home page')),
      ),
      (context) => const RetroDesktopScaffold(
        appBar: RetroDesktopAppBar(title: Text('Search')),
        body: Center(child: Text('Search page')),
      ),
    ],
  );
}
```
