# Navigation drawer: `BacklitNavigationRail`

A navigation drawer lists the places of an app at the side, with room for full names.

**Use it** for many places, or places in groups.

**Use instead:**

- [`BacklitNavigationBar`](navigation-bar.md) on a phone, for three to five places.
- [`BacklitTree`](tree-view.md) for folders within folders.

## How it is made

`BacklitNavigationRail(…)`

- `required List<BacklitDestination> destinations`: The places, each an icon and a label.
- `required int selectedIndex`: The place shown.
- `required ValueChanged<int>? onDestinationSelected`: Receives the chosen place's index.
- `bool extended = false`: True: the rail as a sidebar, with labels beside the icons.
- `Widget? header`: Above the places: the app's name.
- `Widget? footer`: At the foot of the sidebar.

## Its pieces

`BacklitDestination(…)`

- `required Widget icon`: Its icon.
- `required String label`: Its name.
- `String? badge`: A short count after the name, where the names stand beside the icons.

Used with it: [`BacklitIcon`](page.md).

## Choose from a sidebar

Choose Home or Search from the open panel. The current page is printed below it.

```dart
import 'package:backlit_ui/backlit_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    BacklitDestination(icon: BacklitIcon(BacklitIcons.home), label: 'Home'),
    BacklitDestination(icon: BacklitIcon(BacklitIcons.search), label: 'Search'),
  ];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 680),
    child: Column(
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.topStart,
            child: Padding(
              padding: const EdgeInsetsDirectional.only(start: 28, top: 28),
              child: SizedBox(
                width: 200,
                child: BacklitNavigationRail(
                  extended: true,
                  destinations: destinations,
                  selectedIndex: selected,
                  onDestinationSelected: (next) =>
                      setState(() => selected = next),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(selected == 0 ? 'Home page' : 'Search page'),
      ],
    ),
  );
}
```
