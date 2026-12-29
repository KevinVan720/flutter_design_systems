# Bottom navigation bar: `Fluent2NavigationBar`

A bottom navigation bar keeps the main places of an app within reach of the thumb.

**Use it** on a phone, for three to five places.

**Use instead:**

- [`Fluent2NavigationRail`](navigation-rail.md) on a wider window.
- [`Fluent2NavigationDrawer`](navigation-drawer.md) for more places than fit.
- [`Fluent2TabList`](tabs.md) for the sections of one page.

## How it is made

`Fluent2NavigationBar(…)`

- `required List<Fluent2NavItem> items`: The destinations in reading order.
- `required int selectedIndex`: Zero-based index of the visible page.
- `required ValueChanged<int> onDestinationSelected`: Receives the index of the chosen destination.
- `Widget? accessory`: What rides over the bar (a now-playing strip, a call in progress).
- `Fluent2ShellAction? action`: The shell's act, floating over the bar's end.
- `bool solid = false`: Paint the solid background and blur nothing (the media background).

## Its pieces

`Fluent2NavItem(icon, label, selectedIcon, labelWidget)`

- `Widget icon`: The destination's glyph.
- `String label`: The destination's word, under the glyph and spoken.
- `Widget? selectedIcon`: The glyph while selected (Fluent's filled design); null wears `icon`'s filled twin.
- `Widget? labelWidget`: `label` as a widget of the app's own, drawn in its place; `label` still names it (for a screen reader, search and type-ahead).

Used with it: [`Fluent2ShellAction`](page.md).

## Switch destinations

Choose Search and then Home. The page content changes with the selected destination.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    Fluent2NavItem(Icon(Fluent2Icons.home), 'Home'),
    Fluent2NavItem(Icon(Fluent2Icons.search), 'Search'),
  ];

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(selected == 0 ? 'Home page' : 'Search page'),
      const SizedBox(height: 12),
      Fluent2NavigationBar(
        items: destinations,
        selectedIndex: selected,
        onDestinationSelected: (next) => setState(() => selected = next),
      ),
    ],
  );
}
```
