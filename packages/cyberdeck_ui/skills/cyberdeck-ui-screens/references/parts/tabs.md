# Tabs: `CyberdeckTabBar`

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [`CyberdeckSegmentedButton`](segmented-control.md) for another view of the same content.
- [`CyberdeckScaffold`](navigation-bar.md) for the main places of an app.
- [`CyberdeckAccordion`](accordion.md) for sections people read one below the other.

## How it is made

`CyberdeckTabBar(…)`

- `required List<Widget> tabs`: The labels.
- `required int selectedIndex`: The index of the chosen tab.
- `required ValueChanged<int>? onChanged`: Called with the index of the new tab; null disables them.
- `String? semanticLabel`: The name for a screen reader.

## Switch sections

Select Overview or Activity to change the content below the tab bar.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
      CyberdeckTabBar(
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
