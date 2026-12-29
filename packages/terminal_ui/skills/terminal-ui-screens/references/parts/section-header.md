# Section header: `TermSectionHeader`

A section header names the part of the page below it.

**Use it** where a page has several parts, such as the days of an agenda.

**Use instead:**

- [`TermPane`](grouped-list.md) for a name that comes with its rows.
- [`TermTopBar`](app-bar.md) for the title of the whole page.
- [`TermDivider`](divider.md) for a break that needs no name.

## How it is made

`TermSectionHeader(…)`

- `required Widget title`: The main heading or row label.
- `Widget? trailing`: Places content at the reading end.

Used with it: [`TermButton`](button.md).

## Browse the agenda

Read today’s agenda, then switch to the other day. The heading and the appointment beneath it change together.

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
          TermSectionHeader(title: Text(tomorrow ? 'Tomorrow' : 'Today')),
          const SizedBox(height: 12),
          Text(tomorrow ? '10 am · Walk' : '2 pm · Workshop'),
          const SizedBox(height: 12),
          TermButton(
            label: Text(tomorrow ? 'Show today' : 'Show tomorrow'),
            onPressed: () => setState(() => tomorrow = !tomorrow),
          ),
        ],
      ),
    ),
  );
}
```
