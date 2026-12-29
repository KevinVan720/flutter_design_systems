# Bottom navigation bar: `LedgerNavBar`

A bottom navigation bar keeps the main places of an app within reach of the thumb.

**Use it** on a phone, for three to five places.

**Use instead:**

- [`LedgerSideBar`](navigation-rail.md) on a wider window.
- [`LedgerSideBar`](navigation-drawer.md) for more places than fit.
- [`LedgerTabs`](tabs.md) for the sections of one page.

## How it is made

`LedgerNavBar(…)`

- `required List<LedgerNavItem> items`: The destinations in reading order.
- `required int selectedIndex`: Zero-based index of the visible page.
- `required ValueChanged<int> onDestinationSelected`: Receives the index of the chosen destination.
- `bool raised = true`: Whether the middle one of five tabs is raised as the green disc.
- `LedgerShellAction? action`: The shell's action, drawn as the disc.
- `Widget? accessory`: A widget riding 8 over the bar.

## Its pieces

`LedgerNavItem(icon, label, …)`

- `Widget icon`: The destination's glyph, usually an `Icon`: drawn at the bar's glyph size in its text colour (`IconTheme`), a left or right chevron or arrow turned in a right-to-left page.
- `String label`: The destination's name, printed and spoken.
- `Widget? selectedIcon`: The glyph while current; null keeps `icon`.

`LedgerNavItem.action(…)`: The app's main action as a tab (the green disc on a phone), whose action in the sidebar says `actionLabel`: "Move money" where the disc is "Move". Also takes `required String actionLabel`. Without `selectedIcon`.

Used with it: [`LedgerShellAction`](page.md).

## Switch destinations

Choose Search and then Home. The page content changes with the selected destination.

```dart
import 'package:ledger_ui/ledger_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    LedgerNavItem(Icon(LucideIcons.house), 'Home'),
    LedgerNavItem(Icon(LucideIcons.search), 'Search'),
  ];

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(selected == 0 ? 'Home page' : 'Search page'),
      const SizedBox(height: 12),
      LedgerNavBar(
        items: destinations,
        selectedIndex: selected,
        onDestinationSelected: (next) => setState(() => selected = next),
      ),
    ],
  );
}
```
