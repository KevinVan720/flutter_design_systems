# Navigation drawer: `LedgerSideBar`

A navigation drawer lists the places of an app at the side, with room for full names.

**Use it** for many places, or places in groups.

**Use instead:**

- [`LedgerNavBar`](navigation-bar.md) on a phone, for three to five places.

## How it is made

`LedgerSideBar(…)`

- `required List<LedgerNavItem> items`: The destinations in reading order.
- `required int? selectedIndex`: Zero-based index of the visible page.
- `required ValueChanged<int> onDestinationSelected`: Receives the index of the chosen destination.
- `bool raised = true`: Whether the middle one of five destinations stands as the green action, as it is the disc of the phone's bar (`LedgerNavBar.raised`).
- `LedgerShellAction? action`: The shell's action, standing as the green action.
- `Widget? brand`: The app's name for the wordmark; null draws none.
- `bool profileSelected = false`: Whether the profile is shown (the foot is current).
- `bool extended = true`: Whether it is the full sidebar (true) or the tablet's rail.

## Its pieces

`LedgerNavItem(icon, label, …)`

- `Widget icon`: The destination's glyph, usually an `Icon`: drawn at the bar's glyph size in its text colour (`IconTheme`), a left or right chevron or arrow turned in a right-to-left page.
- `String label`: The destination's name, printed and spoken.
- `Widget? selectedIcon`: The glyph while current; null keeps `icon`.

`LedgerNavItem.action(…)`: The app's main action as a tab (the green disc on a phone), whose action in the sidebar says `actionLabel`: "Move money" where the disc is "Move". Also takes `required String actionLabel`. Without `selectedIcon`.

Used with it: [`LedgerShellAction`](page.md).

## Choose from a sidebar

Choose Home or Search from the open panel. The current page is printed below it.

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
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 680),
    child: Column(
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: LedgerSideBar(
              items: destinations,
              selectedIndex: selected,
              onDestinationSelected: (next) => setState(() => selected = next),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(selected == 0 ? 'Home page' : 'Search page'),
      ],
    ),
  );
}
```
