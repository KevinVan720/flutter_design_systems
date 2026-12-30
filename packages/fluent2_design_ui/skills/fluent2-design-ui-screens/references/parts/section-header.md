# Section header: `Fluent2SectionHeader`

A section header names the part of the page below it.

**Use it** where a page has several parts, such as the days of an agenda.

**Use instead:**

- [`Fluent2ListSection`](grouped-list.md) for a name that comes with its rows.
- [`Fluent2AppBar`](app-bar.md) for the title of the whole page.
- [`Fluent2Divider`](divider.md) for a break that needs no name.

## How it is made

`Fluent2SectionHeader(title, …)`

- `Widget title`: The text.
- `Widget? aside`: A count or a short note after the text.
- `Widget? action`: Shown at the end, such as a `link` or a small button.

Used with it: [`Fluent2Button`](button.md).

## Browse the agenda

Read today’s agenda, then switch to the other day. The heading and the appointment beneath it change together.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
          Fluent2SectionHeader(Text(tomorrow ? 'Tomorrow' : 'Today')),
          const SizedBox(height: 12),
          Text(tomorrow ? '10 am · Walk' : '2 pm · Workshop'),
          const SizedBox(height: 12),
          Fluent2Button(
            onPressed: () => setState(() => tomorrow = !tomorrow),
            child: Text(tomorrow ? 'Show today' : 'Show tomorrow'),
          ),
        ],
      ),
    ),
  );
}
```
