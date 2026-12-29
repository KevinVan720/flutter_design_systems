# App shell: `KeycapScaffold`

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [`KeycapNavigationBar`](navigation-bar.md) for the bar alone.
- [`KeycapNavigationRail`](navigation-rail.md) for the rail alone.
- [`KeycapTabBar`](tabs.md) for the sections of one page.

## How it is made

`KeycapScaffold(…)`

- `required List<KeycapDestination> destinations`: The destinations, each an icon and a label, in reading order.
- `required int selectedIndex`: The place on screen.
- `required ValueChanged<int> onDestinationSelected`: Receives the place the reader chooses.
- `required Widget body`: The app's own pages (`KeycapScaffold`); null for `KeycapScaffold.branches`.
- `Widget? header`: Names the app beside its navigation on wider windows.
- `Widget? action`: A square key over the rail's places (600 to 1024): the main action.
- `Widget? wideAction`: The same action as a key with text, under the side column's header (from 1024).
- `Widget? sideFooter`: The side column's foot.
- `bool showNavigation = true`: Whether a phone's bar stands: false while a page of the app's own covers a root (a rail or a side column stays).
- `RawNavigationModeForWidth modeForWidth = KeycapScaffold.modeFor`: How the places show for the shell's width: `modeFor` by default.
- `double? maxTextScale = 1.3`: The most the reader's text size grows the names in the phone's bar and the rail: past it a name prints smaller inside its key.

`KeycapScaffold.branches(…)`: The app's places, each with a stack of pages of its own, starting on its `branches` page. Also takes `required List<Widget Function(BuildContext)> branches`, `List<GlobalKey<NavigatorState>>? navigatorKeys`, `RawBranchBackBehavior backBehavior = RawBranchBackBehavior.firstDestination`, `bool hideBarOnPush = true`. Without `body`.

## Its pieces

`KeycapDestination(…)`

- `required Widget icon`: Its glyph: an `Icon` (sized and coloured by the bar, the rail or the side column), an SVG, a painted mark.
- `required Widget label`: Its name: a `Text`, or any widget laid out as given.
- `String? semanticLabel`: What a screen reader calls it: `label`'s text when it is a `Text`.

Used with it: [`KeycapScreen`](page.md).

## Navigate a workspace

Choose Search, then switch between phone and desktop. Observe where the look places navigation and whether the current page stays selected.

```dart
import 'package:keycap_ui/keycap_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => KeycapScaffold.branches(
    header: const Text('Workspace'),
    destinations: const [
      KeycapDestination(icon: Icon(LucideIcons.house), label: Text('Home')),
      KeycapDestination(icon: Icon(LucideIcons.search), label: Text('Search')),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    branches: [
      (context) => const KeycapScreen(body: Center(child: Text('Home page'))),
      (context) => const KeycapScreen(body: Center(child: Text('Search page'))),
    ],
  );
}
```
