# Section header: `PolariscopeSectionHeader`

A section header names the part of the page below it.

**Use it** where a page has several parts, such as the days of an agenda.

**Use instead:**

- [`PolariscopeListGroup`](grouped-list.md) for a name that comes with its rows.
- [`PolariscopeAppBar`](app-bar.md) for the title of the whole page.
- [`PolariscopeDivider`](divider.md) for a break that needs no name.

## How it is made

`PolariscopeSectionHeader(text, …)`

- `String text`: Its words.
- `Widget? trailing`: An action at the end (a link, a text button).

Used with it: [`PolariscopeButton`](button.md).

## Browse the agenda

Read today’s agenda, then switch to the other day. The heading and the appointment beneath it change together.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
          PolariscopeSectionHeader(tomorrow ? 'Tomorrow' : 'Today'),
          const SizedBox(height: 12),
          Text(tomorrow ? '10 am · Walk' : '2 pm · Workshop'),
          const SizedBox(height: 12),
          PolariscopeButton(
            onPressed: () => setState(() => tomorrow = !tomorrow),
            child: Text(tomorrow ? 'Show today' : 'Show tomorrow'),
          ),
        ],
      ),
    ),
  );
}
```
