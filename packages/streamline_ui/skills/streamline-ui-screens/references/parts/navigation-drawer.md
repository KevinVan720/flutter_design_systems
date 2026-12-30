# Navigation drawer: `StreamlineNavigationRail`

A navigation drawer lists the places of an app at the side, with room for full names.

**Use it** for many places, or places in groups.

**Use instead:**

- [`StreamlineNavigationBar`](navigation-bar.md) on a phone, for three to five places.
- [`StreamlineTree`](tree-view.md) for folders within folders.

## How it is made

`StreamlineNavigationRail(…)`

- `required List<StreamlineDestination> destinations`: The places, each a glyph and a label.
- `required int selectedIndex`: The place shown.
- `required ValueChanged<int>? onDestinationSelected`: Receives the chosen place's index.
- `bool extended = false`: True: the rail as a sidebar, with labels beside the glyphs.
- `Widget? header`: Above the places: the app's name.
- `Widget? action`: A button above the destinations, as a `StreamlineFloatingActionButton`.
- `Widget? footer`: At the foot of the sidebar.

Used with it: [`StreamlineDestination`](page.md), [`StreamlineIcon`](instruments.md).

## Choose from a sidebar

Choose Home or Search from the open panel. The current page is printed below it.

```dart
import 'package:streamline_ui/streamline_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    StreamlineDestination(
      icon: StreamlineIcon(StreamlineIcons.home),
      label: 'Home',
    ),
    StreamlineDestination(
      icon: StreamlineIcon(StreamlineIcons.search),
      label: 'Search',
    ),
  ];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 680),
    child: Column(
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: SizedBox(
              width: 260,
              child: StreamlineNavigationRail(
                extended: true,
                destinations: destinations,
                selectedIndex: selected,
                onDestinationSelected: (next) =>
                    setState(() => selected = next),
              ),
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
