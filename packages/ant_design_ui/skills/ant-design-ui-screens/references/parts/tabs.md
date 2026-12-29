# Tabs: `AntTabs`

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [`AntSegmented`](segmented-control.md) for another view of the same content.
- [`AntTabBar`](navigation-bar.md) for the main places of an app.
- [`AntCollapse`](accordion.md) for sections people read one below the other.

## How it is made

`AntTabs(…)`

- `required List<AntTab> tabs`: The tabs, in order.
- `required int selectedIndex`: Which one shows.
- `required ValueChanged<int>? onChanged`: Called with the tab chosen; null turns them off.
- `AntTabsType type = AntTabsType.line`: How they look.
- `AntSize size = AntSize.middle`: How large they are.
- `bool centered = false`: Whether they stand in the middle of the row.
- `Widget? extra`: What stands at the row's end.
- `String? semanticLabel`: What a screen reader calls them.

## Its pieces

`AntSize`: `small`, `middle`, `large`

`AntTab(…)`

- `required String label`: Its words.
- `Widget? icon`: An icon before them.
- `Widget? badge`: What stands after them, usually how many things are under it.
- `bool enabled = true`: Whether it can be chosen.

`AntTabsType`: `line`, `card`

## Switch sections

Select Overview or Activity to change the content below the tab bar.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
      AntTabs(
        tabs: const [
          AntTab(label: 'Overview'),
          AntTab(label: 'Activity'),
        ],
        selectedIndex: selected,
        onChanged: (index) => setState(() => selected = index),
      ),
      const SizedBox(height: 16),
      Text(selected == 0 ? 'Private draft' : 'Created today'),
    ],
  );
}
```
