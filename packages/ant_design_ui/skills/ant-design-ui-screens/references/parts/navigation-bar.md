# Bottom navigation bar: `AntTabBar`

A bottom navigation bar keeps the main places of an app within reach of the thumb.

**Use it** on a phone, for three to five places.

**Use instead:**

- [`AntSider`](navigation-rail.md) on a wider window.
- [`AntSider`](navigation-drawer.md) for more places than fit.
- [`AntTabs`](tabs.md) for the sections of one page.

## How it is made

`AntTabBar(…)`

- `required List<AntTabBarItem> items`: The places, in order.
- `required int selectedIndex`: Which one shows.
- `required ValueChanged<int>? onChanged`: Called with the place chosen; null turns them off.
- `bool line = true`: Whether a line is over it.
- `String? semanticLabel`: What a screen reader calls it.

## Its pieces

`AntIcon(icon, …)`

- `AntIconData icon`: The icon.
- `double? size`: Its size; the `IconTheme`'s when null.
- `Color? color`: Its colour; the `IconTheme`'s when null.
- `String? semanticLabel`: The name for a screen reader.
- `bool? applyTextScaling`: Whether it grows with the reader's text size; the `IconTheme`'s when null (in Ant Design's own theme, it does).

`AntTabBarItem(…)`

- `required String label`: Its name.
- `Widget? icon`: Its icon over the name.
- `Widget? activeIcon`: The icon while it shows; `icon` when null.
- `Widget? badge`: What stands on the icon's corner, usually an `AntBadge`.
- `String? semanticLabel`: What a screen reader calls it, with what the `badge` says: "Today, 3 questions".
- `bool enabled = true`: Whether it can be chosen.

## Switch destinations

Choose Search and then Home. The page content changes with the selected destination.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});

  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(selected == 0 ? 'Home page' : 'Search page'),
      const SizedBox(height: 12),
      AntTabBar(
        selectedIndex: selected,
        onChanged: (next) => setState(() => selected = next),
        items: const [
          AntTabBarItem(label: 'Home', icon: AntIcon(AntIcons.homeOutlined)),
          AntTabBarItem(
            label: 'Search',
            icon: AntIcon(AntIcons.searchOutlined),
          ),
        ],
      ),
    ],
  );
}
```
