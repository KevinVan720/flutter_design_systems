# Tabs: `ExpressiveTabBar`

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [`ExpressiveSegmentedButton`](segmented-control.md) for another view of the same content.
- [`ExpressiveNavigationBar`](navigation-bar.md) for the main places of an app.
- [`ExpressiveAccordion`](accordion.md) for sections people read one below the other.

## How it is made

`ExpressiveTabBar(…)`

- `required List<ExpressiveTab> tabs`: ExpressiveTab entries with a label, icon or both.
- `required int selectedIndex`: Index of the current section.
- `required ValueChanged<int> onChanged`: Receives the chosen index.
- `ExpressiveTabBarVariant variant = ExpressiveTabBarVariant.primary`: Selects the primary or secondary tab bar treatment.
- `bool scrollable = false`: Lets tabs scroll horizontally.
- `double edgePadding`: Insets both ends of a scrollable tab row.

## Its pieces

`ExpressiveTab(…)`

- `Widget? label`: The tab's text.
- `Widget? icon`: The tab's glyph: one of `ExpressiveSymbols`.
- `Widget? badge`: A badge on the icon (or on the label, when there is no icon).

`ExpressiveTabBarVariant`: `primary`, `secondary`

## Switch sections

Select Overview or Activity to change the content below the tab bar.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
      ExpressiveTabBar(
        tabs: const [
          ExpressiveTab(label: Text('Overview')),
          ExpressiveTab(label: Text('Activity')),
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
