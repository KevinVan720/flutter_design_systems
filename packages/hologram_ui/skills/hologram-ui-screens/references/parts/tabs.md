# Tabs: `HologramTabs`

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [`HologramSegmentedButton`](segmented-control.md) for another view of the same content.
- [`HologramNavigationBar`](navigation-bar.md) for the main places of an app.
- [`HologramAccordion`](accordion.md) for sections people read one below the other.

## How it is made

`HologramTabs(…)`

- `required List<Widget> tabs`: Each tab's words: a `Text`, whose words a screen reader says.
- `required int selectedIndex`: The chosen tab.
- `required ValueChanged<int>? onChanged`: Called with the tab chosen; null turns them off.
- `bool isScrollable = false`: Whether the tabs take their own widths and scroll, rather than share the width.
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
