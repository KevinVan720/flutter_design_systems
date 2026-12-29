# Tabs: `ComicTabBar`

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [`ComicSegmentedButton`](segmented-control.md) for another view of the same content.
- [`ComicNavigationBar`](navigation-bar.md) for the main places of an app.
- [`ComicAccordion`](accordion.md) for sections people read one below the other.

## How it is made

`ComicTabBar(…)`

- `List<Widget>? tabWidgets`: The tabs as widgets, one for each of `tabs`, drawn in their place: a `Text` is lettered as the string is; any other widget is laid out as given.
- `required List<String> tabs`: Labels in reading order.
- `int selectedIndex = 0`: Index of the selected tab.
- `ValueChanged<int>? onTap`: Receives the chosen index.
- `String? semanticLabel`: Accessible name for the tab bar.
- `List<String>? semanticLabels`: What a screen reader hears for each tab, one for each of `tabs`, where it says more than the tab's words: a count its widget in `tabWidgets` draws as a badge ("Comments, 2 unread").

## Switch sections

Select Overview or Activity to change the content below the tab bar.

```dart
import 'package:comic_ui/comic_ui.dart';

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
      ComicTabBar(
        tabs: const ['Overview', 'Activity'],
        selectedIndex: selected,
        onTap: (index) => setState(() => selected = index),
      ),
      const SizedBox(height: 16),
      Text(selected == 0 ? 'Private draft' : 'Created today'),
    ],
  );
}
```
