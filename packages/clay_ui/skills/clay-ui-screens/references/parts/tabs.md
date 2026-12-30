# Tabs: `ClayTabBar`

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [`ClaySegmentedButton`](segmented-control.md) for another view of the same content.
- [`ClayNavigationBar`](navigation-bar.md) for the main places of an app.
- [`ClayAccordion`](accordion.md) for sections people read one below the other.

## How it is made

`ClayTabBar(…)`

- `required List<Widget> tabs`: The labels of the tabs, two or more.
- `required int selectedIndex`: The index of the selected tab.
- `required ValueChanged<int> onTap`: Called with the index of the pressed tab.
- `bool? expand`: Whether it fills the available width; null does so in a window under 600 wide.

## Switch sections

Select Overview or Activity to change the content below the tab bar.

```dart
import 'package:clay_ui/clay_ui.dart';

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
      ClayTabBar(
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
