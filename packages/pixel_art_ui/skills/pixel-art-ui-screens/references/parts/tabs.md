# Tabs: `PixelTabBar`

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [`PixelSegmentedButton`](segmented-control.md) for another view of the same content.
- [`PixelNavigationBar`](navigation-bar.md) for the main places of an app.
- [`PixelAccordion`](accordion.md) for sections people read one below the other.

## How it is made

`PixelTabBar(…)`

- `required List<PixelTab> tabs`: The tabs.
- `required int selectedIndex`: The chosen tab.
- `required ValueChanged<int>? onChanged`: Called with the tab chosen; null turns the bar off.
- `bool expand = false`: Whether the tabs share the bar's width.
- `String? semanticLabel`: What a screen reader calls the bar.

## Its pieces

`PixelTab(…)`

- `required Widget label`: Its words: usually a `Text`.
- `Widget? badge`: A count or a mark of its own, at the end of its words: usually a `PixelBadge` (`PixelBadge(label: '2', semanticLabel: '2 unread')`), so it reads as the tab's and not the whole bar's.
- `bool enabled = true`: Whether it can be chosen.
- `WidgetStatesController? statesController`: Its states, to read them or hold one on.

Used with it: [`PixelGapY`](page.md).

## Switch sections

Select Overview or Activity to change the content below the tab bar.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
      PixelTabBar(
        tabs: const [
          PixelTab(label: Text('Overview')),
          PixelTab(label: Text('Activity')),
        ],
        selectedIndex: selected,
        onChanged: (index) => setState(() => selected = index),
      ),
      const PixelGapY(8),
      Text(selected == 0 ? 'Private draft' : 'Created today'),
    ],
  );
}
```
