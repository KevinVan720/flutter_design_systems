# Section header: `HyperSectionHeader`

A section header names the part of the page below it.

**Use it** where a page has several parts, such as the days of an agenda.

**Use instead:**

- [`HyperListGroup`](grouped-list.md) for a name that comes with its rows.
- [`HyperSliverAppBar`](app-bar.md) for the title of the whole page.
- [`HyperDivider`](divider.md) for a break that needs no name.

## How it is made

`HyperSectionHeader(…)`

- `required Widget title`: The words of the heading. A screen reader reads them as a heading.
- `Widget? trailing`: What stands at the other end, such as a button that shows everything.
- `bool capitals = false`: Whether its words are set in capitals, in scripts that have them.

Used with it: [`HyperButton`](button.md).

## Browse the agenda

Read today’s agenda, then switch to the other day. The heading and the appointment beneath it change together.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
          HyperSectionHeader(title: Text(tomorrow ? 'Tomorrow' : 'Today')),
          const SizedBox(height: 12),
          Text(tomorrow ? '10 am · Walk' : '2 pm · Workshop'),
          const SizedBox(height: 12),
          HyperButton(
            onPressed: () => setState(() => tomorrow = !tomorrow),
            child: Text(tomorrow ? 'Show today' : 'Show tomorrow'),
          ),
        ],
      ),
    ),
  );
}
```
