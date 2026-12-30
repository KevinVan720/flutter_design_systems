# Bottom navigation bar: `CivicNavigationBar`

A bottom navigation bar keeps the main places of an app within reach of the thumb.

**Use it** on a phone, for three to five places.

**Use instead:**

- [`CivicSideNavigation`](navigation-drawer.md) for more places than fit.
- [`CivicTabBar`](tabs.md) for the sections of one page.

## How it is made

`CivicNavigationBar(…)`

- `required List<CivicNavigationDestination> destinations`: The destinations in reading order.
- `required int selectedIndex`: Zero-based index of the visible page.
- `required ValueChanged<int>? onDestinationSelected`: Receives the index of the chosen destination.

## Its pieces

`CivicNavigationDestination(…)`

- `required Widget icon`: The icon.
- `required String label`: The label.
- `Widget? labelWidget`: Shown instead of `label`, which still names it for a screen reader.
- `Widget? selectedIcon`: The icon while it is the current page; `icon` when null.

## Switch destinations

Choose Search and then Home. The page content changes with the selected destination.

```dart
import 'package:civic_ui/civic_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    CivicNavigationDestination(icon: Icon(LucideIcons.house), label: 'Home'),
    CivicNavigationDestination(icon: Icon(LucideIcons.search), label: 'Search'),
  ];

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(selected == 0 ? 'Home page' : 'Search page'),
      const SizedBox(height: 12),
      CivicNavigationBar(
        destinations: destinations,
        selectedIndex: selected,
        onDestinationSelected: (next) => setState(() => selected = next),
      ),
    ],
  );
}
```
