# Tabs: `KeycapTabBar`

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [`KeycapSegmentedButton`](segmented-control.md) for another view of the same content.
- [`KeycapNavigationBar`](navigation-bar.md) for the main places of an app.
- [`KeycapAccordion`](accordion.md) for sections people read one below the other.

## How it is made

`KeycapTabBar<T>(…)`

- `required List<KeycapSegment<T>> tabs`: The tabs.
- `required T value`: The current tab's value.
- `required ValueChanged<T>? onChanged`: Called with the tab chosen.
- `bool? tray`: Whether the tabs lie in one tray, the current one a key and the others plain words; the theme's tabTray when null.
- `String? semanticLabel`: The bar's name, for a screen reader.

## Its pieces

`KeycapSegment<T>(…)`

- `required T value`: What choosing it gives.
- `required Widget label`: Its legend: a `Text`, or any widget laid out as given.
- `Widget? icon`: A glyph before the legend.
- `String? semanticLabel`: What a screen reader says, when `label` is not enough.

## Switch sections

Select Overview or Activity to change the content below the tab bar.

```dart
import 'package:keycap_ui/keycap_ui.dart';

class DraftSections extends StatefulWidget {
  const DraftSections({super.key});
  @override
  State<DraftSections> createState() => _DraftSectionsState();
}

class _DraftSectionsState extends State<DraftSections> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      KeycapTabBar<int>(
        tabs: const [
          KeycapSegment(value: 0, label: Text('Overview')),
          KeycapSegment(value: 1, label: Text('Activity')),
        ],
        value: selected,
        onChanged: (index) => setState(() => selected = index),
      ),
      const SizedBox(height: 16),
      Text(selected == 0 ? 'Private draft' : 'Created today'),
    ],
  );
}
```
