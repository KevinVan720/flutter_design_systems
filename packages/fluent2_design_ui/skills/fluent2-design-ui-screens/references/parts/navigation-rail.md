# Navigation rail: `Fluent2NavigationRail`

A navigation rail keeps the main places of an app in a narrow column at the side.

**Use it** on a wide window, for three to seven places with short names.

**Use instead:**

- [`Fluent2NavigationBar`](navigation-bar.md) on a phone.
- [`Fluent2NavigationDrawer`](navigation-drawer.md) for more places, or longer names.
- [`Fluent2AppShell`](app-shell.md) to change between them as the window changes.

## How it is made

`Fluent2NavigationRail(…)`

- `required List<Fluent2NavItem> items`: The destinations in reading order.
- `required int selectedIndex`: Zero-based index of the visible page.
- `ValueChanged<int>? onDestinationSelected`: Receives the index of the chosen destination.
- `Widget? header`: What stands over the destinations.
- `Widget? footer`: What stands at the rail's foot.
- `String? semanticLabel`: What a screen reader calls it.

## Its pieces

`Fluent2NavItem(icon, label, selectedIcon, labelWidget)`

- `Widget icon`: The destination's glyph.
- `String label`: The destination's word, under the glyph and spoken.
- `Widget? selectedIcon`: The glyph while selected (Fluent's filled design); null wears `icon`'s filled twin.
- `Widget? labelWidget`: `label` as a widget of the app's own, drawn in its place; `label` still names it (for a screen reader, search and type-ahead).

## Navigate along a rail

Choose Search on the rail to change the content beside it. Return to Home to restore the first page.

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
    constraints: const BoxConstraints(maxWidth: 740),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Fluent2NavigationRail(
          items: destinations,
          selectedIndex: selected,
          onDestinationSelected: (next) => setState(() => selected = next),
        ),
        Expanded(
          child: Center(
            child: Text(selected == 0 ? 'Home page' : 'Search page'),
          ),
        ),
      ],
    ),
  );
}
```
