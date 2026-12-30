# Section header: `NeumorphicSectionHeader`

A section header names the part of the page below it.

**Use it** where a page has several parts, such as the days of an agenda.

**Use instead:**

- [`NeumorphicListSection`](grouped-list.md) for a name that comes with its rows.
- [`NeumorphicAppBar`](app-bar.md) for the title of the whole page.
- [`NeumorphicDivider`](divider.md) for a break that needs no name.

## How it is made

`NeumorphicSectionHeader(…)`

- `required Widget title`: The heading, usually a `Text`.
- `Widget? subtitle`: A second text at the end of the line, or below the title if there is no space.
- `Widget? trailing`: A widget at the end, such as a "See all" button, in place of the `subtitle`.

Used with it: [`NeumorphicButton`](button.md).

## Browse the agenda

Read today’s agenda, then switch to the other day. The heading and the appointment beneath it change together.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
          NeumorphicSectionHeader(title: Text(tomorrow ? 'Tomorrow' : 'Today')),
          const SizedBox(height: 12),
          Text(tomorrow ? '10 am · Walk' : '2 pm · Workshop'),
          const SizedBox(height: 12),
          NeumorphicButton(
            child: Text(tomorrow ? 'Show today' : 'Show tomorrow'),
            onPressed: () => setState(() => tomorrow = !tomorrow),
          ),
        ],
      ),
    ),
  );
}
```
