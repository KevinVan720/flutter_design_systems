# Pagination: `AuroraPagination`

Pagination divides a long list into numbered pages.

**Use it** for results people go through in order, or come back to.

**Use instead:**

- [`AuroraPageDots`](page-dots.md) for a few pages people swipe through.
- [`AuroraScrollArea`](scroll-area.md) for a list that scrolls in its own part of the page.

## How it is made

`AuroraPagination(…)`

- `required int page`: The current page, counted from 0.
- `required int pageCount`: The number of pages.
- `required ValueChanged<int>? onChanged`: Called with the chosen page. Null disables the buttons.
- `String? semanticLabel`: The name of the page buttons, for a screen reader.

## Browse result pages

Move between three pages of notes. Each page contains a different title, shown with its page number.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

class BrowseResults extends StatefulWidget {
  const BrowseResults({super.key});
  @override
  State<BrowseResults> createState() => _BrowseResultsState();
}

class _BrowseResultsState extends State<BrowseResults> {
  int page = 0;
  static const titles = ['Field notes', 'Reading list', 'Trip plan'];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 600),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AuroraPagination(
          pageCount: titles.length,
          page: page,
          onChanged: (next) => setState(() => page = next),
        ),
        const SizedBox(height: 12),
        Text('Page ${page + 1} · ${titles[page]}'),
      ],
    ),
  );
}
```
