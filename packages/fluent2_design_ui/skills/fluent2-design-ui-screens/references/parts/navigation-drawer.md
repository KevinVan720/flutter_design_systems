# Navigation drawer: `Fluent2NavigationDrawer`

A navigation drawer lists the places of an app at the side, with room for full names.

**Use it** for many places, or places in groups.

**Use instead:**

- [`Fluent2NavigationRail`](navigation-rail.md) for a few places with short names.
- [`Fluent2NavigationBar`](navigation-bar.md) on a phone, for three to five places.
- [`Fluent2Tree`](tree-view.md) for folders within folders.

## How it is made

`Fluent2NavigationDrawer(…)`

- `required List<Fluent2NavItem> items`: The destinations in reading order.
- `required int selectedIndex`: Zero-based index of the visible page.
- `required ValueChanged<int> onDestinationSelected`: Receives the index of the chosen destination.
- `Fluent2ShellAction? action`: The shell's act: the primary button under the head.
- `Widget? brand`: The app's name at the head.
- `bool collapsed = false`: Folded to the rail of glyphs.
- `VoidCallback? onToggle`: What the hamburger does; null draws no hamburger.
- `bool profileCurrent = false`: Whether the account's profile is the page shown.
- `bool noneCurrent = false`: Whether no destination is current (the notifications are shown).
- `bool solid = false`: Stand on the dark surface (the media background).

## Its pieces

`Fluent2NavItem(icon, label, selectedIcon, labelWidget)`

- `Widget icon`: The destination's glyph.
- `String label`: The destination's word, under the glyph and spoken.
- `Widget? selectedIcon`: The glyph while selected (Fluent's filled design); null wears `icon`'s filled twin.
- `Widget? labelWidget`: `label` as a widget of the app's own, drawn in its place; `label` still names it (for a screen reader, search and type-ahead).

Used with it: [`Fluent2ShellAction`](page.md).

## Choose from a sidebar

Choose Home or Search from the open panel. The current page is printed below it.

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
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 680),
    child: Column(
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Fluent2NavigationDrawer(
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
