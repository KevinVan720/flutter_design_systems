# Section header: `WeSectionHeader`

A section header names the part of the page below it.

**Use it** where a page has several parts, such as the days of an agenda.

**Use instead:**

- [`WeListGroup`](grouped-list.md) for a name that comes with its rows.
- [`WeAppBar`](app-bar.md) for the title of the whole page.
- [`WeDivider`](divider.md) for a break that needs no name.

## How it is made

`WeSectionHeader(…)`

- `required Widget title`: The title.
- `Widget? trailing`: Something at the end, or below the title when there is no space.

Used with it: [`WeButton`](button.md), [`WeListGroup`](grouped-list.md), [`WeListTile`](list-row.md).

## Browse the agenda

Read today’s agenda, then switch to the other day. The heading and the appointment beneath it change together.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          WeSectionHeader(title: Text(tomorrow ? 'Tomorrow' : 'Today')),
          const SizedBox(height: 8),
          WeListGroup(
            children: [
              WeListTile(
                title: Text(tomorrow ? 'Walk' : 'Workshop'),
                trailing: Text(tomorrow ? '10 am' : '2 pm'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Center(
            child: WeButton(
              onPressed: () => setState(() => tomorrow = !tomorrow),
              child: Text(tomorrow ? 'Show today' : 'Show tomorrow'),
            ),
          ),
        ],
      ),
    ),
  );
}
```
