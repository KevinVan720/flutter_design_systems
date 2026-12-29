# Tabs: `RetroDesktopTabBar`

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [`RetroDesktopSegmentedButton`](segmented-control.md) for another view of the same content.
- [`RetroDesktopNavigationBar`](navigation-bar.md) for the main places of an app.
- [`RetroDesktopAccordion`](accordion.md) for sections people read one below the other.

## How it is made

`RetroDesktopTabBar(…)`

- `required List<Widget> tabs`: Section names in reading order.
- `Widget? child`: Content in the panel joined to the open folder tab.
- `int selectedIndex = 0`: Index of the visible section.
- `ValueChanged<int>? onChanged`: Receives the chosen index.
- `String? semanticLabel`: Accessible name for the strip.
- `List<String?> counts = const []`: Optional figures beside the labels.

Used with it: [`RetroDesktopSurface`](page.md).

## Switch sections

Select Overview or Activity to change the content below the tab bar.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class DraftSections extends StatefulWidget {
  const DraftSections({super.key});
  @override
  State<DraftSections> createState() => _DraftSectionsState();
}

class _DraftSectionsState extends State<DraftSections> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => RetroDesktopSurface(
    child: RetroDesktopTabBar(
      tabs: const [Text('Overview'), Text('Activity')],
      selectedIndex: selected,
      onChanged: (index) => setState(() => selected = index),
      child: Text(selected == 0 ? 'Private draft' : 'Created today'),
    ),
  );
}
```
