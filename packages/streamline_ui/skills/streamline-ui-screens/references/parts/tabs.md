# Tabs: `StreamlineTabBar`

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [`StreamlineSegmentedButton`](segmented-control.md) for another view of the same content.
- [`StreamlineNavigationBar`](navigation-bar.md) for the main places of an app.
- [`StreamlineAccordion`](accordion.md) for sections people read one below the other.

## How it is made

`StreamlineTabBar(…)`

- `required List<StreamlineTab> tabs`: The sections, each a `StreamlineTab` with a label.
- `required int selectedIndex`: The section shown.
- `required ValueChanged<int> onChanged`: Receives the chosen section's index.
- `String? semanticLabel`: Names the tab list for a screen reader.

## Its pieces

`StreamlineTab(…)`

- `required String label`: Its name, engraved on its key.
- `Widget? icon`: An icon before the name.
- `StreamlineBadge? badge`: A count or a lamp of its own, after its name on its key, so it reads as this tab's and not the whole bank's.
- `bool enabled = true`: Whether it can be chosen.

## Switch sections

Select Overview or Activity to change the content below the tab bar.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
      StreamlineTabBar(
        tabs: const [
          StreamlineTab(label: 'Overview'),
          StreamlineTab(label: 'Activity'),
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
