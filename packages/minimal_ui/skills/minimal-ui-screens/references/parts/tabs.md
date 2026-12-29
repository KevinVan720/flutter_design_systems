# Tabs: `MinimalTabBar`

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [`MinimalSegmentedButton`](segmented-control.md) for another view of the same content.
- [`MinimalNavigationBar`](navigation-bar.md) for the main places of an app.
- [`MinimalAccordion`](accordion.md) for sections people read one below the other.

## How it is made

`MinimalTabBar(…)`

- `required List<Widget> tabs`: Ordered list of tab labels.
- `int? selectedIndex`: Index of the current tab.
- `ValueChanged<int>? onChanged`: Receives the chosen index.
- `RawTabController? controller`: The choice the strip shares with a `RawTabBarView` of the panels; the caller's, who disposes it.
- `List<Widget?>? icons`: One glyph per tab (null for a tab without one), before its name.
- `List<int?>? counts`: Optional count alongside each label.
- `EdgeInsetsGeometry? padding`: Insets the tab bar.

## Switch sections

Select Overview or Activity to change the content below the tab bar.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
      MinimalTabBar(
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
