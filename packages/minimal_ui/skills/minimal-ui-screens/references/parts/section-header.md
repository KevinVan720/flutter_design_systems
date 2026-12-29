# Section header: `MinimalSectionHeader`

A section header names the part of the page below it.

**Use it** where a page has several parts, such as the days of an agenda.

**Use instead:**

- [`MinimalListSection`](grouped-list.md) for a name that comes with its rows.
- [`MinimalAppBar`](app-bar.md) for the title of the whole page.
- [`MinimalDivider`](divider.md) for a break that needs no name.

## How it is made

`MinimalSectionHeader(label, …)`

- `String label`: The group's name, printed upper-cased.
- `Widget? count`: A mono figure at the end (2/3, 12, 71 / 84).
- `Widget? trailing`: Places a widget at the trailing edge.
- `Widget? leading`: A mark before the label (a status icon for a status group).
- `bool expanded = true`: Reports the current expanded state.
- `ValueChanged<bool>? onExpansionChanged`: Receives the new expanded state.
- `EdgeInsetsGeometry? padding`: Space round the header.

Used with it: [`MinimalButton`](button.md).

## Browse the agenda

Read today’s agenda, then switch to the other day. The heading and the appointment beneath it change together.

```dart
import 'package:minimal_ui/minimal_ui.dart';

class BrowseDays extends StatefulWidget {
  const BrowseDays({super.key});
  @override
  State<BrowseDays> createState() => _BrowseDaysState();
}

class _BrowseDaysState extends State<BrowseDays> {
  bool tomorrow = false;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MinimalSectionHeader(tomorrow ? 'Tomorrow' : 'Today'),
          const SizedBox(height: 12),
          Text(tomorrow ? '10 am · Walk' : '2 pm · Workshop'),
          const SizedBox(height: 12),
          MinimalButton(
            child: Text(tomorrow ? 'Show today' : 'Show tomorrow'),
            onPressed: () => setState(() => tomorrow = !tomorrow),
          ),
        ],
      ),
    ),
  );
}
```
