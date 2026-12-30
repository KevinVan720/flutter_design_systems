# Tabs: `LedgerTabs`

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [`LedgerSegmentedControl`](segmented-control.md) for another view of the same content.
- [`LedgerNavBar`](navigation-bar.md) for the main places of an app.
- [`LedgerAccordion`](accordion.md) for sections people read one below the other.

## How it is made

`LedgerTabs(…)`

- `required List<Widget> tabs`: Section names in reading order.
- `required int selectedIndex`: Index of the current section.
- `ValueChanged<int>? onSelected`: Receives the chosen index.
- `List<int?>? counts`: Optional figures alongside the tab labels.
- `List<Widget>? children`: The section of each tab; null shows only the tabs.
- `EdgeInsetsGeometry padding = EdgeInsets.zero`: Insets the tab bar.

## Switch sections

Select Overview or Activity to change the content below the tab bar.

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
      LedgerTabs(
        tabs: const [Text('Overview'), Text('Activity')],
        selectedIndex: selected,
        onSelected: (index) => setState(() => selected = index),
      ),
      const SizedBox(height: 16),
      Text(selected == 0 ? 'Private draft' : 'Created today'),
    ],
  );
}
```
