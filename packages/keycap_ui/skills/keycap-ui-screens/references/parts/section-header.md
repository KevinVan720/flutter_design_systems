# Section header: `KeycapSectionHeader`

A section header names the part of the page below it.

**Use it** where a page has several parts, such as the days of an agenda.

**Use instead:**

- [`KeycapListGroup`](grouped-list.md) for a name that comes with its rows.
- [`KeycapAppBar`](app-bar.md) for the title of the whole page.
- [`KeycapDivider`](divider.md) for a break that needs no name.

## How it is made

`KeycapSectionHeader(text, …)`

- `Widget text`: The heading, usually a `Text`, which is shown in capital letters.
- `Widget? trailing`: A widget at the end, such as a button or a number.
- `String? semanticLabel`: The name for a screen reader; null uses `text`.

Used with it: [`KeycapButton`](button.md).

## Browse the agenda

Read today’s agenda, then switch to the other day. The heading and the appointment beneath it change together.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
          KeycapSectionHeader(Text(tomorrow ? 'Tomorrow' : 'Today')),
          const SizedBox(height: 12),
          Text(tomorrow ? '10 am · Walk' : '2 pm · Workshop'),
          const SizedBox(height: 12),
          KeycapButton(
            onPressed: () => setState(() => tomorrow = !tomorrow),
            child: Text(tomorrow ? 'Show today' : 'Show tomorrow'),
          ),
        ],
      ),
    ),
  );
}
```
