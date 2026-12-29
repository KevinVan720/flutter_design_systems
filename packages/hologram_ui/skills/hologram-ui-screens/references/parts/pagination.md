# Pagination: `HologramPagination`

Pagination divides a long list into numbered pages.

**Use it** for results people go through in order, or come back to.

**Use instead:**

- [`HologramPageDots`](page-dots.md) for a few pages people swipe through.
- [`HologramScrollArea`](scroll-area.md) for a list that scrolls in its own part of the page.

## How it is made

`HologramPagination(…)`

- `required int page`: The page shown, from 0.
- `required int pageCount`: How many pages there are.
- `required ValueChanged<int>? onPageChanged`: Called with the page chosen; null turns the keys off.
- `String? semanticLabel`: What a screen reader calls the pages.

## Browse result pages

Move between three pages of notes. Each page contains a different title, shown with its page number.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class BrowseResults extends StatefulWidget {
  const BrowseResults({super.key});

  @override
  State<BrowseResults> createState() => _BrowseResultsState();
}

class _BrowseResultsState extends State<BrowseResults> {
  static const titles = ['Field notes', 'Reading list', 'Trip plan'];
  int page = 0;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 600),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        HologramPagination(
          semanticLabel: 'Result pages',
          pageCount: titles.length,
          page: page,
          onPageChanged: (next) => setState(() => page = next),
        ),
        const SizedBox(height: 12),
        Text('Page ${page + 1} · ${titles[page]}'),
      ],
    ),
  );
}
```
