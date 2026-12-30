# Section header: `LedgerHead`

A section header names the part of the page below it.

**Use it** where a page has several parts, such as the days of an agenda.

**Use instead:**

- [`LedgerSection`](grouped-list.md) for a name that comes with its rows.
- [`LedgerTopBar`](app-bar.md) for the title of the whole page.
- [`LedgerDivider`](divider.md) for a break that needs no name.

## How it is made

`LedgerHead(label, …)`

- `Widget label`: Its text; it is shown in capitals.
- `Widget? note`: The text at its end; with `onTap` it is a link.
- `VoidCallback? onTap`: Called when the `note` is pressed; null makes it only text.
- `String? linkLabel`: The name of the link for a screen reader; null reads the `note`.
- `Widget? footnote`: The mark of a footnote after the label.
- `Widget? trailing`: A control at its end, in place of the `note`.
- `bool faintRule = false`: Whether the line above it is light instead of dark.
- `Key? linkKey`: The key of the link.

`LedgerHead.hero(…)`: A centred heading, for the first one of a page.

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
