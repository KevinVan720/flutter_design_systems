# Tabs: `BrutalTabBar`

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [`BrutalSegmentedButton`](segmented-control.md) for another view of the same content.
- [`BrutalNavigationBar`](navigation-bar.md) for the main places of an app.
- [`BrutalAccordion`](accordion.md) for sections people read one below the other.

## How it is made

`BrutalTabBar(…)`

- `required List<Widget> tabs`: Tab labels in reading order.
- `required int selectedIndex`: Index of the visible section.
- `required ValueChanged<int> onTap`: Receives the chosen index.
- `bool? expand`: Controls whether tabs share the available width.

## Switch sections

Select Overview or Activity to change the content below the tab bar.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
      BrutalTabBar(
        tabs: const [Text('Overview'), Text('Activity')],
        selectedIndex: selected,
        onTap: (index) => setState(() => selected = index),
      ),
      const SizedBox(height: 16),
      Text(selected == 0 ? 'Private draft' : 'Created today'),
    ],
  );
}
```
