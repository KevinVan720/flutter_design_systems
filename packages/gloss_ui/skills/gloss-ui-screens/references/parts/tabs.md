# Tabs: `GlossTabBar`

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [`GlossSegmentedButton`](segmented-control.md) for another view of the same content.
- [`GlossNavigationBar`](navigation-bar.md) for the main places of an app.
- [`GlossAccordion`](accordion.md) for sections people read one below the other.

## How it is made

`GlossTabBar(…)`

- `double? maxTextScale = 1.5`: The largest text scale for the tabs; null sets no limit.
- `required List<Widget> tabs`: Section names in reading order.
- `required int selectedIndex`: Index of the visible section.
- `required ValueChanged<int> onTap`: Receives the chosen index.
- `bool? expand`: Fills the row or hugs the labels. The default fills a phone-width row.

## Switch sections

Select Overview or Activity to change the content below the tab bar.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
      GlossTabBar(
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
