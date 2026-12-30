# Pagination: `RetroDesktopPagination`

Pagination divides a long list into numbered pages.

**Use it** for results people go through in order, or come back to.

**Use instead:**

- [`RetroDesktopPageDots`](page-dots.md) for a few pages people swipe through.
- [`RetroDesktopScrollArea`](scroll-area.md) for a list that scrolls in its own part of the page.

## How it is made

`RetroDesktopPagination(…)`

- `required int count`: Total number of result pages.
- `required int page`: Current page, counted from 0.
- `ValueChanged<int>? onChanged`: Receives the requested page.
- `String? semanticLabel`: The name for a screen reader; null says "Pages" in the app's language.

`RetroDesktopPagination.shown(count, page, …)` gives `List<int?>`: The pages that get a button, with null where some are left out.

- `int count`: Total number of result pages.
- `int page`: Current page, counted from 0.
- `int most = 7`

Used with it: [`RetroDesktopSurface`](page.md).

## Browse result pages

Move between three pages of notes. Each page contains a different title, shown with its page number.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RetroDesktopPagination(
            count: titles.length,
            page: page,
            onChanged: (next) => setState(() => page = next),
          ),
          const SizedBox(height: 12),
          Text('Page ${page + 1} · ${titles[page]}'),
        ],
      ),
    ),
  );
}
```
