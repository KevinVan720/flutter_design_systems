# Section header: `LedgerHead`

A section header names the part of the page below it.

**Use it** where a page has several parts, such as the days of an agenda.

**Use instead:**

- [`LedgerSection`](grouped-list.md) for a name that comes with its rows.
- [`LedgerTopBar`](app-bar.md) for the title of the whole page.
- [`LedgerDivider`](divider.md) for a break that needs no name.

## How it is made

`LedgerHead(label, …)`

- `Widget label`: The rubric, set in capitals.
- `Widget? note`: Adds a short secondary note.
- `VoidCallback? onTap`: Makes the note a link to where the section goes on.
- `String? linkLabel`: The link's spoken name when the note alone says too little.
- `Widget? footnote`: A footnote's mark after the label (1), its note under the page.
- `Widget? trailing`: A control at the head's end in place of the note.
- `bool faintRule = false`: Ruled in the hairline's colour rather than the colour.
- `Key? linkKey`: Identifies the section header’s link.

`LedgerHead.hero(…)`: A page's first head: its parts centred, 10 under the rule.

Used with it: [`LedgerButton`](button.md).

## Browse the agenda

Read today’s agenda, then switch to the other day. The heading and the appointment beneath it change together.

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
          LedgerHead(Text(tomorrow ? 'Tomorrow' : 'Today')),
          const SizedBox(height: 12),
          Text(tomorrow ? '10 am · Walk' : '2 pm · Workshop'),
          const SizedBox(height: 12),
          LedgerButton(
            Text(tomorrow ? 'Show today' : 'Show tomorrow'),
            onPressed: () => setState(() => tomorrow = !tomorrow),
          ),
        ],
      ),
    ),
  );
}
```
