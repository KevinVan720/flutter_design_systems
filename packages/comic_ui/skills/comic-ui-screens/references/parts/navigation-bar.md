# Bottom navigation bar: `ComicNavigationBar`

A bottom navigation bar keeps the main places of an app within reach of the thumb.

**Use it** on a phone, for three to five places.

**Use instead:**

- [`ComicNavigationRail`](navigation-rail.md) on a wider window.
- [`ComicNavigationDrawer`](navigation-drawer.md) for more places than fit.
- [`ComicTabBar`](tabs.md) for the sections of one page.

## How it is made

`ComicNavigationBar(…)`

- `required List<ComicNavItem> destinations`: The destinations in reading order.
- `int selectedIndex = 0`: Zero-based index of the visible page.
- `ValueChanged<int>? onDestinationSelected`: Receives the index of the chosen destination.
- `ComicAppAction? action`: The app's one act, a balloon rising from the bar's middle.

## Its pieces

`ComicAppAction(…)`

- `Widget? labelWidget`: The label as a widget, drawn in its place: a `Text` is lettered as the string is; any other widget is laid out as given.
- `required Widget icon`: Its glyph.
- `required String label`: Its text: under it in the tab bar, beside its glyph on a desktop, and its name to a screen reader.
- `required VoidCallback onPressed`: Called when it is pressed.
- `bool accent = true`: Whether it wears the act's colour (the app's standing invitation); false: a plain square.

Used with it: [`ComicNavItem`](page.md).

## Switch destinations

Choose Search and then Home. The page content changes with the selected destination.

```dart
import 'package:comic_ui/comic_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    ComicNavItem(label: 'Home', short: 'Home', icon: Icon(ComicGlyphs.house)),
    ComicNavItem(
      label: 'Search',
      short: 'Search',
      icon: Icon(ComicGlyphs.search),
    ),
  ];

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(selected == 0 ? 'Home page' : 'Search page'),
      const SizedBox(height: 12),
      ComicNavigationBar(
        destinations: destinations,
        selectedIndex: selected,
        onDestinationSelected: (next) => setState(() => selected = next),
      ),
    ],
  );
}
```
