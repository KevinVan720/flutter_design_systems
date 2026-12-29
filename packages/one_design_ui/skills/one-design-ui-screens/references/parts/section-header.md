# Section header: `OneSectionHeader`

A section header names the part of the page below it.

**Use it** where a page has several parts, such as the days of an agenda.

**Use instead:**

- [`OneListGroup`](grouped-list.md) for a name that comes with its rows.
- [`OneAppBar`](app-bar.md) for the title of the whole page.
- [`OneDivider`](divider.md) for a break that needs no name.

## How it is made

`OneSectionHeader(…)`

- `required Widget title`: The section's name.
- `Widget? trailing`: What stands at its end.
- `bool dotted = false`: Whether a dotted line runs from the name to the end of the line.

Used with it: [`OneButton`](button.md), [`OneListGroup`](grouped-list.md), [`OneListTile`](list-row.md).

## Browse the agenda

Read today’s agenda, then switch to the other day. The heading and the appointment beneath it change together.

```dart
import 'package:one_design_ui/one_design_ui.dart';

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
          OneSectionHeader(title: Text(tomorrow ? 'Tomorrow' : 'Today')),
          OneListGroup(
            children: [
              OneListTile(
                title: Text(tomorrow ? 'Walk' : 'Workshop'),
                trailing: Text(tomorrow ? '10 am' : '2 pm'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          OneButton(
            onPressed: () => setState(() => tomorrow = !tomorrow),
            child: Text(tomorrow ? 'Show today' : 'Show tomorrow'),
          ),
        ],
      ),
    ),
  );
}
```
