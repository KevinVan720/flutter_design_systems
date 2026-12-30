# Tabs: `StudioTabBar`

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [`StudioSegmentedButton`](segmented-control.md) for another view of the same content.
- [`StudioNavigationBar`](navigation-bar.md) for the main places of an app.
- [`StudioAccordion`](accordion.md) for sections people read one below the other.

## How it is made

`StudioTabBar(…)`

- `required List<Widget> tabs`: The labels, in order: each a `Text` or any widget.
- `required int selectedIndex`: The index of the selected tab.
- `required ValueChanged<int> onChanged`: Called with the index of the tab the user pressed.

## Switch sections

Select Overview or Activity to change the content below the tab bar.

```dart
import 'package:studio_ui/studio_ui.dart';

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
      StudioTabBar(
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
