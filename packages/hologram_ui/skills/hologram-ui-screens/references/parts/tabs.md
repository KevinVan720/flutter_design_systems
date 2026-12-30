# Tabs: `HologramTabs`

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [`HologramSegmentedButton`](segmented-control.md) for another view of the same content.
- [`HologramNavigationBar`](navigation-bar.md) for the main places of an app.
- [`HologramAccordion`](accordion.md) for sections people read one below the other.

## How it is made

`HologramTabs(…)`

- `required List<Widget> tabs`: The labels.
- `required int selectedIndex`: The index of the selected tab.
- `required ValueChanged<int>? onChanged`: Called with the index of the new tab; null disables the tabs.
- `bool isScrollable = false`: Whether the tabs are as wide as their labels and scroll, instead of sharing the width.
- `String? semanticLabel`: What a screen reader calls the tabs.

## Switch sections

Select Overview or Activity to change the content below the tab bar.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
      HologramTabs(
        tabs: const [Text('Overview'), Text('Activity')],
        selectedIndex: selected,
        onChanged: (index) => setState(() => selected = index),
      ),
      const SizedBox(height: 16),
      Text(selected == 0 ? 'Private draft' : 'Created today'),
    ],
  );
}
```
