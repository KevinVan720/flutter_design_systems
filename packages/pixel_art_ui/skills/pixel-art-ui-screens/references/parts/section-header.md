# Section header: `PixelSectionHeader`

A section header names the part of the page below it.

**Use it** where a page has several parts, such as the days of an agenda.

**Use instead:**

- [`PixelListGroup`](grouped-list.md) for a name that comes with its rows.
- [`PixelAppBar`](app-bar.md) for the title of the whole page.
- [`PixelDivider`](divider.md) for a break that needs no name.

## How it is made

`PixelSectionHeader(text, …)`

- `Widget text`: The header's text.
- `Widget? trailing`: A text key or a count at its end.
- `bool ruled = true`: Whether a dotted rule runs under it.

Used with it: [`PixelButton`](button.md), [`PixelGapY`](page.md).

## Browse the agenda

Read today’s agenda, then switch to the other day. The heading and the appointment beneath it change together.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
          PixelSectionHeader(Text(tomorrow ? 'Tomorrow' : 'Today')),
          const PixelGapY(6),
          Text(tomorrow ? '10 am · Walk' : '2 pm · Workshop'),
          const PixelGapY(6),
          PixelButton(
            onPressed: () => setState(() => tomorrow = !tomorrow),
            child: Text(tomorrow ? 'Show today' : 'Show tomorrow'),
          ),
        ],
      ),
    ),
  );
}
```
