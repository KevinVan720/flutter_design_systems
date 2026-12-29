# Tabs: `PolariscopeTabBar`

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [`PolariscopeSegmentedButton`](segmented-control.md) for another view of the same content.
- [`PolariscopeNavigationBar`](navigation-bar.md) for the main places of an app.
- [`PolariscopeAccordion`](accordion.md) for sections people read one below the other.

## How it is made

`PolariscopeTabBar(…)`

- `required List<PolariscopeTab> tabs`: The sections, each a `PolariscopeTab` with a label.
- `required int selectedIndex`: The section shown.
- `required ValueChanged<int> onChanged`: Receives the chosen section's index.
- `String? semanticLabel`: Names the tab list for a screen reader.

## Its pieces

`PolariscopeTab(…)`

- `required String label`: Its words.
- `Widget? icon`: An icon before the words.
- `PolariscopeBadge? badge`: A count or a dot of its own, at the end of its words, so it reads as this tab's and not the whole bar's.
- `bool enabled = true`: Whether it can be chosen.

## Switch sections

Select Overview or Activity to change the content below the tab bar.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
      PolariscopeTabBar(
        tabs: const [
          PolariscopeTab(label: 'Overview'),
          PolariscopeTab(label: 'Activity'),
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
