# Tabs: `BacklitTabBar`

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [`BacklitSegmentedButton`](segmented-control.md) for another view of the same content.
- [`BacklitNavigationBar`](navigation-bar.md) for the main places of an app.
- [`BacklitAccordion`](accordion.md) for sections people read one below the other.

## How it is made

`BacklitTabBar(…)`

- `required List<BacklitTab> tabs`: The sections, each a `BacklitTab` with a label.
- `required int selectedIndex`: The section shown.
- `required ValueChanged<int>? onChanged`: Receives the chosen section's index.
- `bool expand = false`: Whether the tabs share the whole width.
- `String? semanticLabel`: Names the tab list for a screen reader.

## Its pieces

`BacklitTab(…)`

- `required String label`: Its words.
- `Widget? icon`: An icon before them.
- `String? badge`: A short count or word after them.
- `bool enabled = true`: Whether it can be chosen.

## Switch sections

Select Overview or Activity to change the content below the tab bar.

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
      BacklitTabBar(
        tabs: const [
          BacklitTab(label: 'Overview'),
          BacklitTab(label: 'Activity'),
        ],
        selectedIndex: selected,
        onChanged: (index) => setState(() => selected = index),
      ),
      const SizedBox(height: 40),
      Text(selected == 0 ? 'Private draft' : 'Created today'),
    ],
  );
}
```
