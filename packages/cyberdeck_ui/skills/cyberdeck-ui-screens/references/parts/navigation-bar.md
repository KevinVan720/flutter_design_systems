# Bottom navigation bar: `CyberdeckScaffold`

A bottom navigation bar keeps the main places of an app within reach of the thumb.

**Use it** on a phone, for three to five places.

**Use instead:**

- [`CyberdeckTabBar`](tabs.md) for the sections of one page.

## How it is made

`CyberdeckScaffold(…)`

- `required List<CyberdeckDestination> destinations`: The destinations.
- `required int selectedIndex`: The current place.
- `required ValueChanged<int> onDestinationSelected`: Called with the place chosen.
- `required Widget body`: The app's own pages; null for `CyberdeckScaffold.branches`.
- `Widget? header`: The side column's header (from 1024): the app's name.
- `Widget? action`: The main action, over the rail's destinations and under the side column's header.
- `Widget? sideFooter`: The side column's foot.
- `bool showNavigation = true`: Whether the navigation bar shows on a phone.
- `RawNavigationModeForWidth modeForWidth = CyberdeckScaffold.modeFor`: How the destinations show at the shell's width.

`CyberdeckScaffold.branches(…)`: The app's places, each with a stack of pages of its own, starting on its `branches` page. Also takes `required List<Widget Function(BuildContext)> branches`, `List<GlobalKey<NavigatorState>>? navigatorKeys`, `bool hideBarOnPush = true`. Without `body`.

## Its pieces

`CyberdeckDestination(…)`

- `required Widget icon`: Its icon.
- `Widget? selectedIcon`: Its icon while it is the chosen place; null: `icon`.
- `required Widget label`: Its name: a `Text` is set in capitals; any other widget is laid out as given.
- `String? semanticLabel`: What a screen reader calls it: `label`'s words when null.

## Switch destinations

Choose Search and then Home. The page content changes with the selected destination.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    CyberdeckDestination(icon: Icon(LucideIcons.house), label: Text('Home')),
    CyberdeckDestination(icon: Icon(LucideIcons.search), label: Text('Search')),
  ];

  // Cyberdeck's places stand in its scaffold, which picks the bar for the
  // window's width; here it is held to the bar.
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 168,
    child: CyberdeckScaffold(
      modeForWidth: (_) => RawNavigationMode.bar,
      destinations: destinations,
      selectedIndex: selected,
      onDestinationSelected: (next) => setState(() => selected = next),
      body: Center(child: Text(selected == 0 ? 'Home page' : 'Search page')),
    ),
  );
}
```
