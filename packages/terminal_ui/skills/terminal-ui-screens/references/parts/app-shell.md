# App shell: `TermScaffold`

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [`TermNavigationBar`](navigation-bar.md) for the bar alone.
- [`TermNavigationRail`](navigation-rail.md) for the rail alone.
- [`TermTabBar`](tabs.md) for the sections of one page.

## How it is made

`TermScaffold(…)`

- `required Widget body`: The screen's content; null with `branches`.
- `Widget? topBar`: Over the body.
- `Widget? statusLine`: Under the body: a `TermStatusLine`.
- `List<TermNavigationDestination> destinations = const []`: The destinations, each an icon and a label, in reading order.
- `int selectedIndex = 0`: The place on screen.
- `ValueChanged<int>? onDestinationSelected`: Receives the place the reader chooses.
- `Widget? title`: Names the app beside its navigation on wider windows.

`TermScaffold.branches(…)`: A shell whose `destinations` each keep their own stack of screens, starting on its `branches` screen: a screen pushed with `Navigator.of(context).push` stands over its place, the rail or the side pane still beside it while a phone's window list steps away (`hideBarOnPush`), and back (Escape, the system's back) pops it. Also takes `required List<Widget Function(BuildContext)> branches`, `List<GlobalKey<NavigatorState>>? navigatorKeys`, `RawBranchBackBehavior backBehavior = RawBranchBackBehavior.firstDestination`, `bool hideBarOnPush = true`. Without `body`.

Used with it: [`TermNavigationDestination`](screen.md), [`TermScreen`](screen.md).

## Navigate a workspace

Choose Search, then switch between phone and desktop. Observe where the look places navigation and whether the current page stays selected.

```dart
import 'package:terminal_ui/terminal_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => TermScaffold.branches(
    title: Text('workspace'),
    destinations: const [
      TermNavigationDestination(label: Text('home'), glyph: Text('~')),
      TermNavigationDestination(label: Text('search'), glyph: Text('/')),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    branches: [
      (context) =>
          const TermScreen(title: Text('home'), body: Text('home page')),
      (context) =>
          const TermScreen(title: Text('search'), body: Text('search page')),
    ],
  );
}
```
