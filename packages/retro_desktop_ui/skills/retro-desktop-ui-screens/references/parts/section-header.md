# Section header: `RetroDesktopSectionHeader`

A section header names the part of the page below it.

**Use it** where a page has several parts, such as the days of an agenda.

**Use instead:**

- [`RetroDesktopListSection`](grouped-list.md) for a name that comes with its rows.
- [`RetroDesktopAppBar`](app-bar.md) for the title of the whole page.
- [`RetroDesktopDivider`](divider.md) for a break that needs no name.

## How it is made

`RetroDesktopSectionHeader(title, …)`

- `Widget title`: The heading displayed above the content.
- `Widget? subtitle`: Supporting text shown with the main content.
- `Widget? trailing`: Optional content after the main content in reading order.
- `Widget? leading`: Places a widget before the main label.

Used with it: [`RetroDesktopButton`](button.md), [`RetroDesktopSurface`](page.md).

## Browse the agenda

Read today’s agenda, then switch to the other day. The heading and the appointment beneath it change together.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RetroDesktopSectionHeader(Text(tomorrow ? 'Tomorrow' : 'Today')),
            const SizedBox(height: 12),
            Text(tomorrow ? '10 am · Walk' : '2 pm · Workshop'),
            const SizedBox(height: 12),
            RetroDesktopButton(
              Text(tomorrow ? 'Show today' : 'Show tomorrow'),
              onPressed: () => setState(() => tomorrow = !tomorrow),
            ),
          ],
        ),
      ),
    ),
  );
}
```
